# 6. material_ui instead of flutter/material.dart

## Context

Flutter is moving its Material widgets out of the SDK into the package `material_ui`. In Flutter 3.50 the old library is
still there, but deprecated parts of it will not be developed further.

## Decision

The app imports `package:material_ui/material_ui.dart` everywhere and never `package:flutter/material.dart`. Mixing the two gives two
different `Theme` classes that don't see each other. The version is pinned.

## Cost

- The package is young and can break between small versions, so updates are made by hand, with the golden images as a check.
- Examples on the web still use the old import.
