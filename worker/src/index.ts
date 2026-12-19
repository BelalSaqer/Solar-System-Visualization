import { askAssistant, isQuotaError } from "./assistant";
import { corsHeaders, isAllowedOrigin } from "./cors";
import { type LimitResult, RateLimiter, visitorKeys } from "./rate_limiter";
import { type ChatRequest, type ErrorCode, parseChatRequest, readBody, RequestError } from "./validation";

export { RateLimiter };

const UNAVAILABLE = "The assistant is unavailable right now. Please try again later.";
const DAILY_LIMIT_REACHED = "The assistant has reached its free limit for today. It resets at 00:00 UTC.";
const VISITOR_LIMIT_REACHED = "You've reached the chat limit for this hour. Please try again later.";
const VISITOR_DAILY_LIMIT_REACHED = "You've reached the chat limit for today. It resets at 00:00 UTC.";

export default {
  async fetch(request, env): Promise<Response> {
    const origin = request.headers.get("Origin");
    const reply = (
      status: number,
      data: { reply: string } | { error: string; code: ErrorCode },
      headers: Record<string, string> = {},
    ): Response => Response.json(data, { status, headers: { ...corsHeaders(origin), ...headers } });

    if (!isAllowedOrigin(origin)) return reply(403, { error: "This origin is not allowed", code: "bad_request" });
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: corsHeaders(origin) });
    if (request.method !== "POST") return reply(405, { error: "Method not allowed", code: "bad_request" });

    let chat: ChatRequest;
    try {
      chat = parseChatRequest(await readBody(request));
    } catch (error) {
      if (error instanceof RequestError) return reply(error.status, { error: error.message, code: error.code });
      logError("read_body_failed", error);
      return reply(400, { error: "The request could not be read", code: "bad_request" });
    }

    let limit: LimitResult;
    try {
      limit = await env.RATE_LIMITER.getByName("global").consume(visitorKeys(request.headers.get("CF-Connecting-IP")));
    } catch (error) {
      // Refuse instead of answering uncounted: the free quota is shared by everyone.
      logError("rate_limiter_failed", error);
      return reply(503, { error: UNAVAILABLE, code: "unavailable" });
    }
    if (limit === "visitor_limit") return reply(429, { error: VISITOR_LIMIT_REACHED, code: limit });
    if (limit === "visitor_daily_limit") return reply(429, { error: VISITOR_DAILY_LIMIT_REACHED, code: limit });
    if (limit === "daily_limit") return reply(429, { error: DAILY_LIMIT_REACHED, code: limit });

    try {
      const answer = await askAssistant(env.AI, env.CHAT_MODEL, env.CHAT_FALLBACK_MODEL, chat);
      // Tells the weekly live check when the fallback had to step in.
      const answeredBy = answer.model === env.CHAT_MODEL ? "primary" : "fallback";
      return reply(200, { reply: answer.reply }, { "X-Chat-Model": `${answeredBy}; ${answer.model}` });
    } catch (error) {
      logError("model_call_failed", error, { model: env.CHAT_MODEL, fallback: env.CHAT_FALLBACK_MODEL });
      return isQuotaError(error)
        ? reply(429, { error: DAILY_LIMIT_REACHED, code: "daily_limit" })
        : reply(502, { error: UNAVAILABLE, code: "unavailable" });
    }
  },
} satisfies ExportedHandler<Env>;

function logError(event: string, error: unknown, details: Record<string, string> = {}): void {
  console.error(JSON.stringify({ event, ...details, error: error instanceof Error ? error.message : String(error) }));
}
