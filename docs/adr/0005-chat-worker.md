# 5. Chat on Workers AI, counted by a Durable Object

## Context

The chat must cost nothing, also when someone abuses it. The free Workers AI allowance is shared by all visitors. Version 1
counted messages in Workers KV, which is only consistent after some time: parallel requests could pass the limit, and the free plan
allows 1,000 KV writes a day. Cloudflare also retires models with a few weeks of notice.

## Decision

- One Durable Object counts every message before the model is asked: 20 an hour for each visitor. If counting fails, the message is refused.
- Until 2.2.0 it also counted 300 messages a day. Since 2.2.1 it counts what a day costs, 5,500 of the free 10,000 Neurons, because
  one message can cost 200 times as much as another and the account is shared with a second project. Before each call it books the most the
  call can cost. [worker/README.md](../../worker/README.md) has the numbers.
- The models are two settings in `wrangler.toml`. If the first one is retired, unknown or out of capacity, the second one is
  asked once. Since 2.1.0 a third one takes that place for Arabic questions, because the second writes poor Arabic. An empty allowance is not a reason to ask again, because all models share it.

## Cost

- One object handles all messages one after the other. With a few hundred a day that doesn't matter.
- Visitors behind one address share a limit.
- Booked is about four times what is really used, so the chat closes earlier than it would have to.
- The fallback hides that the main model is gone. So the answer names the model in a header, and the weekly live check opens an
  issue.
