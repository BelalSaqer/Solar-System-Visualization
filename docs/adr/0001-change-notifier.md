# 1. ChangeNotifier controllers instead of a state package

## Context

Version 1 kept its state in the widgets, so closing a panel lost the quiz, and nothing could be tested without
pumping widgets. The app has one screen and four independent pieces of state: home, quiz, chat, picture of the day.
None of them needs data from another.

## Decision

One `ChangeNotifier` controller for each, created by `HomeScreen` and passed down through constructors. Panels listen
with `ListenableBuilder`. A small base class ignores results that arrive after `dispose`.

Since 2.1.0 there is a fifth, for the language. `main.dart` creates it, because it is needed before the first screen.

Riverpod, Bloc or Provider would add a dependency and a way of thinking for something a constructor argument does here.

## Cost

- Parameters are passed through the sheet to the panels, two levels deep.
- With several screens that share live data, a package would be worth it. FlowBoard, with that problem, uses Riverpod.
