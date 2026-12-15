# Compatibility and limitations

ThreeSwift keeps the Three.js scene API and uses Metal as the only renderer. Browser-only features do not map to a native app, so ThreeSwift provides a native equivalent where one exists.

| Three.js surface | ThreeSwift status | Native equivalent |
| --- | --- | --- |
| WebGL and WebGPU renderers | Replaced | `MetalRenderer` with Metal command encoding and compute pipelines |
| Renderer canvas | Replaced | `MetalCanvas`, `MTKViewCanvas`, `OffscreenMetalCanvas`, `CAMetalLayerCanvas` |
| Browser CSS, SVG, and 2D renderers | Removed | Use SwiftUI views and Core Animation |
| TSL node graph | Partial | `ThreeNodes` graph types lower to Metal shader and compute pipelines where the node is applicable |
| GPU storage buffers | Native substitute | Metal buffers, argument buffers, heaps, and indirect command encoding |
| Browser DOM, CSS, SVG, WebXR | Not applicable | SwiftUI views, Core Animation, RealityKit or ARKit where the app needs spatial presentation |
| `HTMLTexture`, `VideoFrameTexture` | Platform-specific | `Texture` from `CGImage`, `CVPixelBuffer`, or `AVPlayerItemVideoOutput` |
| `CanvasTexture` | Migrated | Core Graphics and `CGContextCanvas` |
| Web Audio | Migrated | `ThreeAudio` over AVFoundation |
| HTTP loaders | Migrated | `URLSession` file and network loading |
| Ray tracing and acceleration structures | Migrated as Metal API | `MetalRayTracingScene` through Metal acceleration structures |
| Shader compilation | Migrated subset | `ThreeShaderTranspiler` translates common GLSL to Metal Shading Language; unsupported constructs are listed in diagnostics |

## Current limitations

- `ThreeShaderTranspiler` translates vertex, fragment, and compute GLSL ES 3.00 shaders with preprocessor conditionals, arrays, structs, user functions, compute storage buffer blocks with std430 layout, shared compute variables, subroutine dispatch, interpolation qualifiers, sampler and image types, and compute built-ins. Multidimensional arrays, multiple declarators in one statement, global non-const variables with initializers, sampler and image arrays or function parameters, struct interface variables, std140 buffer layouts, and storage buffer blocks in vertex and fragment shaders are not supported yet. Use a `ShaderMaterial` with Metal Shading Language or a native Metal pipeline for those cases.
- `DRACOLoader` decodes Draco geometry and point clouds with the native Swift decoder.
- `KTX2Loader` supports uncompressed and Zstd-supercompressed KTX2 textures; Basis Universal supercompression needs a native transcoder.
- `KTXLoader` supports single-face compressed 2D KTX 1 files. Texture arrays and cubemaps are not supported.
- `EXRLoader` reads scanline images with uncompressed, RLE, ZIPS, and ZIP compression. Tiled, deep, multipart, and subsampled images are not supported.
- `USDLoader` reads ASCII USDA layers and USDZ packages. Binary USDC crate layers are not supported.
- `TTFLoader` reads TrueType outlines. CFF-flavored OpenType fonts and font collections are not supported.
- `AMFLoader` reads mesh volumes. The AMF constellation layout is not supported.
- `ColladaLoader` reads scenes, geometries, materials, and node hierarchies. Morph target animation is not supported.
- `EffectComposer` lacks stencil-based `MaskPass` until stencil attachments are added to `MetalRenderTarget`.
- TSL node coverage is incremental. Nodes without a Metal lowering are documented here and are not exposed as working APIs.
- WebXR and browser DOM interaction are not applicable to native Apple apps.

## Equivalence policy

Every planned or partial Three.js surface gets one of these outcomes:

1. A Swift and Metal implementation with tests.
2. A native Apple framework equivalent with documented API mapping.
3. A documented limitation when no native equivalent exists.

Browser-only surfaces are marked not applicable only after checking that no native equivalent exists.
