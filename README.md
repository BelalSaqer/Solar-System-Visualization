# Solar System Visualization

An interactive solar system in Flutter. Turn and tilt it, zoom with a pinch, the wheel or the buttons, tap a planet to fly
to it, follow a timeline of astronomy, take a ten-question quiz, read NASA's picture of the day and ask an AI assistant.
In English and Arabic.

[![Live app](https://img.shields.io/badge/live%20app-solar--system--3d--viz.web.app-111111?style=flat-square)](https://solar-system-3d-viz.web.app)
![Flutter](https://img.shields.io/badge/Flutter-Web%20%C2%B7%20Windows%20%C2%B7%20Android-02569B?style=flat-square&logo=flutter&logoColor=white)
![Cloudflare Workers](https://img.shields.io/badge/Cloudflare-Workers-F38020?style=flat-square&logo=cloudflare&logoColor=white)
[![CI](https://github.com/BelalSaqer/Solar-System-Visualization/actions/workflows/ci.yml/badge.svg)](https://github.com/BelalSaqer/Solar-System-Visualization/actions/workflows/ci.yml)

**Live:** https://solar-system-3d-viz.web.app · **Technical documentation:** [docs/TECHNICAL.md](docs/TECHNICAL.md) ·
**Decisions:** [docs/adr/](docs/adr/) · **Changes:** [CHANGELOG.md](CHANGELOG.md)

| Desktop | Timeline flies to Uranus |
|---|---|
| ![The whole system on a desktop](screenshots/desktop-overview.png) | ![Uranus after choosing its discovery in the timeline](screenshots/desktop-timeline-focus.png) |

| Phone | Planet | Quiz | Picture of the day | NASA unreachable | Ask AI |
|---|---|---|---|---|---|
| ![The system on a phone](screenshots/mobile-overview.png) | ![Saturn's facts](screenshots/planet-info.png) | ![Quiz result with review](screenshots/quiz.png) | ![Today's picture](screenshots/apod.png) | ![The saved picture with a Retry button](screenshots/apod-saved.png) | ![An answer from the assistant](screenshots/chat.png) |

![A phone held sideways, close to Saturn](screenshots/mobile-sideways.png)

| In Arabic | Planet | Timeline | Quiz | Translated picture of the day | Saved picture | Ask AI |
|---|---|---|---|---|---|---|
| ![The system on a phone, in Arabic](screenshots/ar-mobile-overview.png) | ![Saturn's facts in Arabic](screenshots/ar-planet-info.png) | ![The timeline in Arabic, its line on the right](screenshots/ar-timeline.png) | ![Quiz result in Arabic](screenshots/ar-quiz.png) | ![NASA's text translated into Arabic, with a note and a button back to English](screenshots/ar-apod-translated.png) | ![The saved picture with its text in Arabic](screenshots/ar-apod-saved.png) | ![An Arabic answer from the assistant](screenshots/ar-chat.png) |

![The whole system on a desktop in Arabic: the timeline is on the left, the planets are where they were](screenshots/ar-desktop-overview.png)

The screenshots of the solar system and of the translated picture come from the release build of 2.2.1, today's picture from 2.2.0 and the others from 2.1.0.

## What it does

- **The scene.** The Sun, eight planets, Pluto, the Moon, Saturn's rings, 240 asteroids and the paths of Voyager 1 and
  New Horizons, with textures, light from the Sun, axial tilt and spin. Drawn with Flutter's `Canvas`, no 3D engine.
  It fits the free part of the screen in portrait and landscape, and keeps the chosen planet in view while you turn.
- **English and Arabic.** The "ع / EN" button switches the language at once and keeps the quiz, the chat and the camera.
  In Arabic the whole interface runs from right to left; the solar system itself is not mirrored. The app opens in Arabic
  on an Arabic device, and `?lang=ar` or `?lang=en` in the address chooses for one visit.
- **Planet facts.** Every number and claim is listed with its source in [docs/FACTS.md](docs/FACTS.md).
- **Timeline** of 13 events, as a sidebar on wide screens. Choosing one flies the camera to its planet.
- **Quiz** of 10 questions with a review of the answers. The best score stays on the device.
- **Picture of the day**, fetched from NASA without an API key. When NASA can't be reached, a saved entry is shown with its
  own date, a note and a Retry button. NASA's texts are in English; in Arabic a button shows a machine translation.
- **Ask AI:** a chat through a Cloudflare Worker that knows which planet is selected. A fallback model answers if the main
  one is retired or unavailable, with a model of its own for Arabic.
- **Accessibility:** names for screen readers, touch targets of at least 48 px, contrast of at least 4.5:1, text up to
  twice the size, and the planets stand still when the system asks for less motion.

## What's where

| Folder | Contains |
|---|---|
| [`lib/`](lib/) | The Flutter app, in layers: see below |
| [`worker/`](worker/) | The backend in TypeScript, a Cloudflare Worker: AI chat and translation, with their limits |
| [`test/`](test/) | The app's tests, with golden pictures of the key panels. The Worker's are in `worker/test/` |
| [`docs/`](docs/) | Technical documentation, decision records, the source of every fact |
| [`tool/`](tool/) | Scripts: layer check, web build, coverage, release, weekly live check, frame times |
| [`assets/`](assets/) | Textures, the Arabic font and the saved picture, each with its source |
| `web/`, `windows/`, `android/`, `ios/`, `macos/`, `linux/` | What Flutter needs for each platform |

## Architecture

```mermaid
flowchart LR
  ui["screens, widgets"] --> state["state: ChangeNotifier controllers"]
  ui --> render["render: painters, textures"]
  render --> scene["scene: camera, orbits, light (plain maths)"]
  state --> services["services: interfaces + HTTP"]
  services --> nasa(["science.nasa.gov"])
  services --> worker(["Cloudflare Worker"]) --> ai(["Workers AI"])
  worker --> nasa
```

`tool/check_layers.dart` fails the build when an import crosses these lines. The reasons for this design are in
[docs/adr/](docs/adr/). Everything else, including what happens when an outside service changes or goes away, is in
[docs/TECHNICAL.md](docs/TECHNICAL.md).

## Numbers

Tests and coverage measured on 26 December 2026, the rest on 19 December.

| | |
|---|---|
| Tests | 384 for the app, 17 of them golden pictures, 127 for the Worker, 10 for the weekly live check |
| Line coverage of `lib/` | 93.2 % of 2,099 lines |
| Analyzer | strict settings, 0 issues |
| Main-thread time per frame, web, 390 × 844 | 4.7 ms (version 1: 7.5 ms) |
| Main-thread time per frame, web, 1440 × 900 | 5.4 ms (version 1: 8.3 ms) |
| Textures | 1.3 MB (version 1: 10.2 MB) |
| Extra download for Arabic | 0.3 MB compressed, only in Arabic |

Frame times are from `tool/measure_frames.js`: release builds in Chrome 159 on an Intel Iris Xe laptop, all measured in
one session, the median of three runs of 8 seconds, with version 2.1.0. Since then only the name of the selected planet was added to the scene. Both versions reach 60 frames per second there.

## Platforms

| Platform | State |
|---|---|
| Web | Built in CI. Checked in Chrome at 390 × 844, 844 × 390 and 1440 × 900, in both languages |
| Windows | Built in CI, started and looked at by hand |
| Android | Built in CI. **Not tried on a device** |
| iOS, macOS, Linux | **Not built and not checked.** The project files are there, nothing more |

### Checked like a person

A script used the final web build the way a person would. It tapped only buttons that were fully on the screen, dragged,
pinched, used the mouse wheel and took a screenshot after each step, at all three sizes. It turned and zoomed the system,
opened a planet, chose a timeline event, finished the quiz, opened the picture of the day and sent one chat message to the
live Worker. With NASA blocked it saw the saved picture, and after NASA was reachable again, Retry brought today's back.
That was 2.0.0. For 2.1.0 a shorter one went through every panel in both languages at the same sizes, finished the quiz,
asked the chat a question (through a local copy of the Worker), switched the language and opened the app again.
For 2.2.0 it translated the picture of the day, went back to English and again to Arabic at the same sizes, also after a
failure of the model. For 2.2.1 it held back Flutter's engine, slowed the connection down, opened the credits with 200 % text from
280 × 653 to 667 × 375, went through the buttons with the Tab key and translated the picture of the day once more.

## Run it

```bash
flutter pub get
flutter run -d chrome            # or -d windows, or an Android device
```

No keys are needed. The chat and the translation use the Worker on `workers.dev`. To use your own, see [worker/README.md](worker/README.md)
and pass `--dart-define=CHAT_ENDPOINT=https://…`.

```bash
dart format --set-exit-if-changed lib test tool
flutter analyze
dart run tool/check_layers.dart
flutter test --exclude-tags golden
flutter test --tags golden           # on Windows, where the pictures were made
dart run tool/build_web.dart         # release web build; fails if it finds a key in it
cd worker; npm ci; npm test
```

CI runs all of this on every pull request and on `main`, the golden pictures on Windows, and builds Android and Windows. Once
a week `.github/workflows/live-check.yml` checks the live site, NASA, the chat and the translation, and opens an issue if one of them fails.

## Built with

Flutter 3.50 and Dart 3.14 with `material_ui`, `http`, `shared_preferences` and `url_launcher`. The chat runs on a
Cloudflare Worker in TypeScript, with a Durable Object for the limits and translations, and Workers AI for the answers, on free plans. The
web app is hosted on Firebase Hosting.

## Credits

- **Textures:** [Solar System Scope](https://www.solarsystemscope.com/textures/), licensed
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), resized. The set has no Pluto and no asteroids, so the app
  uses four invented maps from the same set for them. Details: [assets/textures/README.md](assets/textures/README.md).
- **Picture of the day:** NASA's [Astronomy Picture of the Day](https://apod.nasa.gov/apod/).
  Each entry is shown with its credit. The saved entry is a NASA picture; see [assets/apod/README.md](assets/apod/README.md).
- **Arabic font:** [IBM Plex Sans Arabic](https://fonts.google.com/specimen/IBM+Plex+Sans+Arabic), SIL Open Font License.
- The app shows the same credits under its ⓘ button.

## License

All rights reserved, except for the third-party material above, which keeps its own license. See [LICENSE](LICENSE).
