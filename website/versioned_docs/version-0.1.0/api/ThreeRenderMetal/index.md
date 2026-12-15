---
title: "ThreeRenderMetal"
sidebar_label: "ThreeRenderMetal"
description: "Public API reference for the ThreeRenderMetal module."
---

Public API reference for `ThreeRenderMetal`. Metal renderer, shadow maps, render targets, shaders, and readback.

## Types

- [`CAMetalLayerCanvas`](CAMetalLayerCanvas.md) — A Metal canvas that acquires drawables and presents frames through a CAMetalLayer.
- [`MetalCanvas`](MetalCanvas.md) — A render destination that MetalRenderer draws into.
- [`MetalCubeRenderTarget`](MetalCubeRenderTarget.md) — A cube texture target produced by PMREMGenerator.
- [`MetalReadback`](MetalReadback.md) — A CPU copy of an offscreen render target in tightly packed RGBA8 pixel order.
- [`MetalRenderError`](MetalRenderError.md) — Errors raised while creating Metal resources or executing renderer work.
- [`MetalRenderTarget`](MetalRenderTarget.md) — An offscreen color and optional depth texture pair that MetalRenderer can draw into.
- [`MetalRenderer`](MetalRenderer.md) — A Metal-backed renderer exposing the three.js WebGLRenderer options and frame entry points.
- [`OffscreenMetalCanvas`](OffscreenMetalCanvas.md) — A headless render canvas backed by a 2D Metal texture.
- [`PMREMGenerator`](PMREMGenerator.md) — Generates prefiltered mipmapped radiance environment maps for image-based lighting.
- [`ShadowMapConfig`](ShadowMapConfig.md) — Shadow map configuration mirroring the three.js renderer.shadowMap object.
- [`ShadowMapType`](ShadowMapType.md) — The filtering algorithm used when sampling shadow maps.
- [`ToneMapping`](ToneMapping.md) — The tone mapping operator applied to rendered output.

## Top-level Declarations

- `ACESFilmicToneMapping` (let) — Applies the ACES Filmic tone mapping operator.
- `AgXToneMapping` (let) — Applies the AgX tone mapping operator.
- `CineonToneMapping` (let) — Applies the Cineon filmic tone mapping operator.
- `CustomToneMapping` (let) — Applies the custom identity tone mapping operator.
- `LinearToneMapping` (let) — Applies exposure-only linear tone mapping.
- `NeutralToneMapping` (let) — Applies the Khronos PBR Neutral tone mapping operator.
- `NoToneMapping` (let) — Disables tone mapping.
- `ReinhardToneMapping` (let) — Applies the Reinhard tone mapping operator.
