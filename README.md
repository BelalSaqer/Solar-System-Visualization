# Solar System Visualization

An interactive solar system in Flutter. Turn and tilt it, zoom with a pinch, the wheel or the buttons, tap a planet to fly
to it, follow a timeline of astronomy, take a ten-question quiz, read NASA's picture of the day and ask an AI assistant.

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

The screenshots come from the final web build, taken during the browser check described below.

## What it does

- **The scene.** The Sun, eight planets, Pluto, the Moon, Saturn's rings, 240 asteroids and the paths of Voyager 1 and
  New Horizons, with textures, light from the Sun, axial tilt and spin. Drawn with Flutter's `Canvas`, no 3D engine.
  It fits the free part of the screen in portrait and landscape, and keeps the chosen planet in view while you turn.
- **Planet facts.** Every number and claim is listed with its source in [docs/FACTS.md](docs/FACTS.md).
- **Timeline** of 13 events, as a sidebar on wide screens. Choosing one flies the camera to its planet.
- **Quiz** of 10 questions with a review of the answers. The best score stays on the device.
- **Picture of the day**, fetched from NASA without an API key. When NASA can't be reached, a saved entry is shown with its
  own date, a note and a Retry button.
- **Ask AI:** a chat through a Cloudflare Worker that knows which planet is selected. A fallback model answers if the main
  one is retired or unavailable.
- **Accessibility:** names for screen readers, touch targets of at least 48 px, contrast of at least 4.5:1, text up to
  twice the size, and the planets stand still when the system asks for less motion.

## Architecture

```mermaid
flowchart LR
  ui["screens, widgets"] --> state["state: ChangeNotifier controllers"]
  ui --> render["render: painters, textures"]
  render --> scene["scene: camera, orbits, light (plain maths)"]
  state --> services["services: interfaces + HTTP"]
  services --> nasa(["science.nasa.gov"])
  services --> worker(["Cloudflare Worker"]) --> ai(["Workers AI"])
```

`tool/check_layers.dart` fails the build when an import crosses these lines. The reasons for this design are in
[docs/adr/](docs/adr/). Everything else, including what happens when an outside service changes or goes away, is in
[docs/TECHNICAL.md](docs/TECHNICAL.md).

## Numbers

Measured on 11 December 2026.

| | |
|---|---|
| Tests | 249 for the app, 8 golden pictures, 62 for the Worker, 9 for the weekly live check |
| Line coverage of `lib/` | 93.3 % of 1,735 lines |
| Analyzer | strict settings, 0 issues |
| Main-thread time per frame, web, 390 × 844 | 5.3 to 5.5 ms (version 1: 8.3 to 9.2 ms) |
| Main-thread time per frame, web, 1440 × 900 | 8.3 to 8.9 ms (version 1: 8.9 to 10.5 ms) |
| Textures | 1.3 MB (version 1: 10.2 MB) |

Frame times are from release builds in Chrome on an Intel Iris Xe laptop, three runs of 8 seconds each. Both versions
reach 60 frames per second there.

## Platforms

| Platform | State |
|---|---|
| Web | Built in CI. Checked in Chrome at 390 × 844, 844 × 390 and 1440 × 900 |
| Windows | Built in CI, started and looked at by hand |
| Android | Built in CI. **Not tried on a device** |
| iOS, macOS, Linux | **Not built and not checked.** The project files are there, nothing more |

### Checked like a person

A script used the final web build the way a person would. It tapped only buttons that were fully on the screen, dragged,
pinched, used the mouse wheel and took a screenshot after each step, at all three sizes. It turned and zoomed the system,
opened a planet, chose a timeline event, finished the quiz, opened the picture of the day and sent one chat message to the
live Worker. With NASA blocked it saw the saved picture, and after NASA was reachable again, Retry brought today's back.

## Run it

```bash
flutter pub get
flutter run -d chrome            # or -d windows, or an Android device
```

No keys are needed. The chat uses the Worker on `workers.dev`. To use your own, see [worker/README.md](worker/README.md)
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

CI runs all of this on every push, the golden pictures on Windows, and builds Android and Windows. Once a week
`.github/workflows/live-check.yml` checks the live site, NASA and the chat, and opens an issue if one of them fails.

## Built with

Flutter 3.50 and Dart 3.14 with `material_ui`, `http`, `shared_preferences` and `url_launcher`. The chat runs on a
Cloudflare Worker in TypeScript, with a Durable Object for the limits and Workers AI for the answers, on free plans. The
web app is hosted on Firebase Hosting.

## Credits

- **Textures:** [Solar System Scope](https://www.solarsystemscope.com/textures/), licensed
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), resized. The set has no Pluto and no asteroids, so the app
  uses four invented maps from the same set for them. Details: [assets/textures/README.md](assets/textures/README.md).
- **Picture of the day:** NASA's [Astronomy Picture of the Day](https://apod.nasa.gov/apod/).
  Each entry is shown with its credit. The saved entry is a NASA picture; see [assets/apod/README.md](assets/apod/README.md).
- The app shows the same credits under its ⓘ button.

## License

All rights reserved, except for the third-party material above, which keeps its own license. See [LICENSE](LICENSE).
