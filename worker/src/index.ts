import { waitUntil } from "cloudflare:workers";
import { type ApodTexts, fetchNewestApods } from "./apod";
import { askAssistant, isQuotaError } from "./assistant";
import { corsHeaders, isAllowedOrigin } from "./cors";
import { bookedAi, LimitError } from "./cost";
import { type LimitResult, RateLimiter, visitorKeys } from "./rate_limiter";
import { type Translation, translateApod } from "./translation";
import {
  type ChatRequest,
  type ErrorCode,
  parseChatRequest,
  parseTranslationRequest,
  readBody,
  RequestError,
} from "./validation";

export { RateLimiter };

const UNAVAILABLE = "The assistant is unavailable right now. Please try again later.";
const LIMIT_REACHED = {
  visitor_limit: "You've reached the chat limit for this hour. Please try again later.",
  visitor_daily_limit: "You've reached the chat limit for today. It resets at 00:00 UTC.",
  daily_limit: "The assistant has reached its free limit for today. It resets at 00:00 UTC.",
};
const TRANSLATION_UNAVAILABLE = "The translation is unavailable right now. Please try again later.";
const TRANSLATION_LIMIT_REACHED = "You've asked for too many translations this hour. Please try again later.";

const MAX_TRANSLATION_BODY_BYTES = 1024;

/** How long to wait for a translation that another visitor started. The app gives up after 60 seconds. */
const WAIT_FOR_OTHERS_MS = 40_000;
const ASK_AGAIN_MS = 1000;

type Reply = (
  status: number,
  data: { reply: string } | Translation | { error: string; code: ErrorCode },
  headers?: Record<string, string>,
) => Response;

export default {
  async fetch(request, env): Promise<Response> {
    const origin = request.headers.get("Origin");
    const reply: Reply = (status, data, headers = {}) =>
      Response.json(data, { status, headers: { ...corsHeaders(origin), ...headers } });

    if (!isAllowedOrigin(origin)) return reply(403, { error: "This origin is not allowed", code: "bad_request" });
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: corsHeaders(origin) });
    if (request.method !== "POST") return reply(405, { error: "Method not allowed", code: "bad_request" });

    try {
      // Every other path is the chat, as it was before there was a second job.
      return new URL(request.url).pathname === "/translate"
        ? await answerTranslation(request, env, reply)
        : await answerChat(request, env, reply);
    } catch (error) {
      if (error instanceof RequestError) return reply(error.status, { error: error.message, code: error.code });
      logError("read_body_failed", error);
      return reply(400, { error: "The request could not be read", code: "bad_request" });
    }
  },
} satisfies ExportedHandler<Env>;

/** Throws only if the request itself can't be read. */
async function answerChat(request: Request, env: Env, reply: Reply): Promise<Response> {
  const chat: ChatRequest = parseChatRequest(await readBody(request));

  const visitor = visitorOf(request);
  const refused = (limit: Exclude<LimitResult, "allowed">) => reply(429, { error: LIMIT_REACHED[limit], code: limit });

  let limit: LimitResult;
  try {
    limit = await limiterOf(env).consume(visitor);
  } catch (error) {
    // Refuse instead of answering uncounted: the free quota is shared by everyone.
    logError("rate_limiter_failed", error);
    return reply(503, { error: UNAVAILABLE, code: "unavailable" });
  }
  if (limit !== "allowed") return refused(limit);

  try {
    const answer = await askAssistant(bookedModels(env, visitor.day), env, chat);
    // Tells the weekly live check when the fallback had to step in.
    const answeredBy = answer.model === env.CHAT_MODEL ? "primary" : "fallback";
    return reply(200, { reply: answer.reply }, { "X-Chat-Model": `${answeredBy}; ${answer.model}` });
  } catch (error) {
    if (error instanceof LimitError) return refused(error.limit);
    logError("model_call_failed", error, { model: env.CHAT_MODEL });
    return isQuotaError(error)
      ? refused("daily_limit")
      : reply(502, { error: UNAVAILABLE, code: "unavailable" });
  }
}

/**
 * Answers with the Arabic translation of one of NASA's newest entries. The
 * request names only its date, and the text comes from NASA: otherwise anyone
 * could have anything translated here. Throws only if the request can't be read.
 */
async function answerTranslation(request: Request, env: Env, reply: Reply): Promise<Response> {
  const date = parseTranslationRequest(await readBody(request, MAX_TRANSLATION_BODY_BYTES));
  const unavailable = () => reply(502, { error: TRANSLATION_UNAVAILABLE, code: "unavailable" });

  try {
    const limiter = limiterOf(env);
    if (!(await limiter.consumeTranslation(visitorOf(request)))) {
      return reply(429, { error: TRANSLATION_LIMIT_REACHED, code: "visitor_limit" });
    }
    const stored = await limiter.translation(date);
    if (stored !== null) return reply(200, stored);

    const apod = (await fetchNewestApods()).find((entry) => entry.date === date);
    if (apod === undefined) return reply(404, { error: "Only NASA's newest pictures can be translated", code: "not_found" });

    const giveUpAt = Date.now() + WAIT_FOR_OTHERS_MS;
    for (;;) {
      const claim = await limiter.claimTranslation(date);
      if (claim === "too_many_attempts") return unavailable();
      if (claim === "start") {
        const work = translateAndStore(env, apod);
        // Also finished and stored if this visitor leaves in the meantime.
        waitUntil(work.catch(() => {}));
        return reply(200, await work);
      }
      if (Date.now() > giveUpAt) return unavailable();
      await scheduler.wait(ASK_AGAIN_MS);
      const finished = await limiter.translation(date);
      if (finished !== null) return reply(200, finished);
    }
  } catch (error) {
    logError("translation_failed", error, { date, model: env.CHAT_MODEL });
    return unavailable();
  }
}

async function translateAndStore(env: Env, apod: ApodTexts): Promise<Translation> {
  const limiter = limiterOf(env);
  // It may have been stored between looking for it and claiming it.
  const stored = await limiter.translation(apod.date);
  if (stored !== null) {
    await limiter.releaseTranslation(apod.date);
    return stored;
  }
  try {
    const translation = await translateApod(bookedModels(env, "translations"), env.CHAT_MODEL, apod);
    await limiter.saveTranslation(apod.date, translation);
    return translation;
  } catch (error) {
    await limiter.releaseTranslation(apod.date);
    throw error;
  }
}

const limiterOf = (env: Env) => env.RATE_LIMITER.getByName("global");
/** The models, with every call booked for [who]: see [RateLimiter.spend]. */
const bookedModels = (env: Env, who: string) => bookedAi(env.AI, (neurons) => limiterOf(env).spend(who, neurons));
const visitorOf = (request: Request) => visitorKeys(request.headers.get("CF-Connecting-IP"));

function logError(event: string, error: unknown, details: Record<string, string> = {}): void {
  console.error(JSON.stringify({ event, ...details, error: error instanceof Error ? error.message : String(error) }));
}
