# 3. Services behind interfaces

## Context

The panels of version 1 called static functions that did the network request, so their error states could not be tested.
Some were broken without anyone noticing.

## Decision

`ApodService`, `ChatService` and `PreferencesStore` are interfaces. `main.dart` is the only place that creates the real ones.
Every failure becomes a `ServiceException` whose message is written for the user, so a controller never has to
interpret an HTTP status.

The bundled picture of the day is simply a second `ApodService`.

## Cost

One more type per service. With a fake that is three lines long, the tests for offline, time-outs, 429, 5xx and broken answers
pay for it.
