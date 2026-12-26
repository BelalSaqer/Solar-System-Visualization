import { reset, runDurableObjectAlarm, runInDurableObject } from "cloudflare:test";
import { env } from "cloudflare:workers";
import { afterEach, describe, expect, it } from "vitest";
import { DAILY_NEURONS, VISITOR_DAILY_NEURONS, VISITOR_LIMIT, VISITOR_WINDOW_MS, visitorKeys } from "../src/rate_limiter";

/** A visitor on IPv4: the same key for the hour and the day. */
const v = (key: string) => ({ hour: key, day: key });

const limiter = () => env.RATE_LIMITER.getByName("test");
// In the future, so that the clean-up alarm does not fire in the middle of a test.
const NOON = Date.UTC(2100, 0, 1, 12);

afterEach(() => reset());

describe("RateLimiter", () => {
  it("allows a visitor the hourly number of messages, then refuses", async () => {
    for (let i = 0; i < VISITOR_LIMIT; i++) expect(await limiter().consume(v("a"), NOON + i)).toBe("allowed");

    expect(await limiter().consume(v("a"), NOON + 100)).toBe("visitor_limit");
    expect(await limiter().consume(v("b"), NOON + 100)).toBe("allowed");
  });

  it("starts a new hour from the first message, not the last", async () => {
    for (let i = 0; i < VISITOR_LIMIT; i++) await limiter().consume(v("a"), NOON + i * 1000);

    expect(await limiter().consume(v("a"), NOON + VISITOR_WINDOW_MS - 1)).toBe("visitor_limit");
    expect(await limiter().consume(v("a"), NOON + VISITOR_WINDOW_MS)).toBe("allowed");
  });

  it("does not let parallel messages slip past the limit", async () => {
    const results = await Promise.all(
      Array.from({ length: VISITOR_LIMIT + 15 }, () => limiter().consume(v("a"), NOON)),
    );
    expect(results.filter((result) => result === "allowed")).toHaveLength(VISITOR_LIMIT);
  });

  it("caps one visitor's day, even spread over the hours", async () => {
    const evening = Date.UTC(2100, 0, 1, 23);
    expect(await limiter().spend("a", VISITOR_DAILY_NEURONS - 30, NOON)).toBe("allowed");
    expect(await limiter().spend("a", 31, evening)).toBe("visitor_daily_limit");
    // The refused call booked nothing.
    expect(await limiter().spend("a", 30, evening)).toBe("allowed");
    expect(await limiter().spend("a", 1, evening)).toBe("visitor_daily_limit");
    expect(await limiter().spend("b", 1, evening)).toBe("allowed");
    expect(await limiter().spend("a", VISITOR_DAILY_NEURONS, Date.UTC(2100, 0, 2))).toBe("allowed");
  });

  it("counts the day of an IPv6 visitor by the /48, so new /64s don't help", async () => {
    expect(await limiter().spend(visitorKeys("2001:db8:1:1::1").day, VISITOR_DAILY_NEURONS, NOON)).toBe("allowed");
    expect(await limiter().spend(visitorKeys("2001:db8:1:ffff::1").day, 1, NOON)).toBe("visitor_daily_limit");
  });

  it("caps everyone together until midnight UTC", async () => {
    for (let i = 0; i < DAILY_NEURONS / 500; i++) {
      expect(await limiter().spend(`visitor-${i}`, 500, NOON)).toBe("allowed");
    }
    expect(await limiter().spend("late", 1, NOON)).toBe("daily_limit");
    expect(await limiter().spend("late", 1, Date.UTC(2100, 0, 1, 23, 59, 59))).toBe("daily_limit");
    expect(await limiter().spend("late", 1, Date.UTC(2100, 0, 2))).toBe("allowed");
  });

  it("never books more than the day has, whatever arrives at once", async () => {
    const calls = Array.from({ length: 60 }, (_, i) => ({ who: `visitor-${i % 12}`, neurons: 100 + ((i * 37) % 140) }));
    const results = await Promise.all(calls.map(({ who, neurons }) => limiter().spend(who, neurons, NOON)));
    const booked = calls.filter((_, i) => results[i] === "allowed").reduce((sum, { neurons }) => sum + neurons, 0);
    expect(results).toContain("daily_limit");
    expect(booked).toBeLessThanOrEqual(DAILY_NEURONS);
    expect(booked).toBeGreaterThan(DAILY_NEURONS - 240);
  });

  it("deletes expired visitors when its alarm runs", async () => {
    const past = Date.now() - 2 * VISITOR_WINDOW_MS;
    await limiter().consume(v("old"), past);
    await limiter().consume(v("new"));
    await limiter().spend("old", 10, Date.now() - 24 * VISITOR_WINDOW_MS);
    await limiter().spend("new", 10);
    await runDurableObjectAlarm(limiter());

    const keys = await runInDurableObject(limiter(), (_, state) =>
      state.storage.sql.exec<{ key: string }>("SELECT key FROM counters WHERE key LIKE 'visitor%' ORDER BY key").toArray(),
    );
    expect(keys).toEqual([{ key: "visitor-neurons:new" }, { key: "visitor:new" }]);
  });
});

describe("visitorKeys", () => {
  it.each([
    ["203.0.113.9", "203.0.113.9", "203.0.113.9"],
    ["2001:db8:1:2:aaaa::1", "2001:db8:1:2::/64", "2001:db8:1::/48"],
    ["2001:0DB8:0001:0002:ffff:1:2:3", "2001:db8:1:2::/64", "2001:db8:1::/48"],
    ["2001:db8::1", "2001:db8:0:0::/64", "2001:db8:0::/48"],
    ["::1", "0:0:0:0::/64", "0:0:0::/48"],
    ["", "unknown", "unknown"],
    [null, "unknown", "unknown"],
  ])("maps %s to %s for the hour and %s for the day", (ip, hour, day) => expect(visitorKeys(ip)).toEqual({ hour, day }));
});
