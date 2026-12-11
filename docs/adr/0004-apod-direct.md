# 4. The picture of the day straight from NASA

## Context

Version 1 used `api.nasa.gov` with a personal key. A key in a web app can be read by anyone, and this one was. NASA then
moved the Astronomy Picture of the Day to science.nasa.gov and the old pages stopped working as a source. The new site has
an endpoint that needs no key and allows requests from any website.

Alternatives: keep the key on the server in our Worker, or use NASA's shared `DEMO_KEY`, which allows 30 requests an
hour.

## Decision

The app asks `science.nasa.gov` directly. There is no key anywhere, and the web build fails if one appears. When NASA can't be reached,
the app shows one entry it brings along, and says so.

## Cost

- NASA does not document the endpoint as a public API, so it can change. The answer is checked strictly, the weekly live check
  reports a change, and the bundled entry covers the time until it is fixed.
- The bundled picture is always the same one. It is a fallback, not an archive.
