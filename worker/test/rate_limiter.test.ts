import { reset, runDurableObjectAlarm, runInDurableObject } from "cloudflare:test";
import { env } from "cloudflare:workers";
import { afterEach, describe, expect, it } from "vitest";
import { DAILY_LIMIT, VISITOR_LIMIT, VISITOR_WINDOW_MS, visitorKey } from "../src/rate_limiter";

const limiter = () => env.RATE_LIMITER.getByName("test");
// In the future, so that the clean-up alarm does not fire in the middle of a test.
const NOON = Date.UTC(2100, 0, 1, 12);

afterEach(() => reset());

describe("RateLimiter", () => {
  it("allows a visitor the hourly number of messages, then refuses", async () => {
    for (let i = 0; i < VISITOR_LIMIT; i++) expect(await limiter().consume("a", NOON + i)).toBe("allowed");

    expect(await limiter().consume("a", NOON + 100)).toBe("visitor_limit");
    expect(await limiter().consume("b", NOON + 100)).toBe("allowed");
  });

  it("starts a new hour from the first message, not the last", async () => {
    for (let i = 0; i < VISITOR_LIMIT; i++) await limiter().consume("a", NOON + i * 1000);

    expect(await limiter().consume("a", NOON + VISITOR_WINDOW_MS - 1)).toBe("visitor_limit");
    expect(await limiter().consume("a", NOON + VISITOR_WINDOW_MS)).toBe("allowed");
  });

  it("does not let parallel messages slip past the limit", async () => {
    const results = await Promise.all(
      Array.from({ length: VISITOR_LIMIT + 15 }, () => limiter().consume("a", NOON)),
    );
    expect(results.filter((result) => result === "allowed")).toHaveLength(VISITOR_LIMIT);
  });

  it("caps everyone together until midnight UTC", async () => {
    for (let i = 0; i < DAILY_LIMIT; i++) {
      expect(await limiter().consume(`visitor-${i}`, NOON)).toBe("allowed");
    }
    expect(await limiter().consume("late", NOON)).toBe("daily_limit");
    expect(await limiter().consume("late", Date.UTC(2100, 0, 1, 23, 59, 59))).toBe("daily_limit");
    expect(await limiter().consume("late", Date.UTC(2100, 0, 2))).toBe("allowed");
  });

  it("deletes expired visitors when its alarm runs", async () => {
    const past = Date.now() - 2 * VISITOR_WINDOW_MS;
    await limiter().consume("old", past);
    await limiter().consume("new");
    await runDurableObjectAlarm(limiter());

    const keys = await runInDurableObject(limiter(), (_, state) =>
      state.storage.sql.exec<{ key: string }>("SELECT key FROM counters WHERE key LIKE 'visitor:%'").toArray(),
    );
    expect(keys).toEqual([{ key: "visitor:new" }]);
  });
});

describe("visitorKey", () => {
  it.each([
    ["203.0.113.9", "203.0.113.9"],
    ["2001:db8:1:2:aaaa::1", "2001:db8:1:2::/64"],
    ["2001:0DB8:0001:0002:ffff:1:2:3", "2001:db8:1:2::/64"],
    ["2001:db8::1", "2001:db8:0:0::/64"],
    ["::1", "0:0:0:0::/64"],
    ["", "unknown"],
    [null, "unknown"],
  ])("maps %s to %s", (ip, key) => expect(visitorKey(ip)).toBe(key));
});
