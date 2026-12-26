# Changelog

## 2.2.1 (December 2026)

### For visitors
- The selected planet shows its name, like the spacecraft do. It is below the
  planet, or above it while another planet or the Sun is there, and never on
  one of them. It is only there while a part of the planet is.
- In Arabic, the button that translates NASA's text is above it, next to the
  note that it is in English.
- On a slow connection the loading picture stays until the app is there, and
  says after 15 seconds that it is still loading. Before, the page turned white.
- The credits, the choice of language and the buttons at the top can be used
  with large text on small and narrow screens.
- On wide screens the Tab key goes through all buttons of the scene first, then
  through the timeline.

- A usable translation of NASA's text is no longer lost when the second try for
  a better one fails.

### Security and privacy
- The Worker's daily limits count what a message can cost, not messages: 5,500
  of the free 10,000 Neurons for everyone, 1,500 for one visitor. A script with
  very long messages can no longer use up the account's allowance.
- The privacy table in the documentation was wrong: it now says that the daily
  counter keeps an address until 00:00 UTC.

### Under the hood
- Minor and patch updates of the Flutter packages, with `material_ui` 1.14.0,
  and Flutter 3.50.3 in CI.
- 387 tests with 93.2% line coverage, 17 of them pictures, and 128 tests for
  the Worker.

## 2.2.0 (December 2026)

### New
- In Arabic, a button under NASA's picture of the day translates its title and
  explanation, with a note that a machine did it, and switches back to English.
  Credit and copyright stay as NASA has them.

### Under the hood
- The Worker has a second address, `/translate`. It takes a date and nothing
  else, reads the text from NASA itself, and translates each picture once for
  everyone. It has its own limit and doesn't use up the chat's.
- Latin names and units inside Arabic translations keep their order.
- The weekly live check also asks for a translation.
- 356 tests with 93.5% line coverage, 17 of them pictures, and 117 tests for
  the Worker.

## 2.1.0 (December 2026)

### New
- Arabic, beside English: every text, right-to-left layouts, its own font and
  Arabic names for the planets and spacecraft. The solar system itself is not
  mirrored. NASA's texts stay in English.
- A language button. The app opens in the chosen language, or else in the
  device's. `?lang=ar` or `?lang=en` in the address decides for one visit.
- The assistant answers in the language of the question, and is told not to
  state dates and numbers it isn't sure of. If the main model is unavailable,
  Arabic questions have a fallback model of their own.
- The Android app's name is in Arabic on Arabic devices.

### Under the hood
- Texts are in ARB files and `lib/data/content_*.dart`; numbers exist once, and
  a test compares the ones inside sentences. Arabic is loaded only when needed,
  about 0.3 MB compressed.
- The Worker sends a code with every error, so the app can show it in its own
  words. Version 2.0.0 of the app still works with it.
- 325 tests with 93.2% line coverage, 16 of them pictures of the key panels in
  both languages, and 74 tests for the chat Worker.
- `tool/measure_frames.js` measures the time per frame, which is at most 0.3 ms
  above 2.0.0. The numbers in the README are new and replace those of 2.0.0.

## 2.0.0 (December 2026)

A rebuild of what is underneath, and fixes for what visitors saw. Stored best
scores and last planets are read as before.

### Fixed
- The chat moved off a model that Cloudflare has retired. If the next one is
  retired too, a second model answers.
- The picture of the day comes from NASA's new site. The old address had
  stopped working, and the web build no longer contains an API key.
- The mouse wheel zooms, and there are buttons for zooming and for the whole
  system.
- Planets are lit from the Sun, not from the side facing away from it.
- The asteroid belt lies between Mars and Jupiter, and moves.
- On phones the system fills the screen, and Mercury no longer orbits inside
  the Sun.
- Turning the view keeps the selected planet in the middle.
- One slow or missing texture no longer holds up all the others.
- The timeline's layout error and its missing line are gone.
- The note about a timeline event closes by itself and leaves the buttons free.
- Opening a panel no longer loads the picture of the day.
- The panel sheet can be dragged larger, and the keyboard no longer hides the
  chat box.
- Moon counts, the age of the Great Red Spot, Neptune's dark spot, the date of
  the first black hole image and a quiz question with two right answers.
  Every fact now has a source: docs/FACTS.md.
- The Android app builds again with current Flutter, and may use the network.
- Planets start at the same places on the web and on other platforms.
- A new version of the site shows up at the next visit.

### New
- When NASA can't be reached, a saved picture is shown, with a note and Retry.
- Planets turn the right way around tilted axes. Saturn's rings pass behind
  and in front of it.
- Labelled flight paths for Voyager 1 and New Horizons.
- Keyboard control, and a button for each planet for screen readers.
- The chat says that answers can be wrong, keeps long messages whole and
  offers Retry.
- The quiz says in words, not only in color, whether an answer is right.

### Accessibility
- Text contrast of at least 4.5:1, touch targets of at least 48 pixels,
  visible focus, and layouts that hold at twice the text size.
- The browser may zoom the page.
- When the system asks for less motion, the planets start standing still and
  the camera jumps instead of flying.

### Under the hood
- Flutter 3.50 with `material_ui`, strict analysis, formatted at 120 columns.
- The 667-line renderer is now plain, tested maths in `lib/scene` and painters
  in `lib/render`. State is in controllers, services are behind interfaces.
- 249 tests with 93.3% line coverage, 8 of them pictures of the key panels, 62 tests
  for the chat Worker and 9 for the weekly check.
- The Worker counts messages in a Durable Object: 20 an hour and 40 a day per
  visitor, and 300 a day in total, so the free allowance can't run out. It
  keeps no request logs.
- Textures shrank from 10.2 MB to 1.3 MB.
- CI checks formatting, analysis, layers, tests and coverage, and builds web,
  Android and Windows. A weekly check reports when NASA, the chat or the site
  stop working.
- docs/TECHNICAL.md and six decision records replace the PDF.

## 1.0.0

The first Flutter version.
