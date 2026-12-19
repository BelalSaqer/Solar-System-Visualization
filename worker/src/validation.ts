export const MAX_MESSAGE_LENGTH = 500;
export const MAX_HISTORY_MESSAGES = 10;

/** The app sends the whole conversation each time, so this leaves room for a long one. */
export const MAX_BODY_BYTES = 128 * 1024;

/** The bodies the app can select. Only these names may reach the system prompt. */
const SELECTABLE_PLANETS: ReadonlySet<string> = new Set([
  "Mercury",
  "Venus",
  "Earth",
  "Mars",
  "Jupiter",
  "Saturn",
  "Uranus",
  "Neptune",
  "Pluto",
]);

export interface ChatTurn {
  role: "user" | "assistant";
  content: string;
}

/** The languages of the app. */
export type Language = "ar" | "en";

export interface ChatRequest {
  message: string;
  history: ChatTurn[];
  selectedPlanet: string | null;
  /** The language the app is shown in. Null from versions before 2.1, which don't send it. */
  language: Language | null;
}

/** Says what went wrong, for an app that shows it in the user's language. */
export type ErrorCode =
  | "bad_request"
  | "conversation_too_long"
  | "visitor_limit"
  | "visitor_daily_limit"
  | "daily_limit"
  | "not_found"
  | "unavailable";

/** A problem with the request itself. The message is safe to show to the user. */
export class RequestError extends Error {
  constructor(
    readonly status: number,
    message: string,
    readonly code: ErrorCode = "bad_request",
  ) {
    super(message);
  }
}

/** Reads the body, giving up as soon as it passes `maxBytes`, whatever Content-Length claims. */
export async function readBody(request: Request, maxBytes = MAX_BODY_BYTES): Promise<string> {
  if (request.body === null) return "";

  const decoder = new TextDecoder();
  let received = 0;
  let text = "";
  for await (const chunk of request.body) {
    received += chunk.byteLength;
    if (received > maxBytes) throw new RequestError(413, "The conversation is too long to send.", "conversation_too_long");
    text += decoder.decode(chunk, { stream: true });
  }
  return text + decoder.decode();
}

export function parseChatRequest(text: string): ChatRequest {
  let body: unknown;
  try {
    body = JSON.parse(text);
  } catch {
    throw new RequestError(400, "Invalid JSON body");
  }
  if (!isObject(body)) throw new RequestError(400, "The body must be a JSON object");

  if (typeof body.message !== "string" || body.message.trim() === "") {
    throw new RequestError(400, "message is required");
  }
  const message = body.message.trim();
  if (message.length > MAX_MESSAGE_LENGTH) {
    throw new RequestError(400, `message must be ${MAX_MESSAGE_LENGTH} characters or fewer`);
  }

  return {
    message,
    history: parseHistory(body.history),
    selectedPlanet:
      typeof body.selectedPlanet === "string" && SELECTABLE_PLANETS.has(body.selectedPlanet)
        ? body.selectedPlanet
        : null,
    language: body.language === "ar" || body.language === "en" ? body.language : null,
  };
}

/** The day of the entry to translate. Nothing else in the body is read: the text itself comes from NASA. */
export function parseTranslationRequest(text: string): string {
  let body: unknown;
  try {
    body = JSON.parse(text);
  } catch {
    throw new RequestError(400, "Invalid JSON body");
  }
  if (!isObject(body) || typeof body.date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(body.date)) {
    throw new RequestError(400, "date is required, like 2026-12-19");
  }
  return body.date;
}

/**
 * Keeps the most recent usable turns. History is context only, so a bad entry is
 * skipped and a long one shortened instead of refusing the whole message.
 */
function parseHistory(history: unknown): ChatTurn[] {
  if (!Array.isArray(history)) return [];

  const turns: ChatTurn[] = [];
  for (const turn of history.slice(-MAX_HISTORY_MESSAGES) as unknown[]) {
    if (!isObject(turn) || typeof turn.content !== "string") continue;
    const content = turn.content.slice(0, MAX_MESSAGE_LENGTH).trim();
    if (content === "") continue;
    turns.push({ role: turn.role === "assistant" ? "assistant" : "user", content });
  }
  return turns;
}

function isObject(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}
