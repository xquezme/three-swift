# ThreeSwift Showcase

A runnable macOS example built with ThreeSwift and Metal. The scene renders a
physically based sculpture scene with clearcoat and iridescence, colored lights,
PCF soft shadows, ACES Filmic tone mapping, and multisample antialiasing.

## Run interactively

```bash
swift run --package-path Examples/Showcase Showcase
```

The app opens a Metal-backed window with live frame pacing and subtle animation.

## Render the README hero image

```bash
swift run --package-path Examples/Showcase Showcase --render assets/hero.png
```

The output is a 1600×1000 PNG rendered offscreen through `MetalRenderer` with 4×
multisample antialiasing. Use any destination path to export a different render.
