import type { ModelRunner } from "./cost";
import type { ChatRequest, Language } from "./validation";

const MAX_RESPONSE_TOKENS = 600;
/** The fallback for Arabic costs about three times as much, and its long answers had more mistakes. */
const MAX_ARABIC_FALLBACK_TOKENS = 300;

const SYSTEM_PROMPT =
  'You are the friendly astronomy assistant built into the "Solar System Visualization" app, ' +
  "a Flutter app that lets people explore the solar system, browse an astronomy timeline, and " +
  "take a quiz. Answer questions about planets, moons, space missions, and astronomy in general. " +
  "Keep replies conversational and concise (a few sentences, occasionally a short paragraph for " +
  "something that needs more detail) since this is a compact in-app chat panel, not a long-form " +
  "document. Reply in plain text, without Markdown. Don't state exact dates, years or numbers " +
  "unless you are sure of them; prefer a general statement (for example 'in the early 1980s'). " +
  "Keep answers short and don't contradict yourself. If a question is unrelated to space or " +
  "astronomy, politely steer the conversation back.";

const LANGUAGE_NAMES: Record<Language, string> = { ar: "Arabic", en: "English" };

/** The planets' names in Arabic, for prompts. */
export const ARABIC_NAMES = "عطارد، الزهرة، الأرض، المريخ، المشتري، زحل، أورانوس، نبتون، بلوتو (كوكب قزم)";

/** Models mix dialects, digits and spellings in Arabic unless told otherwise. */
const languagePrompt = (language: Language): string =>
  ` Answer in the language of the user's last message; if it is unclear, answer in ${LANGUAGE_NAMES[language]}. ` +
  "In Arabic, write clear Modern Standard Arabic with the digits 0-9, and use these names: " +
  `${ARABIC_NAMES}.`;

/** The settings in wrangler.toml that name the models. */
export type Models = Pick<Env, "CHAT_MODEL" | "CHAT_FALLBACK_MODEL" | "CHAT_FALLBACK_MODEL_AR">;

export interface Answer {
  reply: string;
  /** The model that wrote the reply. */
  model: string;
}

/**
 * True if the answer will be in Arabic: the question has Arabic letters, or no
 * letters at all while the app is in Arabic.
 */
function isArabicQuestion({ message, language }: ChatRequest): boolean {
  return /\p{Script=Arabic}/u.test(message) || (language === "ar" && !/\p{L}/u.test(message));
}

/**
 * Asks the main model, and one fallback once if the first is retired or
 * unavailable. Arabic questions have their own fallback, because the other one
 * writes poor Arabic. Throws if no model answers.
 */
export async function askAssistant(ai: ModelRunner, models: Models, chat: ChatRequest): Promise<Answer> {
  const model = models.CHAT_MODEL;
  try {
    return { reply: await askModel(ai, model, chat, MAX_RESPONSE_TOKENS), model };
  } catch (error) {
    if (!isModelUnavailable(error)) throw error;
    const arabic = isArabicQuestion(chat);
    const fallback = arabic ? models.CHAT_FALLBACK_MODEL_AR : models.CHAT_FALLBACK_MODEL;
    const reply = await askModel(ai, fallback, chat, arabic ? MAX_ARABIC_FALLBACK_TOKENS : MAX_RESPONSE_TOKENS);
    console.warn(JSON.stringify({ event: "fallback_model_answered", model: fallback, instead_of: model, error: error.message }));
    return { reply, model: fallback };
  }
}

/** Returns the model's answer. Throws if the call fails or the answer is empty. */
async function askModel(ai: ModelRunner, model: string, chat: ChatRequest, maxTokens: number): Promise<string> {
  const context =
    chat.selectedPlanet === null ? "" : `\n\nThe user currently has ${chat.selectedPlanet} selected in the app.`;

  const language = chat.language === null ? "" : languagePrompt(chat.language);

  const result = await ai.run(model, {
    messages: [
      { role: "system", content: SYSTEM_PROMPT + language + context },
      ...chat.history,
      { role: "user", content: chat.message },
    ],
    max_tokens: maxTokens,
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
