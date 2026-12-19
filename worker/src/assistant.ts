import type { ChatRequest, Language } from "./validation";

const MAX_RESPONSE_TOKENS = 600;

const SYSTEM_PROMPT =
  'You are the friendly astronomy assistant built into the "Solar System Visualization" app, ' +
  "a Flutter app that lets people explore the solar system, browse an astronomy timeline, and " +
  "take a quiz. Answer questions about planets, moons, space missions, and astronomy in general. " +
  "Keep replies conversational and concise (a few sentences, occasionally a short paragraph for " +
  "something that needs more detail) since this is a compact in-app chat panel, not a long-form " +
  "document. Reply in plain text, without Markdown. If a question is unrelated to space or " +
  "astronomy, politely steer the conversation back.";

const LANGUAGE_NAMES: Record<Language, string> = { ar: "Arabic", en: "English" };

/** Models mix dialects, digits and spellings in Arabic unless told otherwise. */
const languagePrompt = (language: Language): string =>
  ` Answer in the language of the user's last message; if it is unclear, answer in ${LANGUAGE_NAMES[language]}. ` +
  "In Arabic, write clear Modern Standard Arabic with the digits 0-9, and use these names: " +
  "عطارد، الزهرة، الأرض، المريخ، المشتري، زحل، أورانوس، نبتون، بلوتو (كوكب قزم).";

export interface Answer {
  reply: string;
  /** The model that wrote the reply. */
  model: string;
}

/**
 * Asks `model`, and `fallback` once if the first is retired or unavailable.
 * Throws if no model answers.
 */
export async function askAssistant(ai: Ai, model: string, fallback: string, chat: ChatRequest): Promise<Answer> {
  try {
    return { reply: await askModel(ai, model, chat), model };
  } catch (error) {
    if (!isModelUnavailable(error)) throw error;
    const reply = await askModel(ai, fallback, chat);
    console.warn(JSON.stringify({ event: "fallback_model_answered", model: fallback, instead_of: model, error: error.message }));
    return { reply, model: fallback };
  }
}

/** Returns the model's answer. Throws if the call fails or the answer is empty. */
async function askModel(ai: Ai, model: string, chat: ChatRequest): Promise<string> {
  const context =
    chat.selectedPlanet === null ? "" : `\n\nThe user currently has ${chat.selectedPlanet} selected in the app.`;

  const language = chat.language === null ? "" : languagePrompt(chat.language);

  const result = await ai.run(model, {
    messages: [
      { role: "system", content: SYSTEM_PROMPT + language + context },
      ...chat.history,
      { role: "user", content: chat.message },
    ],
    max_tokens: MAX_RESPONSE_TOKENS,
    // Reasoning is on by default and counts against max_tokens, which can leave no answer at all.
    chat_template_kwargs: { enable_thinking: false },
  });

  const reply = extractReply(result);
  if (reply === null) throw new EmptyReplyError();
  return reply;
}

/** The model answered, but without text. Another model may do better. */
class EmptyReplyError extends Error {
  constructor() {
    super("The model returned no text");
  }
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

/**
 * True if this model can't answer but another one might: retired (5028), not
 * found (5007, 3042), not allowed on this account or plan (5018, 3041, 5035) or
 * out of capacity (3040). The messages start with the code. Also true for an
 * empty answer.
 * https://developers.cloudflare.com/workers-ai/platform/errors/
 */
function isModelUnavailable(error: unknown): error is Error {
  if (error instanceof EmptyReplyError) return true;
  return (
    error instanceof Error &&
    /\b(5028|5007|3042|5018|3041|5035|3040)\b|was deprecated|no such model|capacity temporarily exceeded/i.test(error.message)
  );
}

/** True for Workers AI error 3036: the free daily Neurons are used up. */
export function isQuotaError(error: unknown): boolean {
  return error instanceof Error && /\b3036\b|daily free allocation/i.test(error.message);
}
