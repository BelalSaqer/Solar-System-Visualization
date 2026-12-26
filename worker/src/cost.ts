import type { LimitResult } from "./rate_limiter";

/** Neurons for a million tokens in and out: https://developers.cloudflare.com/workers-ai/platform/pricing/ */
const PRICES: Record<string, { input: number; output: number }> = {
  "@cf/google/gemma-4-26b-a4b-it": { input: 9091, output: 27273 },
  "@cf/zai-org/glm-4.7-flash": { input: 5500, output: 36364 },
  "@cf/meta/llama-4-scout-17b-16e-instruct": { input: 24545, output: 77273 },
};

/** For a model that is missing above: as dear as the dearest one. */
const UNKNOWN_PRICE = {
  input: Math.max(...Object.values(PRICES).map((price) => price.input)),
  output: Math.max(...Object.values(PRICES).map((price) => price.output)),
};

export interface ModelInput {
  messages: { role: string; content: string }[];
  max_tokens: number;
  [option: string]: unknown;
}

/** The part of the Workers AI binding that is used here. */
export interface ModelRunner {
  run(model: string, input: ModelInput): Promise<unknown>;
}

export const hasPrice = (model: string): boolean => Object.hasOwn(PRICES, model);

/**
 * The most Neurons a call can cost. A token is at least one byte, so the bytes
 * sent are never fewer than the tokens, in any language. Real calls cost about
 * a quarter of this.
 */
export function maxNeurons(model: string, { messages, max_tokens }: ModelInput): number {
  const price = hasPrice(model) ? PRICES[model]! : UNKNOWN_PRICE;
  const bytes = new TextEncoder().encode(JSON.stringify(messages)).length;
  return Math.ceil((bytes * price.input + max_tokens * price.output) / 1_000_000);
}

/** A model was not asked, because today's Neurons don't allow it. */
export class LimitError extends Error {
  constructor(readonly limit: Exclude<LimitResult, "allowed">) {
    super(`Not asked: ${limit}`);
  }
}

/** Runs models, but books the most each call can cost first. Throws [LimitError] if that is too much. */
export function bookedAi(ai: Ai, book: (neurons: number) => Promise<LimitResult>): ModelRunner {
  return {
    async run(model, input) {
      const limit = await book(maxNeurons(model, input));
      if (limit !== "allowed") throw new LimitError(limit);
      return ai.run(model, input);
    },
  };
}
