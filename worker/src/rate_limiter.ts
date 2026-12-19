import { DurableObject } from "cloudflare:workers";
import type { Translation } from "./translation";

export const VISITOR_LIMIT = 20;
export const VISITOR_WINDOW_MS = 60 * 60 * 1000;

/**
 * Messages a day for one visitor. Without it, a few visitors could use up
 * [DAILY_LIMIT] for everyone.
 */
export const VISITOR_DAILY_LIMIT = 40;

/**
 * Messages a day for everyone together. A usual one costs 3 to 8 of the 10,000
 * free Neurons a day. The longest possible one costs about 30 in English and 37
 * in Arabic: 300 of those would use the allowance up a little early, and the
 * model then refuses with an error that the app explains. See README.md.
 */
export const DAILY_LIMIT = 300;
const DAY_MS = 24 * 60 * 60 * 1000;

/** Requests for a translation an hour for one visitor. They don't count as messages. */
export const TRANSLATION_LIMIT = 10;

/** Attempts an hour to translate one entry, so that failures can't use up the free allowance. */
export const TRANSLATION_ATTEMPTS = 3;

/** How long others wait for a translation that was started, in case it never ends. */
export const TRANSLATION_CLAIM_MS = 60 * 1000;

/** Only the newest entries are asked for, so older translations are never read again. */
const TRANSLATION_KEPT_MS = 14 * DAY_MS;

/** "start": the caller must translate. "wait": someone else is at it. */
export type TranslationClaim = "start" | "wait" | "too_many_attempts";

export type LimitResult = "allowed" | "visitor_limit" | "visitor_daily_limit" | "daily_limit";

/** Who sent a message: see [visitorKeys]. */
export interface Visitor {
  hour: string;
  day: string;
}

/**
 * Counts messages in one place, so both limits are checked and updated together
 * and parallel requests cannot slip past. A single instance is enough: the daily
 * limit keeps the traffic tiny. It also keeps the translations, so that each is
 * made once for everyone. They are not in a class of their own, because
 * `wrangler rollback` can't go back to before a new class.
 */
export class RateLimiter extends DurableObject<Env> {
  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env);
    ctx.storage.sql.exec(
      "CREATE TABLE IF NOT EXISTS counters (key TEXT PRIMARY KEY, count INTEGER NOT NULL, expires_at INTEGER NOT NULL) WITHOUT ROWID",
    );
    ctx.storage.sql.exec(
      "CREATE TABLE IF NOT EXISTS translations (date TEXT PRIMARY KEY, title TEXT NOT NULL, explanation TEXT NOT NULL, created_at INTEGER NOT NULL) WITHOUT ROWID",
    );
  }

  /** Counts one message if both limits allow it. A refused message is not counted. */
  async consume(visitor: Visitor, now = Date.now()): Promise<LimitResult> {
    const hourKey = `visitor:${visitor.hour}`;
    // Days start at 00:00 UTC, when the free Workers AI allowance also resets.
    const dayStart = now - (now % DAY_MS);
    const visitorDayKey = `visitor-day:${visitor.day}`;
    const dayKey = `day:${dayStart}`;

    if (this.count(hourKey, now) >= VISITOR_LIMIT) return "visitor_limit";
    if (this.count(visitorDayKey, now) >= VISITOR_DAILY_LIMIT) return "visitor_daily_limit";
    if (this.count(dayKey, now) >= DAILY_LIMIT) return "daily_limit";

    this.increment(hourKey, now, now + VISITOR_WINDOW_MS);
    this.increment(visitorDayKey, now, dayStart + DAY_MS);
    this.increment(dayKey, now, dayStart + DAY_MS);
    await this.cleanUpBy(now + VISITOR_WINDOW_MS);
    return "allowed";
  }

  /** Counts one request for a translation. False if the visitor has made too many. */
  async consumeTranslation(visitor: Visitor, now = Date.now()): Promise<boolean> {
    const key = `translation-visitor:${visitor.hour}`;
    if (this.count(key, now) >= TRANSLATION_LIMIT) return false;
    this.increment(key, now, now + VISITOR_WINDOW_MS);
    await this.cleanUpBy(now + VISITOR_WINDOW_MS);
    return true;
  }

  translation(date: string): Translation | null {
    const rows = this.ctx.storage.sql
      .exec<{ title: string; explanation: string }>("SELECT title, explanation FROM translations WHERE date = ?", date)
      .toArray();
    return rows[0] ?? null;
  }

  /** Lets one caller at a time translate an entry. It must then call [saveTranslation] or [releaseTranslation]. */
  async claimTranslation(date: string, now = Date.now()): Promise<TranslationClaim> {
    if (this.count(`translating:${date}`, now) > 0) return "wait";
    const attemptsKey = `translation-attempts:${date}`;
    if (this.count(attemptsKey, now) >= TRANSLATION_ATTEMPTS) return "too_many_attempts";
    this.increment(attemptsKey, now, now + VISITOR_WINDOW_MS);
    this.increment(`translating:${date}`, now, now + TRANSLATION_CLAIM_MS);
    await this.cleanUpBy(now + VISITOR_WINDOW_MS);
    return "start";
  }

  releaseTranslation(date: string): void {
    this.ctx.storage.sql.exec("DELETE FROM counters WHERE key = ?", `translating:${date}`);
  }

  saveTranslation(date: string, { title, explanation }: Translation, now = Date.now()): void {
    const sql = this.ctx.storage.sql;
    sql.exec("INSERT OR IGNORE INTO translations VALUES (?, ?, ?, ?)", date, title, explanation, now);
    sql.exec("DELETE FROM translations WHERE created_at <= ?", now - TRANSLATION_KEPT_MS);
    this.releaseTranslation(date);
  }

  /** Deletes expired counters, so visitor addresses are not kept after their window. */
  override async alarm(): Promise<void> {
    const sql = this.ctx.storage.sql;
    sql.exec("DELETE FROM counters WHERE expires_at <= ?", Date.now());
    const next = sql.exec<{ at: number | null }>("SELECT MIN(expires_at) AS at FROM counters").one().at;
    if (next !== null) await this.ctx.storage.setAlarm(next);
  }

  private async cleanUpBy(time: number): Promise<void> {
    const alarm = await this.ctx.storage.getAlarm();
    if (alarm === null || alarm > time) await this.ctx.storage.setAlarm(time);
  }

  private count(key: string, now: number): number {
    const rows = this.ctx.storage.sql
      .exec<{ count: number }>("SELECT count FROM counters WHERE key = ? AND expires_at > ?", key, now)
      .toArray();
    return rows[0]?.count ?? 0;
  }

  private increment(key: string, now: number, expiresAt: number): void {
    this.ctx.storage.sql.exec(
      `INSERT INTO counters (key, count, expires_at) VALUES (?1, 1, ?3)
       ON CONFLICT (key) DO UPDATE SET
         count = CASE WHEN expires_at > ?2 THEN count + 1 ELSE 1 END,
         expires_at = CASE WHEN expires_at > ?2 THEN expires_at ELSE ?3 END`,
      key,
      now,
      expiresAt,
    );
  }
}

/**
 * The addresses to count by. One IPv6 customer usually owns a whole /64 and can
 * change address at will inside it, so the hour counts that prefix. Some get a
 * whole /48, so the day counts that.
 */
export function visitorKeys(ip: string | null): Visitor {
  return { hour: prefixKey(ip, 4), day: prefixKey(ip, 3) };
}

function prefixKey(ip: string | null, groupCount: number): string {
  if (ip === null || ip === "") return "unknown";
  if (!ip.includes(":") || ip.includes(".")) return ip;

  const [head = "", tail] = ip.toLowerCase().split("::");
  const groups = head === "" ? [] : head.split(":");
  if (tail !== undefined) {
    const end = tail === "" ? [] : tail.split(":");
    while (groups.length + end.length < 8) groups.push("0");
    groups.push(...end);
  }
  const prefix = groups.slice(0, groupCount).map((group) => group.replace(/^0+(?=.)/, ""));
  return `${prefix.join(":")}::/${groupCount * 16}`;
}
