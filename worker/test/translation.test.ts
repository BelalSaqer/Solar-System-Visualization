import { reset, runDurableObjectAlarm, runInDurableObject } from "cloudflare:test";
import { env } from "cloudflare:workers";
import { afterEach, beforeEach, describe, expect, it, type MockInstance, vi } from "vitest";
import { cleanExplanation } from "../src/apod";
import worker from "../src/index";
import { TRANSLATION_ATTEMPTS, TRANSLATION_CLAIM_MS, TRANSLATION_LIMIT, VISITOR_DAILY_NEURONS, VISITOR_LIMIT } from "../src/rate_limiter";

const NEWEST = [
  {
    date: "2026-12-19",
    title: "Pinhole <em>Panorama</em> Solargraph",
    explanation:
      '<strong>Explanation:</strong> The Sun&#8217;s <a href="https://x.test">arc</a> over 354 days,<br>from February 2, 2025.' +
      "<p>Tomorrow's picture: a year of sunsets</p>",
  },
  { date: "2026-12-18", title: "Candidate GRB Lens Pair", explanation: "Two bursts." },
  { date: "2026-12-17", title: "Geminids", explanation: "A shower." },
];
const ARABIC = "بانوراما الشمس\n\nقوس الشمس على مدى 354 يومًا، من 2 فبراير 2025.";
const TRANSLATED = { title: "بانوراما الشمس", explanation: "قوس الشمس على مدى 354 يومًا، من 2 فبراير 2025." };

const run = vi.fn();
let nasa: MockInstance<typeof fetch>;
let logged: MockInstance;
let warned: MockInstance;

const answers = (text: string, finish = "stop") => ({ choices: [{ message: { content: text }, finish_reason: finish }] });

const send = (path: string, body: unknown, headers: Record<string, string> = {}) =>
  worker.fetch(
    new Request<unknown, IncomingRequestCfProperties>(`https://chat.test${path}`, {
      method: "POST",
      headers: { "CF-Connecting-IP": "203.0.113.9", Origin: "https://solar-system-3d-viz.web.app", ...headers },
      body: typeof body === "string" ? body : JSON.stringify(body),
    }),
    { ...env, AI: { run } as unknown as Ai },
  );
const translate = (date: unknown = "2026-12-19", ip = "203.0.113.9") =>
  send("/translate", { date }, { "CF-Connecting-IP": ip });
const codeOf = async (response: Response) => ((await response.json()) as { code: string }).code;

beforeEach(() => {
  run.mockReset().mockResolvedValue(answers(ARABIC));
  nasa = vi.spyOn(globalThis, "fetch").mockImplementation(() => Promise.resolve(Response.json(NEWEST)));
  logged = vi.spyOn(console, "error").mockImplementation(() => {});
  warned = vi.spyOn(console, "warn").mockImplementation(() => {});
});
afterEach(async () => {
  vi.restoreAllMocks();
  await reset();
});

describe("a translation", () => {
  it("is made from NASA's text, without its HTML and tomorrow's title", async () => {
    const response = await translate();
    expect(response.status).toBe(200);
    expect(await response.json()).toEqual(TRANSLATED);

    const [model, inputs] = run.mock.calls[0]!;
    expect(model).toBe(env.CHAT_MODEL);
    expect(inputs.messages[0].content).toContain("Modern Standard Arabic");
    expect(inputs.messages[1].content).toBe(
      "Pinhole Panorama Solargraph\n\nThe Sun’s arc over 354 days,\nfrom February 2, 2025.",
    );
    expect(inputs.chat_template_kwargs).toEqual({ enable_thinking: false });
  });

  it("is stored: the next visitor needs neither NASA nor the model", async () => {
    await translate();
    const again = await translate("2026-12-19", "198.51.100.7");
    expect(await again.json()).toEqual(TRANSLATED);
    expect(run).toHaveBeenCalledOnce();
    expect(nasa).toHaveBeenCalledOnce();
  });

  it("is made once when two ask at the same moment", async () => {
    run.mockImplementation(async () => {
      await scheduler.wait(200);
      return answers(ARABIC);
    });
    const responses = await Promise.all([translate(), translate("2026-12-19", "198.51.100.7")]);
    for (const response of responses) expect(await response.json()).toEqual(TRANSLATED);
    expect(run).toHaveBeenCalledOnce();
  });

  it("of each day is its own", async () => {
    await translate();
    run.mockResolvedValue(answers("التوأميات\n\nزخة شهب."));
    expect(await (await translate("2026-12-17")).json()).toEqual({ title: "التوأميات", explanation: "زخة شهب." });
    expect(await (await translate()).json()).toEqual(TRANSLATED);
  });

  it("never contains or uses text of the client", async () => {
    await send("/translate", { date: "2026-12-19", title: "MY TEXT", explanation: "MY TEXT", text: "MY TEXT" });
    expect(JSON.stringify(run.mock.calls)).not.toContain("MY TEXT");
  });
});

describe("a refused date", () => {
  it.each(["2026-12-16", "2026-12-20", "1995-06-16", "2026-99-99"])("%s is not one of NASA's newest", async (date) => {
    const response = await translate(date);
    expect(response.status).toBe(404);
    expect(await codeOf(response)).toBe("not_found");
    expect(run).not.toHaveBeenCalled();
  });

  it.each(["today", "2026-12-19T00:00:00", " 2026-12-19", "", 20261219, null, ["2026-12-19"]])(
    "%j is not a date, and NASA is not asked",
    async (date) => {
      expect((await translate(date)).status).toBe(400);
      expect(nasa).not.toHaveBeenCalled();
    },
  );

  it.each(["{oops", "null", "[]", "{}"])("body %s", async (body) => {
    expect((await send("/translate", body)).status).toBe(400);
  });

  it("in a large body", async () => {
    expect((await send("/translate", { date: "2026-12-19", text: "x".repeat(2000) })).status).toBe(413);
  });

  it("from another website", async () => {
    expect((await send("/translate", { date: "2026-12-19" }, { Origin: "https://evil.test" })).status).toBe(403);
    expect(nasa).not.toHaveBeenCalled();
  });
});

describe("the limit", () => {
  it("is the visitor's own, and separate from the chat's", async () => {
    for (let i = 0; i < TRANSLATION_LIMIT; i++) expect((await translate()).status).toBe(200);
    const refused = await translate();
    expect(refused.status).toBe(429);
    expect(await codeOf(refused)).toBe("visitor_limit");
    expect((await translate("2026-12-19", "198.51.100.7")).status).toBe(200);

    run.mockResolvedValue({ response: "Rust." });
    for (let i = 0; i < VISITOR_LIMIT; i++) expect((await send("/", { message: "hi" })).status).toBe(200);
    expect((await send("/", { message: "hi" })).status).toBe(429);
  });

  it("forgets the visitor's address after the hour", async () => {
    const limiter = env.RATE_LIMITER.getByName("global");
    await limiter.consumeTranslation({ hour: "old", day: "old" }, Date.now() - 2 * 60 * 60 * 1000);
    await runDurableObjectAlarm(limiter);
    const left = await runInDurableObject(limiter, (_, state) => state.storage.sql.exec("SELECT key FROM counters").toArray());
    expect(left).toEqual([]);
  });
});

describe("when something fails", () => {
  it.each([
    ["the model is out of capacity", "3040: Capacity temporarily exceeded"],
    ["the model is retired", "5028: was deprecated"],
    ["the free allowance is used up", "3036: You have used up your daily free allocation"],
  ])("%s, no other model is asked and nothing is stored", async (_, message) => {
    run.mockRejectedValueOnce(new Error(message));
    const response = await translate();
    expect(response.status).toBe(502);
    expect(await codeOf(response)).toBe("unavailable");
    expect(run).toHaveBeenCalledOnce();
    expect(logged).toHaveBeenCalledOnce();

    expect((await translate()).status).toBe(200);
  });

  it("stops trying after a few attempts in an hour", async () => {
    run.mockRejectedValue(new Error("3040: Capacity temporarily exceeded"));
    for (let i = 0; i < TRANSLATION_ATTEMPTS + 2; i++) expect((await translate()).status).toBe(502);
    expect(run).toHaveBeenCalledTimes(TRANSLATION_ATTEMPTS);
  });

  it("asks no model when the translations have used up their share of the day", async () => {
    await env.RATE_LIMITER.getByName("global").spend("translations", VISITOR_DAILY_NEURONS);
    expect(await codeOf(await translate())).toBe("unavailable");
    expect(run).not.toHaveBeenCalled();
    // The chat goes on.
    run.mockResolvedValue({ response: "Rust." });
    expect((await send("/", { message: "hi" })).status).toBe(200);
  });

  it("books the second try too", async () => {
    // Enough for one try, not for two.
    await env.RATE_LIMITER.getByName("global").spend("translations", VISITOR_DAILY_NEURONS - 100);
    run.mockResolvedValue(answers(" "));
    expect((await translate()).status).toBe(502);
    expect(run).toHaveBeenCalledOnce();
  });

  it.each([
    ["is down", () => Promise.reject(new Error("network"))],
    ["answers with an error", () => Promise.resolve(new Response("", { status: 503 }))],
    ["sends something else", () => Promise.resolve(Response.json({ code: "gone" }))],
  ])("NASA %s", async (_, answer) => {
    nasa.mockImplementation(answer);
    expect(await codeOf(await translate())).toBe("unavailable");
    expect(run).not.toHaveBeenCalled();
  });

  it("a claim that was never finished runs out", async () => {
    const limiter = env.RATE_LIMITER.getByName("test");
    const now = Date.UTC(2100, 0, 1);
    expect(await limiter.claimTranslation("2100-01-01", now)).toBe("start");
    expect(await limiter.claimTranslation("2100-01-01", now + 1)).toBe("wait");
    expect(await limiter.claimTranslation("2100-01-01", now + TRANSLATION_CLAIM_MS)).toBe("start");
  });

  it("old translations are deleted", async () => {
    const limiter = env.RATE_LIMITER.getByName("test");
    const now = Date.UTC(2100, 0, 1);
    await limiter.saveTranslation("2099-12-01", TRANSLATED, Date.UTC(2099, 11, 1));
    await limiter.saveTranslation("2100-01-01", TRANSLATED, now);
    expect(await limiter.translation("2099-12-01")).toBeNull();
    expect(await limiter.translation("2100-01-01")).toEqual(TRANSLATED);
  });
});

describe("the model's answer", () => {
  it.each([
    ["is empty", answers(" ")],
    ["is cut off", answers(ARABIC, "length")],
    ["has no text", answers("بانوراما الشمس")],
    ["is in English", answers("Pinhole\n\nThe Sun's arc over 354 days, from 2 February 2025.")],
  ])("%s: it is asked once more, then given up", async (_, bad) => {
    run.mockResolvedValueOnce(bad);
    expect(await (await translate()).json()).toEqual(TRANSLATED);

    await reset();
    run.mockReset().mockResolvedValue(bad);
    expect((await translate()).status).toBe(502);
    expect(run).toHaveBeenCalledTimes(2);
  });

  it("lost a number: the better of two answers is used, and logged if one is still missing", async () => {
    run.mockResolvedValueOnce(answers("عنوان\n\nقوس الشمس.")).mockResolvedValueOnce(answers("عنوان\n\nعلى مدى 354 يومًا."));
    expect(await (await translate()).json()).toEqual({ title: "عنوان", explanation: "على مدى 354 يومًا." });
    expect(JSON.parse(warned.mock.calls[0]![0])).toMatchObject({ missing: ["2", "2025"] });
  });

  it("lost a number: it is still used if the second try fails or is too much for the day", async () => {
    const first = answers("عنوان\n\nعلى مدى 354 يومًا.");
    run.mockResolvedValueOnce(first).mockRejectedValueOnce(new Error("3040: Capacity temporarily exceeded"));
    expect(await (await translate()).json()).toEqual({ title: "عنوان", explanation: "على مدى 354 يومًا." });
    expect(run).toHaveBeenCalledTimes(2);

    await reset();
    run.mockReset().mockResolvedValue(first);
    // Enough for one try, not for two.
    await env.RATE_LIMITER.getByName("global").spend("translations", VISITOR_DAILY_NEURONS - 100);
    expect((await translate()).status).toBe(200);
    expect(run).toHaveBeenCalledOnce();
  });

  it("gets the digits 0-9 and no Markdown", async () => {
    run.mockResolvedValue(answers("# **بانوراما الشمس**\n\nقوس الشمس على مدى ٣٥٤ يومًا، من ٢ فبراير ٢٠٢٥."));
    expect(await (await translate()).json()).toEqual(TRANSLATED);
    expect(run).toHaveBeenCalledOnce();
  });
});

describe("cleanExplanation", () => {
  it.each([
    ["<strong>Explanation:</strong> One.<br>Two &amp; three&hellip;", "One.\nTwo & three…"],
    ["<p>One.</p><p>Two.</p>Tomorrow: something else", "One.\n\nTwo."],
    ["1&#8211;2&nbsp;km &unknown; &#x41; &lt;b&gt;", "1–2 km &unknown; A <b>"],
    ["One.<!-- note --><p></p><p></p><p>APOD's main NASA site is moving</p>", "One."],
  ])("%s", (html, text) => expect(cleanExplanation(html)).toBe(text));
});
