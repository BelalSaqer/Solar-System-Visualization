# 7. Translations made once per picture, kept in the Durable Object

## Context

NASA's picture of the day has an English text only. The Arabic app offers a machine translation of it, made by the model that
also answers the chat. The free allowance of Workers AI is shared with the chat, and anyone can call the Worker.

Alternatives: let the app send the text, translate for every visitor, or keep the translations in Workers KV.

## Decision

- The app sends only a date. The Worker reads the text from NASA itself and accepts only NASA's three newest entries. A Worker
  that translated whatever it is sent would be a free translation service for everyone.
- Each entry is translated once and stored in the Durable Object that already counts the requests. There is one copy for the
  whole world, it is up to date at once, and the object decides which of two simultaneous visitors starts the translation.
  KV can take a minute to show a new value elsewhere, so the same picture could be translated several times.
- The table is in the existing class `RateLimiter`. A class of its own would need a migration, and Cloudflare doesn't roll a
  Worker back to a version from before one.
- There is no fallback model. Without a translation the English text stays, which is better than a poor one kept for everyone.

## Cost

- The class now does more than its name says.
- A poor translation stays until its picture is gone. The note above the text says that a machine made it.
- Older pictures can't be translated.
