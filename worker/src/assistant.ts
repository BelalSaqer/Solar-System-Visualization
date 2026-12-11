import type { ChatRequest } from "./validation";

const MAX_RESPONSE_TOKENS = 600;

const SYSTEM_PROMPT =
  'You are the friendly astronomy assistant built into the "Solar System Visualization" app, ' +
  "a Flutter app that lets people explore the solar system, browse an astronomy timeline, and " +
  "take a quiz. Answer questions about planets, moons, space missions, and astronomy in general. " +
  "Keep replies conversational and concise (a few sentences, occasionally a short paragraph for " +
  "something that needs more detail) since this is a compact in-app chat panel, not a long-form " +
  "document. Reply in plain text, without Markdown. If a question is unrelated to space or " +
  "astronomy, politely steer the conversation back.";

/** Asks the model and returns its answer. Throws if the call fails or the answer is empty. */
export async function askAssistant(ai: Ai, model: string, chat: ChatRequest): Promise<string> {
  const context =
    chat.selectedPlanet === null ? "" : `\n\nThe user currently has ${chat.selectedPlanet} selected in the app.`;

  const result = await ai.run(model, {
    messages: [
      { role: "system", content: SYSTEM_PROMPT + context },
      ...chat.history,
      { role: "user", content: chat.message },
    ],
    max_tokens: MAX_RESPONSE_TOKENS,
    // Reasoning is on by default and counts against max_tokens, which can leave no answer at all.
    chat_template_kwargs: { enable_thinking: false },
  });

  const reply = extractReply(result);
  if (reply === null) throw new Error("The model returned no text");
  return reply;
}

/**
 * Workers AI models answer in one of two shapes: `{ response }` (older ones) or
 * the OpenAI `{ choices: [{ message: { content } }] }`. Reading both is what makes
 * switching models a one-line change.
 */
export function extractReply(result: unknown): string | null {
  const { response, choices } = (result ?? {}) as {
    response?: unknown;
    choices?: { message?: { content?: unknown } }[];
  };
  for (const text of [response, choices?.[0]?.message?.content]) {
    if (typeof text === "string" && text.trim() !== "") return text.trim();
  }
  return null;
}

/** True for Workers AI error 3036: the free daily Neurons are used up. */
export function isQuotaError(error: unknown): boolean {
  return error instanceof Error && /\b3036\b|daily free allocation/i.test(error.message);
}
