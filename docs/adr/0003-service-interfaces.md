# 3. Services behind interfaces

## Context

The panels of version 1 called static functions that did the network request, so their error states could not be tested.
Some were broken without anyone noticing.

## Decision

`ApodService`, `ChatService`, `PreferencesStore` and, since 2.2.0, `TranslationService` are interfaces. `main.dart` is the only
place that creates the real ones. Every failure becomes a `ServiceException` with a code that the app turns into a sentence in the
user's language, so a controller never has to interpret an HTTP status.

The bundled picture of the day is simply a second `ApodService`.

## Cost

One more type per service. With a fake that is three lines long, the tests for offline, time-outs, 429, 5xx and broken answers
pay for it.
