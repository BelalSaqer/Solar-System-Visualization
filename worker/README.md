# solar-system-chat

The Cloudflare Worker behind the app's "Ask AI" panel and the Arabic translation of NASA's
[picture of the day](#translation). For the chat it checks the request, checks
the limits, asks a Workers AI model and returns the answer. It needs no API key and
no secret, and everything it uses is on the Workers Free plan.

| File | Job |
|---|---|
| `src/index.ts` | Request flow, status codes, error messages |
| `src/validation.ts` | Body size, message, history, allowed planet names |
| `src/rate_limiter.ts` | Durable Object that counts requests and Neurons, and keeps the translations |
| `src/cost.ts` | Prices of the models, and what a call can cost at most |
| `src/assistant.ts` | System prompt, model call, fallback model, reading the reply |
| `src/translation.ts` | Translation prompt, model call, checking the answer |
| `src/apod.ts` | NASA's newest entries as plain text |
| `src/cors.ts` | Which websites may call the Worker |

## Chat: request and reply

```http
POST /
{ "message": "Why is Mars red?", "history": [{ "role": "user", "content": "..." }], "selectedPlanet": "Mars", "language": "ar" }

200 { "reply": "..." }
4xx / 5xx { "error": "English text that can be shown to the user", "code": "daily_limit" }
```

Only `message` is required, up to 500 characters. From `history`, the last 10 turns are used
and each is cut to 500 characters. A `selectedPlanet` the app does not know is ignored.
`language` is the app's, `ar` or `en`: the model answers in the language of the question, and in
this one if that is unclear. Anything else is ignored, as in versions before 2.1, which send none.

The app shows its own text for each `code`, so that it is in the user's language. The codes are
in `src/validation.ts`.

| Status | When |
|---|---|
| 400, 413 | Invalid or oversized body |
| 403 | Called from another website |
| 429 | 20 messages an hour or 1,500 Neurons a day from one visitor, or 5,500 Neurons a day from everyone ([costs](#limits-and-costs)), or the free Workers AI allowance is used up |
| 502 | No model answered, the answer had no text, or its cost could not be booked |
| 503 | The message could not be counted. It is refused, not let through |

## Translation

```http
POST /translate
{ "date": "2026-12-19" }

200 { "title": "...", "explanation": "..." }
4xx / 5xx { "error": "English text", "code": "unavailable" }
```

**The Worker never translates text it is sent**, or it would be a free translation service for
anyone. It reads only the date, gets NASA's list from the same address as the app, and
translates the entry of that date if it is one of the 3 newest. NASA has more than 11,000
entries; with all of them allowed, one person could use up the free allowance on old ones.

**Each date is translated once.** The result is stored in the Durable Object, which is free, the
same for the whole world and up to date at once. Workers KV can take a minute to show a new
value elsewhere. If two people ask at the same moment, the second waits for the first one's
result. Translations are deleted after 14 days, when a new one is stored.

| Status | `code` | When |
|---|---|---|
| 400, 413 | `bad_request` | Not a date, or a body of more than 1,024 bytes |
| 403 | `bad_request` | Called from another website |
| 404 | `not_found` | The date is not one of NASA's 3 newest entries |
| 429 | `visitor_limit` | 10 requests an hour from one visitor. These are counted apart from chat messages |
| 502 | `unavailable` | NASA, the model or the Durable Object failed, the answer was unusable, or the day's Neurons are used up |

Only `CHAT_MODEL` translates; there is no fallback. An answer that is cut off, empty or not in
Arabic is never stored. If one is unusable or lost a number, the model is asked once more. If a
number is still missing, the better answer is used and `translation_without_numbers` is logged,
because a number may rightly have become a word. A date gets 3 attempts an hour.

One translation costs 12 to 14 Neurons (measured with three real entries in December 2026, about
500 tokens in and 300 out), so about 0.14 % of the free 10,000 a day.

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
which the app has in `lib/services/worker_endpoint.dart`.

## Change the model

Cloudflare retires models from time to time. The models are named in `wrangler.toml`:

| Setting | Model | Used |
|---|---|---|
| `CHAT_MODEL` | `@cf/google/gemma-4-26b-a4b-it` | Always first |
| `CHAT_FALLBACK_MODEL` | `@cf/zai-org/glm-4.7-flash` | Once per message, if the first is retired, unknown, not allowed, out of capacity or sends an empty answer |
| `CHAT_FALLBACK_MODEL_AR` | `@cf/meta/llama-4-scout-17b-16e-instruct` | Instead of `CHAT_FALLBACK_MODEL` when the question is in Arabic. Its answers stop at 300 tokens, the others at 600 |

To replace one, change it there, add its price to `src/cost.ts` and deploy. A model without a price
counts as the dearest one, so nothing breaks, but the day ends earlier. The Worker reads both reply formats that Workers
AI models use. When the fallback answers, the Worker logs `fallback_model_answered` and the
`X-Chat-Model` header of the reply starts with `fallback`. The weekly live check reports that.

A question is in Arabic if it has Arabic letters, or no letters at all while the app is in Arabic.
It has its own fallback because GLM 4.7 Flash invented words and got facts wrong in two of three Arabic
answers in December 2026. Llama 4 Scout answered the same three questions clearly. To try another model,
set it as `CHAT_MODEL` for one local run: `npx wrangler dev --var CHAT_MODEL:<model>`.

Measured in December 2026 with Arabic questions, which cost more than English ones:

| Model | Short question | Longest possible, with a full history |
|---|---|---|
| Gemma 4 26B | 3 to 5 Neurons | about 37 |
| GLM 4.7 Flash | 4 to 8 | about 36 |
| Llama 4 Scout | 10 to 12 | about 87 |

## Limits and costs

The account has 10,000 free Neurons a day, until 00:00 UTC, and shares them with another project that
needs up to about 4,300. So this Worker stops at 5,500 a day, chat and translations together. One
visitor can use 1,500 of them. All translations together count as one visitor.

Before every call, also of a fallback model and for a second try, the Worker books the most the call can
cost: one token for every byte sent, because a token is never smaller, and the longest answer allowed. If
that is more than is left, no model is asked. Messages are not counted for the day, because one can cost
3 Neurons and another, made for it, 600.

A first question books about 28 Neurons and really costs 3 to 8, so a day has room for about 190 of
them, or for about 75 to 115 messages in long conversations. One visitor can send about 20 to 30 messages
in one conversation. If the daily limit is ever reached by real visitors, the next step is to give
back what a call didn't use.

If the free allowance still runs out, Workers AI refuses further calls until 00:00 UTC (error 3036) and
the app says so. Nobody is billed.

A visitor is an IP address. IPv6 addresses are counted by their first 64 bits for the hour and
48 bits for the day, because one customer often gets a whole block. Several people behind one
address share its limits. Someone with four addresses can still use up this Worker's day:
the limits protect the free allowance and the other project, not this service. If that becomes a problem, Cloudflare
Turnstile is the next step.

## Logs

Only the Worker's own messages are kept: errors, `fallback_model_answered` and `translation_without_numbers`. They contain no
addresses and no message text, and Workers Logs keeps them for 3 days on the Free plan.
Invocation logs, which would keep every request's headers, are off in `wrangler.toml`. Check the
[prices](https://developers.cloudflare.com/workers-ai/platform/pricing/) when switching, and
update `src/cost.ts`.
