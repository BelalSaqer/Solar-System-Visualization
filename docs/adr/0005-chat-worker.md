# 5. Chat on Workers AI, counted by a Durable Object

## Context

The chat must cost nothing, also when someone abuses it. The free Workers AI allowance is shared by all visitors. Version 1
counted messages in Workers KV, which is only consistent after some time: parallel requests could pass the limit, and the free plan
allows 1,000 KV writes a day. Cloudflare also retires models with a few weeks of notice.

## Decision

- One Durable Object counts every message before the model is asked: 20 an hour for each visitor and 300 a day for everyone. Even 300 of
  the longest messages stay below the free 10,000 Neurons. If counting fails, the message is refused.
- The models are two settings in `wrangler.toml`. If the first one is retired, unknown or out of capacity, the second one is
  asked once. An empty allowance is not a reason to ask again, because both models share it.

## Cost

- One object handles all messages one after the other. With 300 a day that doesn't matter.
- Visitors behind one address share a limit.
- The fallback hides that the main model is gone. So the answer names the model in a header, and the weekly live check opens an
  issue.
