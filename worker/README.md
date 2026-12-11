# solar-system-chat

The Cloudflare Worker behind the app's "Ask AI" panel. It checks the request, counts it
against two limits, asks a Workers AI model and returns the answer. It needs no API key and
no secret, and everything it uses is on the Workers Free plan.

| File | Job |
|---|---|
| `src/index.ts` | Request flow, status codes, error messages |
| `src/validation.ts` | Body size, message, history, allowed planet names |
| `src/rate_limiter.ts` | Durable Object that counts messages |
| `src/assistant.ts` | System prompt, model call, fallback model, reading the reply |
| `src/cors.ts` | Which websites may call the Worker |

## Request and reply

```http
POST /
{ "message": "Why is Mars red?", "history": [{ "role": "user", "content": "..." }], "selectedPlanet": "Mars" }

200 { "reply": "..." }
4xx / 5xx { "error": "text that can be shown to the user" }
```

Only `message` is required, up to 500 characters. From `history`, the last 10 turns are used
and each is cut to 500 characters. A `selectedPlanet` the app does not know is ignored.

| Status | When |
|---|---|
| 400, 413 | Invalid or oversized body |
| 403 | Called from another website |
| 429 | 20 messages an hour from one visitor, or 300 a day from everyone, or the free Workers AI allowance is used up |
| 502 | No model answered, or the answer had no text |
| 503 | The rate limiter failed. The message is refused, not let through uncounted |

## Work on it

Needs Node 22 or newer.

```bash
npm ci
npm test            # no account needed, the model is faked
npm run typecheck   # also regenerates worker-configuration.d.ts from wrangler.toml
npm run dev         # needs `npx wrangler login`; real model calls use the free allowance
```

## Deploy

```bash
npx wrangler deploy
```

A new account needs `npx wrangler login` first. Wrangler then prints the Worker's address,
which the app reads from its chat service.

## Change the model

Cloudflare retires models from time to time. Both models are named in `wrangler.toml`:

| Setting | Model | Used |
|---|---|---|
| `CHAT_MODEL` | `@cf/google/gemma-4-26b-a4b-it` | Always first |
| `CHAT_FALLBACK_MODEL` | `@cf/zai-org/glm-4.7-flash` | Once per message, if the first is retired, unknown, not allowed or out of capacity |

To replace one, change it there and deploy. The Worker reads both reply formats that Workers
AI models use. When the fallback answers, the Worker logs `fallback_model_answered` and the
`X-Chat-Model` header of the reply starts with `fallback`. The weekly live check reports that.

The daily limit of 300 assumes about 30 Neurons for the longest possible message, with either
model, which stays inside the free 10,000. Check the
[prices](https://developers.cloudflare.com/workers-ai/platform/pricing/) when switching, and
adjust `DAILY_LIMIT` in `src/rate_limiter.ts` if a model costs more.
