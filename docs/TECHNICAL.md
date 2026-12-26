# Technical documentation

How the app is built, why, and what it depends on. Decisions with alternatives are in [adr/](adr/README.md),
the sources of the astronomy facts in [FACTS.md](FACTS.md).

- [Architecture](#architecture)
- [The renderer](#the-renderer)
- [What happens when](#what-happens-when)
- [Two languages](#two-languages)
- [The chat Worker](#the-chat-worker)
- [Security and privacy](#security-and-privacy)
- [Platforms](#platforms)
- [Tests](#tests)
- [External dependencies](#external-dependencies)
- [Build and release](#build-and-release)
- [Third-party material](#third-party-material)

## Architecture

```mermaid
flowchart TD
  main["main.dart<br/>creates the services"] --> screens
  screens["screens<br/>HomeScreen"] --> widgets["widgets<br/>panels, gestures"]
  screens --> state
  widgets --> state["state<br/>controllers"]
  widgets --> render["render<br/>painters, textures"]
  render --> scene["scene<br/>camera, orbits, globes: plain maths"]
  state --> services["services<br/>interfaces and HTTP"]
  services --> nasa(["science.nasa.gov"])
  services --> worker(["Worker on Cloudflare"])
  services --> device(["storage on the device"])
  worker --> ai(["Workers AI model"])
  worker --> nasa
```

| Folder in `lib/` | Contains | Must not know |
|---|---|---|
| `models` | Plain data classes | Anything else |
| `l10n` | Interface texts (`app_en.arb`, `app_ar.arb`) and the code generated from them, loading a language | Widgets, state |
| `platform` | What differs between the web and the rest: the language of a visit | Widgets, state |
| `data` | Planets, quiz, timeline: numbers once, texts in `content_en.dart` and `content_ar.dart` | Anything but the models |
| `scene` | Where things are: camera, orbits, lighting, globes, hit testing | Canvas, widgets |
| `render` | Painters and texture loading. Takes the Sun and asteroid texture names from `data` | State, services |
| `services` | `ApodService`, `ChatService`, `TranslationService`, `PreferencesStore`: an interface and its implementation | Widgets, state |
| `state` | One controller each for the home screen, quiz, chat, picture of the day and language | Widgets |
| `widgets`, `screens` | What the user sees. The timeline panel reads its events from `data` | Widgets don't use services |
| `theme`, `utils` | Colors, layout limits, small helpers | |

`tool/check_layers.dart` fails CI when an import breaks these rules.

Controllers are `ChangeNotifier`s that live as long as the app, so closing a panel keeps the quiz and the
conversation. Services are passed in through constructors. Tests pass in fakes the same way.

## The renderer

The solar system is drawn with a `CustomPainter`; there is no 3D engine ([why](adr/0002-custom-painter.md)).

- **Projection.** Orbits lie in one plane. It is turned, then squashed by the sine of the camera's height. There is no
  perspective. Depth is calculated separately, and bodies are drawn from far to near.
- **Globes.** Each planet is a mesh of triangles with a world map on it (`Canvas.drawVertices`). It leans and turns
  around its own axis, and each corner is as bright as its angle to the Sun says. Small planets use 400 triangles
  instead of about 3,100, before the far side is left out.
- **Rings.** Saturn's back half is drawn before the planet and the front half after it.
- **Belt.** 240 asteroids in one `drawRawAtlas` call, cut out once from four maps.
- **Camera.** It eases exponentially, so a flight takes the same time at every frame rate. It follows its planet along
  the orbit, also while the user turns the view.
- **Fit.** `SceneFit` chooses the scale and the angle so that all orbits fill the part of the screen that no button covers.
- **Textures** arrive one by one. Until a picture is there, its planet is drawn in a plain color. A failed picture is
  tried again after 2, 6 and 18 seconds.
- **Frames** are only drawn while something moves. A new frame repaints the canvas and rebuilds no widget.

Not to scale, on purpose: sizes follow a square root, all orbits are moved outwards by the same step, and the gap before
Pluto is shortened. Speeds and starting positions are chosen for looks.

### Measured

Release web builds on the same laptop (Intel Iris Xe) in Chrome 159 on 19 December 2026, whole system in view, all four in
one session. All reach 60 frames per second there. The difference is the time the browser's main thread needs per frame,
which decides about slower devices. Median of three runs of 8 seconds, and the lowest and highest run:

| Window | Version 1 | 2.0.0 | 2.1.0 in English | 2.1.0 in Arabic |
|---|---|---|---|---|
| 390 × 844 | 7.5 ms (7.4 to 7.6) | 4.5 ms (4.2 to 4.5) | 4.7 ms (4.4 to 4.8) | 4.8 ms (4.6 to 4.8) |
| 1440 × 900 | 8.3 ms (8.2 to 8.4) | 5.3 ms (5.1 to 5.4) | 5.4 ms (5.3 to 5.4) | 5.5 ms (5.5 to 5.5) |

`tool/measure_frames.js` measures this; how is written at its top. Only numbers from the same session can be compared. The
documents of 2.0.0 gave other numbers (8.3 to 10.5 ms for version 1, 5.3 to 8.9 ms for version 2). The script behind them
was not kept, so they can't be repeated. Version 1 here is commit `f012802`, built with Flutter 3.50.

The textures shrank from 10.2 MB to 1.3 MB.

## What happens when

**The picture of the day** is fetched when its tab is opened, not before. `ApodController` keeps it and asks again after an
hour if it isn't today's. When NASA can't be reached, takes longer than the time limit or sends something unreadable, the
panel shows an entry that comes with the app, with its own date, a note and a Retry button.

**Its Arabic translation** is asked for when someone presses the button above the text, in the Arabic app only. The app sends
the date; the Worker reads the text from NASA, translates it once and keeps it for everyone. `ApodController` keeps it too,
so switching back and forth asks nobody. A new picture starts in English again. If anything fails, the English text and the
button stay. The saved entry already has an Arabic text and gets no button.

**A chat message** goes to the Worker with the last turns and the selected planet. The Worker checks it, counts it, asks the
model and returns the answer. If that fails, the reason stays under the message with a Retry button. The text of the reason
is the app's own, chosen by the code that the Worker sends.

**Between visits** the device remembers the best quiz score, the last planet and a chosen language. If storage is blocked, the app works without it.

## Two languages

- **Which one.** `?lang=` in the address, then the language of this visit, then the saved choice, then the device's:
  Arabic if its first language is Arabic, English otherwise (`lib/models/app_language.dart`). `web/index.html` follows the
  same rule for the loading page. Choosing with the button saves the choice and ends the visit's language.
- **Loading.** The Arabic texts are a deferred part of the web app (443 KB, 89 KB compressed), and IBM Plex Sans Arabic (487
  KB, about 220 KB compressed) is loaded with them. English visitors download neither. If the download fails, the app stays
  in or opens in English.
- **Facts.** Numbers exist once, in `lib/data/planets_data.dart`. A test compares the numbers inside every Arabic sentence
  with the English one. English names of planets are ids: they are what is stored and what the Worker gets.
- **Right to left.** Layouts use start and end instead of left and right. The scene, dragging and the arrow keys are not
  mirrored. Chat messages and the input field take their direction from their first letter. NASA's texts are in English,
  from left to right, and are marked as English for screen readers. In their translations, Latin names and units such as
  "NGC 1316" and "40 km/s" are isolated (`isolateLatin`), or their parts would change places.
- **Changing a text.** Edit both `.arb` files and run `flutter gen-l10n`. CI fails if the generated code is not current.

## The chat Worker

Described in [worker/README.md](../worker/README.md): request format, limits, models, deployment. In short: no API key, a
Durable Object allows 20 messages an hour per visitor, and 1,500 Neurons a day per visitor and 5,500 in total: what each call of
a model can cost at most is booked before it is made. A fallback model answers if the main one is
retired or unavailable. Arabic questions have their own fallback. The app sends its language; every error has a `code`, so that
the app can show it in its own words. Its second address, `/translate`, translates NASA's newest pictures of the day.

## Security and privacy

- **No secrets.** NASA's endpoint needs no key and the Worker uses a binding. `tool/build_web.dart` fails if a JavaScript,
  JSON or HTML file of the build contains anything that looks like a NASA or Google key.
- **The Worker is public.** It only answers browsers on the app's own site, but other programs can call it too. The limits are
  what protects the free allowance. If counting fails, messages are refused.
- **Costs.** Firebase Spark and Workers Free have no payment method. When a free limit is reached, a service stops; nobody is billed.
- **What leaves the device:**

| To | What | Kept |
|---|---|---|
| The chat Worker and Workers AI | Messages, up to 10 earlier turns, the selected planet's name, the app's language | Not stored by this project |
| The chat Worker | IP address (IPv6: the first half), to count messages and translations for an hour | Deleted when its hour is over |
| The chat Worker | IP address (IPv6: the first 48 bits), to count the Neurons of a day | Deleted at 00:00 UTC |
| The chat Worker | The date of the picture, when someone asks for its translation | NASA's text and its translation, for 14 days or until the next one after that. Nothing about the person |
| NASA | A normal web request when the tab is opened | Decided by NASA |
| Google (Firebase Hosting, fonts, Flutter's engine) | Normal web requests | Decided by Google |

There are no accounts, cookies or analytics. The best score, the last planet and the chosen language stay on the device.

## Platforms

| Platform | State |
|---|---|
| Web | Release build made in CI and locally; `tool/release.ps1` puts it on Firebase Hosting. Checked by hand in Chrome at three sizes |
| Windows | Release build made in CI and locally, started by hand |
| Android | Debug build made in CI, debug and release builds locally. Not tried on a device |
| iOS, macOS, Linux | The project files are there, but **nothing has been built or checked** |

There is no store release. The Android release build is signed with the debug key.

## Tests

| Where | What |
|---|---|
| `test/scene`, `test/render` | Projection, camera, lighting, globes, rings, belt, depth order, texture retries |
| `test/state`, `test/services` | Controllers and services with a fake network and fake storage |
| `test/widgets`, `test/screens` | Every panel and the home screen at 390 × 844, 844 × 390 and 1440 × 900, with normal and double text size |
| `test/theme`, `test/data` | Contrast of at least 4.5, the facts, and the same numbers in both languages |
| `test/l10n` | Arabic at all three sizes, with normal and double text size; switching the language |
| `test/golden` | Pictures of the key panels in both languages, made and compared on Windows only |
| `worker/test`, `tool/*.test.mjs` | The Worker with its real Durable Object and a fake model; the live check |

```bash
flutter test --exclude-tags golden
flutter test --tags golden                     # on Windows
flutter test --coverage; dart run tool/coverage.dart
cd worker; npm ci; npm test
```

On 26 December 2026: 384 tests for the app, 17 of them golden pictures, 127 for the Worker and 10 for the live check, all passing.
Line coverage of `lib/` is 93.2 % of 2,099 lines, without the generated texts; the data files hold no code to run and are checked by `test/data`.

The web build of 2.0.0 was also used by a script that acts like a person (`tap` only on buttons fully on screen, real drags,
pinches and the mouse wheel, a screenshot after each step) at 390 × 844, 844 × 390 and 1440 × 900: turning and zooming,
a planet, the timeline, the whole quiz, the picture of the day, one chat message to the live Worker, and the picture of
the day with NASA blocked, then reachable again. The build of 2.1.0 was used the same way in both languages at the three sizes:
every panel, the whole quiz, a question to a local copy of the Worker, switching the language and a new visit. With 2.2.0: the
translation at the three sizes, back to English and again, and a failure of the model followed by a second try. With 2.2.1:
the loading page with the engine held back and with 0.8 Mbit/s, the credits with 200 % text on small screens, and the order of the Tab key.

The Android build and the Worker's model calls are not covered by automated tests on real hardware or a real account.

## External dependencies

What can change without anything changing here.

| Service | Used for | Licence and terms | If it goes away | How to replace it |
|---|---|---|---|---|
| [NASA APOD](https://apod.nasa.gov/apod/astropix.html), `science.nasa.gov/wp-json/wp/v2/apod-basic` | Picture of the day | No key. Not documented as a public API. NASA's own pictures are generally free to use with credit; others belong to the people named in the entry, whom the app shows | The app shows its bundled picture with a note. Pictures not translated yet can't be | Another class that implements `ApodService` (`lib/services/apod_service.dart`). The bundled entry: [assets/apod/README.md](../assets/apod/README.md) |
| [Cloudflare Workers AI](https://developers.cloudflare.com/workers-ai/) | Chat answers, translations | Workers Free: 10,000 Neurons a day. Each model's licence is on its [Cloudflare page](https://developers.cloudflare.com/workers-ai/models/) | If the main model goes, the fallback model answers. If both go, the panel says so and offers Retry. Translations have no fallback | `CHAT_MODEL`, `CHAT_FALLBACK_MODEL` and `CHAT_FALLBACK_MODEL_AR` in `worker/wrangler.toml`, then `npx wrangler deploy` |
| [Cloudflare Workers and Durable Objects](https://developers.cloudflare.com/workers/platform/pricing/) | Runs the chat and the translation, counts requests | Workers Free: 100,000 requests a day | Only these two stop | Any server with the same request format. Its address: build with `--dart-define=CHAT_ENDPOINT=...` |
| [Firebase Hosting](https://firebase.google.com/docs/hosting) | Serves the web app | Spark plan: 360 MB of traffic a day | The site is offline | `build/web` is static and runs on any web host. Adjust the headers (`firebase.json`) and the allowed origins (`worker/src/cors.ts`) |
| Google's servers for fonts and CanvasKit (`fonts.gstatic.com`, `www.gstatic.com`) | Flutter's web engine loads its drawing code and Roboto there | Roboto: SIL Open Font License or Apache 2.0, by version; CanvasKit: BSD | The web app doesn't start without CanvasKit | Add `--no-web-resources-cdn` to the build, which then serves its own copy, and bundle Roboto as an asset. Not done now, because it would use much of the free traffic |
| [Solar System Scope](https://www.solarsystemscope.com/textures/) | Textures | CC BY 4.0 | Nothing: the files are in the repository | Other equirectangular maps in `assets/textures/` |
| Wikipedia | "Learn more" links | Links only | A link is dead | `lib/data/` |

Every Monday `.github/workflows/live-check.yml` asks the site, NASA's endpoint, the chat and the translation whether they still work. It
sends one chat message and asks for one translation. If something fails, or the fallback model had to answer, it opens an issue or adds to the open one.
**GitHub switches schedules off after 60 days without activity in a public repository.** To turn it on again:
Actions → Live check → Enable workflow. It can also be started there at any time.

## Build and release

Flutter 3.50.3 or newer 3.x, and Node 22 or newer for the Worker.

```bash
flutter pub get
flutter run -d chrome
dart run tool/build_web.dart     # release build, refuses API keys
```

`tool/release.ps1` builds, pushes `main` and the tag, deploys the web app and checks the cache headers of the live site. The
Worker is deployed on its own, with `npx wrangler deploy` in `worker/`.

The site answers with `Cache-Control: no-cache` for the page and its scripts, so a new version shows up at the next visit.

## Third-party material

| Material | Made by | Licence | Where it is used |
|---|---|---|---|
| All 15 images in `assets/textures/` | [Solar System Scope](https://www.solarsystemscope.com/textures/) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), 14 of them made smaller | Sun, planets, Moon, Saturn's rings, asteroid belt |
| `assets/apod/saved.jpg` | NASA, "Chasing the Moon's Shadow" | [NASA's media guidelines](https://www.nasa.gov/nasa-brand-center/images-and-media/), not subject to copyright in the United States | Picture of the day while NASA is unavailable |
| IBM Plex Sans Arabic in `assets/fonts/`, and `LanguageNames.ttf`, cut from it | IBM | [SIL Open Font License 1.1](../assets/fonts/OFL.txt) | Arabic texts |

The repository's `LICENSE` does not cover these files. [assets/textures/README.md](../assets/textures/README.md) lists the
original file names, and [assets/apod/README.md](../assets/apod/README.md) the source of NASA's picture.
