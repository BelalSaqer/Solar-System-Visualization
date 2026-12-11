# 2. A CustomPainter instead of a 3D engine

## Context

The project began as a web app with React Three Fiber. Flutter has no 3D scene graph that is stable on web, Windows
and Android alike. A WebGL bridge would not work outside of the browser.

## Decision

Draw the scene on Flutter's canvas. The maths is in `lib/scene`, which imports nothing from Flutter's widgets and is
tested with plain numbers. The painters in `lib/render` only turn the results into draw calls. Globes are triangle meshes
with a texture, so they really turn and lean.

## Cost

- No perspective, no shadows of one body on another, and no depth buffer: the order of drawing has to be right.
- The processor prepares the meshes, not the graphics card. That is fine for ten bodies, not for a hundred. The belt uses flat
  sprites for that reason.
