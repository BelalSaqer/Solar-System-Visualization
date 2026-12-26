import { env } from "cloudflare:workers";
import { describe, expect, it } from "vitest";
import { hasPrice, maxNeurons } from "../src/cost";

const input = (content: string, max_tokens = 600) => ({ messages: [{ role: "user", content }], max_tokens });

describe("maxNeurons", () => {
  it("knows the price of every model in wrangler.toml", () => {
    for (const model of [env.CHAT_MODEL, env.CHAT_FALLBACK_MODEL, env.CHAT_FALLBACK_MODEL_AR]) {
      expect(hasPrice(model), model).toBe(true);
    }
  });

  it("counts bytes, not characters", () => {
    const cost = (text: string) => maxNeurons(env.CHAT_MODEL, input(text, 0));
    expect(cost("a".repeat(5000))).toBe(46);
    expect(cost("م".repeat(5000))).toBe(92);
    expect(cost("අ".repeat(5000))).toBe(137);
  });

  it("counts the longest answer the model may give", () => {
    expect(maxNeurons(env.CHAT_MODEL, input("", 1_000_000))).toBe(27_274);
  });

  it("takes an unknown model for the dearest", () => {
    expect(maxNeurons("@cf/new/model", input("hi"))).toBe(maxNeurons(env.CHAT_FALLBACK_MODEL_AR, input("hi")));
    expect(maxNeurons("toString", input("hi"))).toBe(maxNeurons("@cf/new/model", input("hi")));
  });
});
