import { DurableObject } from "cloudflare:workers";

export const VISITOR_LIMIT = 20;
export const VISITOR_WINDOW_MS = 60 * 60 * 1000;

/**
 * Messages a day for everyone together. The longest message this Worker can send
 * costs about 30 Neurons (1,500 tokens in, 600 out), so 300 of them stay inside
 * the free 10,000 even in the worst case.
 */
export const DAILY_LIMIT = 300;
const DAY_MS = 24 * 60 * 60 * 1000;

export type LimitResult = "allowed" | "visitor_limit" | "daily_limit";

/**
 * Counts messages in one place, so both limits are checked and updated together
 * and parallel requests cannot slip past. A single instance is enough: the daily
 * limit keeps the traffic tiny.
 */
export class RateLimiter extends DurableObject<Env> {
  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env);
    ctx.storage.sql.exec(
      "CREATE TABLE IF NOT EXISTS counters (key TEXT PRIMARY KEY, count INTEGER NOT NULL, expires_at INTEGER NOT NULL) WITHOUT ROWID",
    );
  }

  /** Counts one message if both limits allow it. A refused message is not counted. */
  async consume(visitor: string, now = Date.now()): Promise<LimitResult> {
    const visitorKey = `visitor:${visitor}`;
    // Days start at 00:00 UTC, when the free Workers AI allowance also resets.
    const dayStart = now - (now % DAY_MS);
    const dayKey = `day:${dayStart}`;

    if (this.count(visitorKey, now) >= VISITOR_LIMIT) return "visitor_limit";
    if (this.count(dayKey, now) >= DAILY_LIMIT) return "daily_limit";

    this.increment(visitorKey, now, now + VISITOR_WINDOW_MS);
    this.increment(dayKey, now, dayStart + DAY_MS);
    if ((await this.ctx.storage.getAlarm()) === null) {
      await this.ctx.storage.setAlarm(now + VISITOR_WINDOW_MS);
    }
    return "allowed";
  }

  /** Deletes expired counters, so visitor addresses are not kept after their window. */
  override async alarm(): Promise<void> {
    const sql = this.ctx.storage.sql;
    sql.exec("DELETE FROM counters WHERE expires_at <= ?", Date.now());
    const next = sql.exec<{ at: number | null }>("SELECT MIN(expires_at) AS at FROM counters").one().at;
    if (next !== null) await this.ctx.storage.setAlarm(next);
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
 * The address to count by. One IPv6 customer usually owns a whole /64 and can
 * change address at will inside it, so IPv6 visitors are counted by that prefix.
 */
export function visitorKey(ip: string | null): string {
  if (ip === null || ip === "") return "unknown";
  if (!ip.includes(":") || ip.includes(".")) return ip;

  const [head = "", tail] = ip.toLowerCase().split("::");
  const groups = head === "" ? [] : head.split(":");
  if (tail !== undefined) {
    const end = tail === "" ? [] : tail.split(":");
    while (groups.length + end.length < 8) groups.push("0");
    groups.push(...end);
  }
  const prefix = groups.slice(0, 4).map((group) => group.replace(/^0+(?=.)/, ""));
  return `${prefix.join(":")}::/64`;
}
