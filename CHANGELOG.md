# Changelog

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
- 249 tests with 93.3% line coverage, 8 pictures of the key panels, 62 tests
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
