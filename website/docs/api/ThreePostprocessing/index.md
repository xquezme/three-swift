---
title: "ThreePostprocessing"
sidebar_label: "ThreePostprocessing"
description: "Public API reference for the ThreePostprocessing module."
---

Public API reference for `ThreePostprocessing`. Post-processing passes and the effect composer over Metal render targets.

## Types

- [`AfterimagePass`](AfterimagePass.md) — A post-processing pass that blends the previous frame into the current frame.
- [`AfterimageShader`](AfterimageShader.md) — The afterimage shader definition for ShaderPass.
- [`BloomPass`](BloomPass.md) — A post-processing pass that adds a Gaussian blur of the scene to itself.
- [`BokehPass`](BokehPass.md) — A post-processing pass that applies a depth-of-field bokeh effect.
- [`BokehShader`](BokehShader.md) — The depth-of-field bokeh shader definition for BokehPass.
- [`ClearPass`](ClearPass.md) — A post-processing pass that clears the current read buffer or the canvas.
- [`ColorCorrectionPass`](ColorCorrectionPass.md) — A post-processing pass that applies color correction.
- [`ColorCorrectionShader`](ColorCorrectionShader.md) — The color correction shader definition for ShaderPass.
- [`ConvolutionShader`](ConvolutionShader.md) — The convolution shader definition for BloomPass and ShaderPass.
- [`CopyShader`](CopyShader.md) — The full-screen copy shader definition for ShaderPass.
- [`DotScreenPass`](DotScreenPass.md) — A post-processing pass that applies a dot screen effect.
- [`DotScreenShader`](DotScreenShader.md) — The dot screen shader definition for ShaderPass.
- [`EffectComposer`](EffectComposer.md) — Manages a chain of post-processing passes that produce the final frame.
- [`FXAAPass`](FXAAPass.md) — A post-processing pass that applies FXAA antialiasing.
- [`FXAAShader`](FXAAShader.md) — The FXAA shader definition for ShaderPass.
- [`FilmPass`](FilmPass.md) — A post-processing pass that adds animated film grain.
- [`FilmShader`](FilmShader.md) — The film grain shader definition for ShaderPass.
- [`FullScreenQuad`](FullScreenQuad.md) — A reusable full-screen quad helper for passes that fill the viewport.
- [`GammaCorrectionPass`](GammaCorrectionPass.md) — A post-processing pass that applies gamma correction.
- [`GammaCorrectionShader`](GammaCorrectionShader.md) — The gamma correction shader definition for ShaderPass.
- [`HalftonePass`](HalftonePass.md) — A post-processing pass that applies an RGB halftone effect.
- [`HalftoneShader`](HalftoneShader.md) — The RGB halftone shader definition for HalftonePass.
- [`HorizontalTiltShiftShader`](HorizontalTiltShiftShader.md) — The horizontal tilt-shift blur shader definition for ShaderPass.
- [`LuminosityHighPassShader`](LuminosityHighPassShader.md) — The luminosity high pass shader definition for UnrealBloomPass.
- [`OutputPass`](OutputPass.md) — A post-processing pass that applies tone mapping and output color space transfer.
- [`OutputShader`](OutputShader.md) — The output shader definition for OutputPass.
- [`Pass`](Pass.md) — Base class for all post-processing passes.
- [`PixelationPass`](PixelationPass.md) — A post-processing pass that quantizes the image into uniform pixel blocks.
- [`RGBShiftPass`](RGBShiftPass.md) — A post-processing pass that shifts the red and blue channels.
- [`RGBShiftShader`](RGBShiftShader.md) — The RGB shift shader definition for ShaderPass.
- [`RenderPass`](RenderPass.md) — A post-processing pass that renders a scene with a camera.
- [`ShaderPass`](ShaderPass.md) — A post-processing pass that renders a full-screen quad with a custom GLSL shader.
- [`SobelOperatorShader`](SobelOperatorShader.md) — The Sobel edge detection shader definition for ShaderPass.
- [`SobelPass`](SobelPass.md) — A post-processing pass that applies Sobel edge detection.
- [`TechnicolorPass`](TechnicolorPass.md) — A post-processing pass that applies the two-strip technicolor look.
- [`TechnicolorShader`](TechnicolorShader.md) — The two-strip technicolor shader definition for ShaderPass.
- [`TexturePass`](TexturePass.md) — A post-processing pass that renders a texture over the full screen.
- [`TiltShiftPass`](TiltShiftPass.md) — A post-processing pass that fakes a tilt-shift depth of field with horizontal and vertical
- [`UnrealBloomPass`](UnrealBloomPass.md) — A post-processing pass that creates a mip-based bloom effect.
- [`VerticalTiltShiftShader`](VerticalTiltShiftShader.md) — The vertical tilt-shift blur shader definition for ShaderPass.
- [`VignettePass`](VignettePass.md) — A post-processing pass that applies the vignette shader.
- [`VignetteShader`](VignetteShader.md) — The Eskil vignette shader definition for ShaderPass.
