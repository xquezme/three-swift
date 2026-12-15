---
title: Docs Page Coverage
sidebar_label: Docs Pages
description: Mapping of all 836 three.js r187 documentation pages to ThreeSwift modules and types.
sidebar_position: 2
---

Snapshot: 836 upstream documentation pages from `docs/pages/*.html.md`.

## Status legend

- `ported` — public API and primary behavior are present in ThreeSwift.
- `partial` — the type is present but a material part of upstream API or renderer behavior is deferred.
- `planned` — not ported yet; the mapped module and type name identify the intended destination where one is known.
- `not applicable` — browser, DOM, WebXR, WebGPU-internal, or third-party-dependent surface that does not fit the Metal-only Swift port.

## Kind legend

- `Core class` — upstream `src` class or type page outside the node/TSL renderer tree.
- `Addon class` — `examples/jsm` add-on class page.
- `Addon module` — `examples/jsm` module page.
- `Module` — core module page.
- `Node/TSL` — node graph, node material, or TSL class page.
- `Renderer internal` — WebGPU/common renderer internal class page.
- `TSL reference` — TSL API reference page.
- `Manual` — top-level docs index or global page.

## Summary

| Status | Pages |
|---|---:|
| `ported` | 329 |
| `partial` | 19 |
| `planned` | 439 |
| `not applicable` | 49 |
| **Total** | **836** |

| Kind | Pages |
|---|---:|
| Core class | 226 |
| Addon class | 333 |
| Addon module | 72 |
| Module | 2 |
| Node/TSL | 175 |
| Renderer internal | 25 |
| TSL reference | 1 |
| Manual | 2 |
| **Total** | **836** |

## Mapping

| Upstream page | Kind | Status | ThreeSwift module | Primary type | Notes |
|---|---|---|---|---|---|
| AMFLoader | Addon class | ported | `ThreeLoaders` | `AMFLoader` | XML and ZIP AMF with units, materials, and multi-volume meshes ported. |
| AONode | Node/TSL | planned | `ThreeNodes` | `AONode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ARButton | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| AfterImageNode | Addon class | planned | `ThreeNodes` | `AfterImageNode` | Node/TSL addon; not ported yet. |
| AfterimagePass | Addon class | ported | `ThreePostprocessing` | `AfterimagePass` | Pass ported in ThreePostprocessing. |
| AmbientLight | Core class | ported | `ThreeObjects` | `AmbientLight` | Ported; @MainActor scene class; math values are copied rather than shared. |
| AmbientLightDataNode | Addon class | planned | `ThreeNodes` | `AmbientLightDataNode` | Node/TSL addon; not ported yet. |
| AmbientLightNode | Node/TSL | planned | `ThreeNodes` | `AmbientLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| AmmoPhysics | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| AnaglyphEffect | Addon class | planned | `ThreePostprocessing` | `AnaglyphEffect` | Addon not ported yet. |
| AnaglyphPassNode | Addon class | planned | `ThreeNodes` | `AnaglyphPassNode` | Node/TSL addon; not ported yet. |
| AnalyticLightNode | Node/TSL | planned | `ThreeNodes` | `AnalyticLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| AnimationAction | Core class | ported | `ThreeAnimation` | `AnimationAction` | Ported; typed value buffers and @MainActor mutators. |
| AnimationClip | Core class | ported | `ThreeAnimation` | `AnimationClip` | Ported; typed value buffers and @MainActor mutators. |
| AnimationClipCreator | Addon class | planned | `ThreeAnimation` | `AnimationClipCreator` | Addon not ported yet. |
| AnimationLoader | Core class | ported | `ThreeLoaders` | `AnimationLoader` | Ported with URLSession/Data/ImageIO native loading. |
| AnimationMixer | Core class | ported | `ThreeAnimation` | `AnimationMixer` | AnimationRoot protocol accepts Object3D or AnimationObjectGroup; typed value buffers. |
| AnimationObjectGroup | Core class | ported | `ThreeAnimation` | `AnimationObjectGroup` | Ported; typed value buffers and @MainActor mutators. |
| AnimationPathHelper | Addon class | planned | `ThreeHelpers` | `AnimationPathHelper` | Addon not ported yet. |
| AnimationUtils | Core class | ported | `ThreeAnimation` | `AnimationUtils` | Ported; typed value buffers and @MainActor mutators. |
| ArcCurve | Core class | ported | `ThreeCurves` | `ArcCurve` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| ArcballControls | Addon class | ported | `ThreeControls` | `ArcballControls` | Virtual trackball, pan, zoom, FOV wheel, touch, save/reset and ring gizmos ported; inertia, focus animation, clipboard state, and pan grid visuals are omitted. |
| ArrayCamera | Core class | ported | `ThreeObjects` | `ArrayCamera` | Ported; @MainActor scene class; math values are copied rather than shared. |
| ArrayElementNode | Node/TSL | planned | `ThreeNodes` | `ArrayElementNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ArrayNode | Node/TSL | planned | `ThreeNodes` | `ArrayNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ArrowHelper | Core class | ported | `ThreeHelpers` | `ArrowHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| AsciiEffect | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| AssignNode | Node/TSL | ported | `ThreeNodes` | `AssignNode` | Ported in ThreeNodes; AssignNode is covered by the node graph and TSL lowering surface. |
| AtomicFunctionNode | Node/TSL | planned | `ThreeNodes` | `AtomicFunctionNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| AttributeNode | Node/TSL | ported | `ThreeNodes` | `AttributeNode` | Ported in ThreeNodes; AttributeNode is covered by the node graph and TSL lowering surface. |
| Audio | Core class | ported | `ThreeAudio` | `Audio` | AVAudioPlayerNode/scheduled PCM replace Web Audio; setMediaElementSource/setMediaStreamSource are not applicable, use setNodeSource or setBuffer. |
| AudioAnalyser | Core class | ported | `ThreeAudio` | `AudioAnalyser` | Accelerate vDSP FFT with Hann window; offline process(_:) and live engine tap. |
| AudioContext | Core class | ported | `ThreeAudio` | `AudioContext` | AVAudioEngine-backed; call start() or startOffline for playback; typed AudioContextError for failures. |
| AudioListener | Core class | ported | `ThreeAudio` | `AudioListener` | AVAudioEnvironmentNode listener transforms replace Web Audio parameter ramps. |
| AudioLoader | Core class | ported | `ThreeLoaders` | `AudioLoader` | Ported with URLSession/Data/ImageIO native loading. |
| AxesHelper | Core class | ported | `ThreeHelpers` | `AxesHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| BVHLoader | Addon class | planned | `ThreeLoaders` | `BVHLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| Backend | Renderer internal | not applicable | — | — | Metal is the only backend; no renderer backend abstraction by design. |
| BarrierNode | Node/TSL | planned | `ThreeNodes` | `BarrierNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BasicEnvironmentNode | Node/TSL | planned | `ThreeNodes` | `BasicEnvironmentNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BasicLightMapNode | Node/TSL | planned | `ThreeNodes` | `BasicLightMapNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BasicLightingModel | Node/TSL | planned | `ThreeNodes` | `BasicLightingModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BatchedMesh | Core class | partial | `ThreeObjects` | `BatchedMesh` | Geometry pool, instance management, bounds, raycast, sort/culling, and pooled multi-range rendering ported; material arrays, wireframe, shader materials, morph targets, and skinning are deferred for batched draws. |
| BenchGenerator | Addon class | planned | `ThreeGeometries` | `BenchGenerator` | Addon not ported yet. |
| BezierInterpolant | Core class | ported | `ThreeAnimation` | `BezierInterpolant` | Lives in ThreeAnimation instead of ThreeMath with the keyframe tracks that use it. |
| BilateralBlurNode | Addon class | planned | `ThreeNodes` | `BilateralBlurNode` | Node/TSL addon; not ported yet. |
| BitcastNode | Node/TSL | planned | `ThreeNodes` | `BitcastNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BitcountNode | Node/TSL | planned | `ThreeNodes` | `BitcountNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BitonicSort_BitonicSort | Addon class | planned | `ThreeRenderMetal` | `BitonicSort_BitonicSort` | Addon not ported yet. |
| BlendMode | Renderer internal | partial | `ThreeMaterials` | `Blending / BlendEquation / BlendFactor` | No standalone BlendMode type; blending state lives on Material with typed enums. |
| BloomNode | Addon class | planned | `ThreeNodes` | `BloomNode` | Node/TSL addon; not ported yet. |
| BloomPass | Addon class | ported | `ThreePostprocessing` | `BloomPass` | Pass ported in ThreePostprocessing. |
| BokehPass | Addon class | ported | `ThreePostprocessing` | `BokehPass` | Pass ported in ThreePostprocessing. |
| Bone | Core class | ported | `ThreeObjects` | `Bone` | Ported; @MainActor scene class; math values are copied rather than shared. |
| BooleanKeyframeTrack | Core class | ported | `ThreeAnimation` | `BooleanKeyframeTrack` | Ported; typed value buffers and @MainActor mutators. |
| Box2 | Core class | ported | `ThreeMath` | `Box2` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Box3 | Core class | ported | `ThreeMath` | `Box3` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Box3Helper | Core class | ported | `ThreeHelpers` | `Box3Helper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| BoxGeometry | Core class | ported | `ThreeGeometries` | `BoxGeometry` | Ported; Float32 attributes and typed Parameters. |
| BoxHelper | Core class | ported | `ThreeHelpers` | `BoxHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| BoxLineGeometry | Addon class | planned | `ThreeGeometries` | `BoxLineGeometry` | Addon not ported yet. |
| BufferAttribute | Core class | ported | `ThreeCore` | `BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| BufferAttributeNode | Node/TSL | planned | `ThreeNodes` | `BufferAttributeNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BufferGeometry | Core class | ported | `ThreeGeometries` | `BufferGeometry` | Attributes use any GeometryAttribute; DrawRange count is Float; indirectOffset is a single Int; geometry raycast helper returns BufferGeometry.Face. |
| BufferGeometryLoader | Core class | ported | `ThreeLoaders` | `BufferGeometryLoader` | Ported with URLSession/Data/ImageIO native loading. |
| BufferNode | Node/TSL | planned | `ThreeNodes` | `BufferNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BuiltinNode | Node/TSL | planned | `ThreeNodes` | `BuiltinNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BumpMapNode | Node/TSL | planned | `ThreeNodes` | `BumpMapNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| BundleGroup | Renderer internal | not applicable | — | — | WebGPU render bundle grouping; no Metal equivalent. |
| BypassNode | Node/TSL | ported | `ThreeNodes` | `BypassNode` | Ported in ThreeNodes; BypassNode is covered by the node graph and TSL lowering surface. |
| CCDIKHelper | Addon class | planned | `ThreeAnimation` | `CCDIKHelper` | Addon not ported yet. |
| CCDIKSolver | Addon class | planned | `ThreeAnimation` | `CCDIKSolver` | Addon not ported yet. |
| CSM | Addon class | planned | `ThreeRenderMetal` | `CSM` | Addon not ported yet. |
| CSMFrustum | Addon class | planned | `ThreeRenderMetal` | `CSMFrustum` | Addon not ported yet. |
| CSMHelper | Addon class | planned | `ThreeHelpers` | `CSMHelper` | Addon not ported yet. |
| CSMShadowNode | Addon class | planned | `ThreeRenderMetal` | `CSMShadowNode` | Addon not ported yet. |
| CSS2DObject | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| CSS2DRenderer | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| CSS3DObject | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| CSS3DRenderer | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| CSS3DSprite | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| Cache | Core class | ported | `ThreeCore` | `Cache` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Camera | Core class | ported | `ThreeObjects` | `Camera` | Ported; @MainActor scene class; math values are copied rather than shared. |
| CameraHelper | Core class | ported | `ThreeHelpers` | `CameraHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| CanvasTarget | Renderer internal | not applicable | — | — | WebGPU canvas target internal; use MetalCanvas. |
| CanvasTexture | Core class | ported | `ThreeTextures` | `CanvasTexture` | Canvas2D/CGContextCanvas replace HTMLCanvasElement. |
| Capsule | Addon class | planned | `ThreeMath` | `Capsule` | Addon not ported yet. |
| CapsuleGeometry | Core class | ported | `ThreeGeometries` | `CapsuleGeometry` | Ported; Float32 attributes and typed Parameters. |
| CarGenerator | Addon class | planned | `ThreeGeometries` | `CarGenerator` | Addon not ported yet. |
| CatmullRomCurve3 | Core class | ported | `ThreeCurves` | `CatmullRomCurve3` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| ChromaticAberrationNode | Addon class | planned | `ThreeNodes` | `ChromaticAberrationNode` | Node/TSL addon; not ported yet. |
| CinquefoilKnot | Addon class | planned | `ThreeCurves` | `CinquefoilKnot` | Addon not ported yet. |
| CircleGeometry | Core class | ported | `ThreeGeometries` | `CircleGeometry` | Ported; Float32 attributes and typed Parameters. |
| CityGenerator | Addon class | planned | `ThreeGeometries` | `CityGenerator` | Addon not ported yet. |
| ClearMaskPass | Addon class | planned | `ThreePostprocessing` | `ClearMaskPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| ClearPass | Addon class | ported | `ThreePostprocessing` | `ClearPass` | Clear pass ported with color/alpha clear overrides. |
| ClippingGroup | Core class | ported | `ThreeObjects` | `ClippingGroup` | Ported; @MainActor scene class; math values are copied rather than shared. |
| ClippingNode | Node/TSL | planned | `ThreeNodes` | `ClippingNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Clock | Core class | ported | `ThreeCore` | `Clock` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| ClusteredLighting | Addon class | planned | `ThreeNodes` | `ClusteredLighting` | Addon not ported yet. |
| ClusteredLightsNode | Addon class | planned | `ThreeNodes` | `ClusteredLightsNode` | Node/TSL addon; not ported yet. |
| CodeNode | Node/TSL | ported | `ThreeNodes` | `CodeNode` | Ported in ThreeNodes; CodeNode is covered by the node graph and TSL lowering surface. |
| ColladaComposer | Addon class | planned | `ThreeLoaders` | `ColladaComposer` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| ColladaLoader | Addon class | ported | `ThreeLoaders` | `ColladaLoader` | DAE XML geometry, effects, materials, transforms, up-axis, and unit scale ported. |
| ColladaParser | Addon class | planned | `ThreeLoaders` | `ColladaParser` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| Color | Core class | ported | `ThreeMath` | `Color` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| ColorConverter | Addon class | ported | `ThreeMath` | `ColorConverter` | HSV conversion utility with achromatic handling, clamping, hue wrapping, round trips, and linear working color space behavior. |
| ColorEnvironment | Addon class | planned | `ThreeNodes` | `ColorEnvironment` | Addon not ported yet. |
| ColorKeyframeTrack | Core class | ported | `ThreeAnimation` | `ColorKeyframeTrack` | Ported; typed value buffers and @MainActor mutators. |
| ColorSpaceNode | Node/TSL | planned | `ThreeNodes` | `ColorSpaceNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ColorWheel | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| CompressedArrayTexture | Core class | ported | `ThreeTextures` | `CompressedArrayTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| CompressedCubeTexture | Core class | ported | `ThreeTextures` | `CompressedCubeTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| CompressedTexture | Core class | ported | `ThreeTextures` | `CompressedTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| CompressedTextureLoader | Core class | ported | `ThreeLoaders` | `CompressedTextureLoader` | Ported with URLSession/Data/ImageIO native loading. |
| ComputeBuiltinNode | Node/TSL | planned | `ThreeNodes` | `ComputeBuiltinNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ComputeNode | Node/TSL | planned | `ThreeNodes` | `ComputeNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ConditionalNode | Node/TSL | ported | `ThreeNodes` | `ConditionalNode` | Ported in ThreeNodes; ConditionalNode is covered by the node graph and TSL lowering surface. |
| ConeGeometry | Core class | ported | `ThreeGeometries` | `ConeGeometry` | Ported; Float32 attributes and typed Parameters. |
| ConstNode | Node/TSL | ported | `ThreeNodes` | `ConstNode` | Ported in ThreeNodes; ConstNode is covered by the node graph and TSL lowering surface. |
| ContextNode | Node/TSL | ported | `ThreeNodes` | `ContextNode` | Ported in ThreeNodes; ContextNode is covered by the node graph and TSL lowering surface. |
| Controls | Core class | ported | `ThreeCore` | `Controls` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| ConvertNode | Node/TSL | ported | `ThreeNodes` | `ConvertNode` | Ported in ThreeNodes; ConvertNode is covered by the node graph and TSL lowering surface. |
| ConvexGeometry | Addon class | planned | `ThreeGeometries` | `ConvexGeometry` | Addon not ported yet. |
| ConvexHull | Addon class | planned | `ThreeMath` | `ConvexHull` | Addon not ported yet. |
| ConvexObjectBreaker | Addon class | planned | `ThreeObjects` | `ConvexObjectBreaker` | Addon not ported yet. |
| CountingSort | Addon class | planned | `ThreeRenderMetal` | `CountingSort` | Addon not ported yet. |
| CubeCamera | Core class | ported | `ThreeObjects` | `CubeCamera` | Six face cameras and onRender closure replace the renderer argument; update(_:) avoids a renderer dependency. |
| CubeDepthTexture | Core class | ported | `ThreeTextures` | `CubeDepthTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| CubeMapNode | Node/TSL | planned | `ThreeNodes` | `CubeMapNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| CubeRenderTarget | Renderer internal | partial | `ThreeRenderMetal` | `MetalCubeRenderTarget` | Cube target GPU attachments are represented by MetalCubeRenderTarget; the WebGPU internal CubeRenderTarget type is not exposed. |
| CubeTexture | Core class | ported | `ThreeTextures` | `CubeTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| CubeTextureLoader | Core class | ported | `ThreeLoaders` | `CubeTextureLoader` | Ported with URLSession/Data/ImageIO native loading. |
| CubeTextureNode | Node/TSL | planned | `ThreeNodes` | `CubeTextureNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| CubeTexturePass | Addon class | planned | `ThreePostprocessing` | `CubeTexturePass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| CubicBezierCurve | Core class | ported | `ThreeCurves` | `CubicBezierCurve` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| CubicBezierCurve3 | Core class | ported | `ThreeCurves` | `CubicBezierCurve3` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| CubicInterpolant | Core class | ported | `ThreeMath` | `CubicInterpolant` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Curve | Core class | ported | `ThreeCurves` | `Curve&lt;Point: CurvePoint&gt;` | Generic point type; empty CurvePath returns a zero point; Float32 tangent/Frenet comparisons use documented tolerances. |
| CurvePath | Core class | ported | `ThreeCurves` | `CurvePath&lt;Point: CurvePoint&gt;` | Generic curve path; getPoint returns a zero point when empty. |
| CylinderGeometry | Core class | ported | `ThreeGeometries` | `CylinderGeometry` | Ported; Float32 attributes and typed Parameters. |
| Cylindrical | Core class | ported | `ThreeMath` | `Cylindrical` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| DDSLoader | Addon class | planned | `ThreeLoaders` | `DDSLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| DRACOExporter | Addon class | planned | — | — | Addon not ported yet. |
| DRACOLoader | Addon class | partial | `ThreeLoaders` | `DRACOLoader` | Configuration and typed failure surface ported; Draco decoding is not available in the current codecs. |
| Data3DTexture | Core class | ported | `ThreeTextures` | `Data3DTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| DataArrayTexture | Core class | ported | `ThreeTextures` | `DataArrayTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| DataTexture | Core class | ported | `ThreeTextures` | `DataTexture` | Ported; native ImageSource/Canvas2D/VideoFrameSource replace DOM inputs. |
| DataTextureLoader | Core class | ported | `ThreeLoaders` | `DataTextureLoader` | Ported with URLSession/Data/ImageIO native loading. |
| DataUtils | Core class | ported | `ThreeMath` | `DataUtils` | Half-float values are UInt16 bit patterns. |
| DebugEnvironment | Addon class | planned | `ThreeNodes` | `DebugEnvironment` | Addon not ported yet. |
| DecalGeometry | Addon class | planned | `ThreeGeometries` | `DecalGeometry` | Addon not ported yet. |
| DecoratedTorusKnot4a | Addon class | planned | `ThreeCurves` | `DecoratedTorusKnot4a` | Addon not ported yet. |
| DecoratedTorusKnot4b | Addon class | planned | `ThreeCurves` | `DecoratedTorusKnot4b` | Addon not ported yet. |
| DecoratedTorusKnot5a | Addon class | planned | `ThreeCurves` | `DecoratedTorusKnot5a` | Addon not ported yet. |
| DecoratedTorusKnot5c | Addon class | planned | `ThreeCurves` | `DecoratedTorusKnot5c` | Addon not ported yet. |
| DenoiseNode | Addon class | planned | `ThreeNodes` | `DenoiseNode` | Node/TSL addon; not ported yet. |
| DepthOfFieldNode | Addon class | planned | `ThreeNodes` | `DepthOfFieldNode` | Node/TSL addon; not ported yet. |
| DepthTexture | Core class | ported | `ThreeTextures` | `DepthTexture` | Invalid depth format traps with a precondition instead of throwing at runtime. |
| DirectRenderPipeline | Renderer internal | planned | `ThreeNodes` | `DirectRenderPipeline` | WebGPU renderer pipeline internal; node renderer is not ported. |
| DirectionalLight | Core class | ported | `ThreeObjects` | `DirectionalLight` | Ported; @MainActor scene class; math values are copied rather than shared. |
| DirectionalLightDataNode | Addon class | planned | `ThreeNodes` | `DirectionalLightDataNode` | Node/TSL addon; not ported yet. |
| DirectionalLightHelper | Core class | ported | `ThreeHelpers` | `DirectionalLightHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| DirectionalLightNode | Node/TSL | planned | `ThreeNodes` | `DirectionalLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| DirectionalLightShadow | Core class | ported | `ThreeObjects` | `DirectionalLightShadow` | Ported; @MainActor scene class; math values are copied rather than shared. |
| DiscreteInterpolant | Core class | ported | `ThreeMath` | `DiscreteInterpolant` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| DodecahedronGeometry | Core class | ported | `ThreeGeometries` | `DodecahedronGeometry` | Ported; Float32 attributes and typed Parameters. |
| DotScreenNode | Addon class | planned | `ThreeNodes` | `DotScreenNode` | Node/TSL addon; not ported yet. |
| DotScreenPass | Addon class | ported | `ThreePostprocessing` | `DotScreenPass` | Pass ported in ThreePostprocessing. |
| DragControls | Addon class | ported | `ThreeControls` | `DragControls` | ControlsHost pointer events; drag state and events preserved. |
| DynamicLighting | Addon class | planned | `ThreeNodes` | `DynamicLighting` | Addon not ported yet. |
| DynamicLightsNode | Addon class | planned | `ThreeNodes` | `DynamicLightsNode` | Node/TSL addon; not ported yet. |
| EXRExporter | Addon class | ported | `ThreeExporters` | `EXRExporter` | Scanline OpenEXR export with half or float precision and NONE/RLE/ZIPS/ZIP compression ported. |
| EXRLoader | Addon class | ported | `ThreeLoaders` | `EXRLoader` | Scanline OpenEXR decoding to half-float or float data textures ported. |
| Earcut | Core class | ported | `ThreeGeometries` | `Earcut` | Ported; Float32 attributes and typed Parameters. |
| EdgeSplitModifier | Addon class | planned | `ThreeGeometries` | `EdgeSplitModifier` | Addon not ported yet. |
| EdgesGeometry | Core class | ported | `ThreeGeometries` | `EdgesGeometry` | Ported; Float32 attributes and typed Parameters. |
| EffectComposer | Addon class | partial | `ThreePostprocessing` | `EffectComposer` | Ping-pong targets, pass chain, and all ported passes are wired; MaskPass/ClearMaskPass are omitted (stencil), MetalRenderer always clears, and setSize recreates immutable-size targets. |
| EllipseCurve | Core class | ported | `ThreeCurves` | `EllipseCurve` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| EnvMapCDFGenerator | Addon class | planned | `ThreeNodes` | `EnvMapCDFGenerator` | Node/TSL addon; not ported yet. |
| EnvironmentNode | Node/TSL | planned | `ThreeNodes` | `EnvironmentNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Euler | Core class | ported | `ThreeMath` | `Euler` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| EventDispatcher | Core class | ported | `ThreeCore` | `EventDispatcher` | Closure listeners return EventListener tokens for removal. |
| EventNode | Node/TSL | planned | `ThreeNodes` | `EventNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ExpressionNode | Node/TSL | ported | `ThreeNodes` | `ExpressionNode` | Ported in ThreeNodes; ExpressionNode is covered by the node graph and TSL lowering surface. |
| ExternalTexture | Core class | ported | `ThreeTextures` | `ExternalTexture` | sourceTexture is an MTLTexture? handle instead of WebGLTexture/GPUTexture. |
| ExtrudeGeometry | Core class | ported | `ThreeGeometries` | `ExtrudeGeometry` | Typed Options and UVGenerator; single-shape and array initializers replace the JS union. |
| FBXLoader | Addon class | ported | `ThreeLoaders` | `FBXLoader` | Binary and ASCII FBX hierarchy, geometry, materials, and transform animations ported. |
| FSR1Node | Addon class | planned | `ThreeNodes` | `FSR1Node` | Node/TSL addon; not ported yet. |
| FXAANode | Addon class | planned | `ThreeNodes` | `FXAANode` | Node/TSL addon; not ported yet. |
| FXAAPass | Addon class | ported | `ThreePostprocessing` | `FXAAPass` | Pass ported in ThreePostprocessing. |
| FaceFrame | Addon class | planned | `ThreeGeometries` | `FaceFrame` | Addon not ported yet. |
| FigureEightPolynomialKnot | Addon class | planned | `ThreeCurves` | `FigureEightPolynomialKnot` | Addon not ported yet. |
| FileLoader | Core class | ported | `ThreeLoaders` | `FileLoader` | Ported with URLSession/Data/ImageIO native loading. |
| FilmNode | Addon class | planned | `ThreeNodes` | `FilmNode` | Node/TSL addon; not ported yet. |
| FilmPass | Addon class | ported | `ThreePostprocessing` | `FilmPass` | Pass ported in ThreePostprocessing. |
| FirstPersonControls | Addon class | ported | `ThreeControls` | `FirstPersonControls` | ControlsHost input adaptation; DOM pointer lock replaced by explicit handlers. |
| FlakesTexture | Addon class | planned | `ThreeTextures` | `FlakesTexture` | Addon not ported yet. |
| FlipNode | Node/TSL | planned | `ThreeNodes` | `FlipNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Float16BufferAttribute | Core class | ported | `ThreeCore` | `Float16BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Float32BufferAttribute | Core class | ported | `ThreeCore` | `Float32BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Flow | Addon class | planned | `ThreeGeometries` | `Flow` | Addon not ported yet. |
| FlyControls | Addon class | ported | `ThreeControls` | `FlyControls` | ControlsHost key/pointer handlers replace DOM listeners. |
| Fog | Core class | ported | `ThreeObjects` | `Fog` | Ported; @MainActor scene class; math values are copied rather than shared. |
| FogExp2 | Core class | ported | `ThreeObjects` | `FogExp2` | Ported; @MainActor scene class; math values are copied rather than shared. |
| Font | Addon class | planned | `ThreeLoaders` | `Font` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| FontLoader | Addon class | planned | `ThreeLoaders` | `FontLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| ForestGenerator | Addon class | planned | `ThreeGeometries` | `ForestGenerator` | Addon not ported yet. |
| FramebufferTexture | Core class | ported | `ThreeTextures` | `FramebufferTexture` | MetalRenderer copies a framebuffer region natively. |
| FrontFacingNode | Node/TSL | ported | `ThreeNodes` | `FrontFacingNode` | Ported in ThreeNodes; FrontFacingNode is covered by the node graph and TSL lowering surface. |
| Frustum | Core class | ported | `ThreeMath` | `Frustum` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| FrustumArray | Core class | ported | `ThreeMath` | `FrustumArray` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| FullScreenQuad | Addon class | ported | `ThreePostprocessing` | `FullScreenQuad` | PlaneGeometry(2,2) quad with V-flipped UVs replaces the full-screen triangle; v=0 is the top of the image in shader passes. |
| FunctionCallNode | Node/TSL | ported | `ThreeNodes` | `FunctionCallNode` | Ported in ThreeNodes; FunctionCallNode is covered by the node graph and TSL lowering surface. |
| FunctionNode | Node/TSL | ported | `ThreeNodes` | `FunctionNode` | Ported in ThreeNodes; FunctionNode is covered by the node graph and TSL lowering surface. |
| FunctionOverloadingNode | Node/TSL | planned | `ThreeNodes` | `FunctionOverloadingNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| GCodeLoader | Addon class | ported | `ThreeLoaders` | `GCodeLoader` | Per-layer or merged toolpaths ported. |
| GLBufferAttribute | Core class | ported | `ThreeCore` | `GLBufferAttribute` | buffer is an AnyObject? handle instead of WebGLBuffer. |
| GLSLNodeBuilder | Node/TSL | planned | `ThreeNodes` | `GLSLNodeBuilder` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| GLSLNodeFunction | Node/TSL | planned | `ThreeNodes` | `GLSLNodeFunction` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| GLSLNodeParser | Node/TSL | planned | `ThreeNodes` | `GLSLNodeParser` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| GLTFExporter | Addon class | partial | `ThreeExporters` | `GLTFExporter` | Core glTF/GLB, embedded PNG/JPEG/WebP textures, skins, morph targets, cameras, lights, and clearcoat/transmission/texture-transform material extensions ported; plugins, GPU instancing, and the remaining material extensions are not exported. |
| GLTFGaussianSplatLoaderExtension | Addon class | planned | `ThreeLoaders` | `GLTFGaussianSplatLoaderExtension` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| GLTFLoader | Addon class | partial | `ThreeLoaders` | `GLTFLoader` | Core glTF/GLB, sparse/interleaved accessors, lights, cameras, skins, morph targets, and STEP/LINEAR/CUBICSPLINE animation ported; decoder hooks for KTX2, Draco, and meshopt are wired, with Basis transcoding, Draco, and meshoptimizer decoding reporting typed errors until those codecs land; advanced physical material extensions are not applied. |
| GPUComputationRenderer | Addon class | planned | `ThreeRenderMetal` | `GPUComputationRenderer` | Addon not ported yet. |
| GTAONode | Addon class | planned | `ThreeNodes` | `GTAONode` | Node/TSL addon; not ported yet. |
| GTAOPass | Addon class | planned | `ThreePostprocessing` | `GTAOPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| GaussianBlurNode | Addon class | planned | `ThreeNodes` | `GaussianBlurNode` | Node/TSL addon; not ported yet. |
| GaussianSplat | Addon class | planned | `ThreeObjects` | `GaussianSplat` | Addon not ported yet. |
| GaussianSplatPLYLoader | Addon class | planned | `ThreeLoaders` | `GaussianSplatPLYLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| GlitchPass | Addon class | planned | `ThreePostprocessing` | `GlitchPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| GodraysNode | Addon class | planned | `ThreeNodes` | `GodraysNode` | Node/TSL addon; not ported yet. |
| GrannyKnot | Addon class | planned | `ThreeCurves` | `GrannyKnot` | Addon not ported yet. |
| GridHelper | Core class | ported | `ThreeHelpers` | `GridHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| GroundedSkybox | Addon class | planned | `ThreeNodes` | `GroundedSkybox` | Addon not ported yet. |
| Group | Core class | ported | `ThreeObjects` | `Group` | Ported; @MainActor scene class; math values are copied rather than shared. |
| Gyroscope | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| HDRCubeTextureLoader | Addon class | planned | `ThreeLoaders` | `HDRCubeTextureLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| HDRLoader | Addon class | ported | `ThreeLoaders` | `HDRLoader` | Radiance RGBE parser with deprecated RGBELoader alias; standard -Y/+X orientation only. |
| HTMLMesh | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| HTMLTexture | Core class | not applicable | — | — | No DOM elements or paint events; use CanvasTexture with Canvas2D or an ImageSource-backed texture. |
| HalftonePass | Addon class | ported | `ThreePostprocessing` | `HalftonePass` | Pass ported in ThreePostprocessing. |
| HeartCurve | Addon class | planned | `ThreeCurves` | `HeartCurve` | Addon not ported yet. |
| HelixCurve | Addon class | planned | `ThreeCurves` | `HelixCurve` | Addon not ported yet. |
| HemisphereLight | Core class | ported | `ThreeObjects` | `HemisphereLight` | Ported; @MainActor scene class; math values are copied rather than shared. |
| HemisphereLightDataNode | Addon class | planned | `ThreeNodes` | `HemisphereLightDataNode` | Node/TSL addon; not ported yet. |
| HemisphereLightHelper | Core class | ported | `ThreeHelpers` | `HemisphereLightHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| HemisphereLightNode | Node/TSL | planned | `ThreeNodes` | `HemisphereLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| HydrantGenerator | Addon class | planned | `ThreeGeometries` | `HydrantGenerator` | Addon not ported yet. |
| IESLoader | Addon class | planned | `ThreeLoaders` | `IESLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| IESSpotLight | Core class | planned | `ThreeNodes` | `IESSpotLight` | WebGPU-only light; not ported. |
| IESSpotLightNode | Node/TSL | planned | `ThreeNodes` | `IESSpotLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| IcosahedronGeometry | Core class | ported | `ThreeGeometries` | `IcosahedronGeometry` | Ported; Float32 attributes and typed Parameters. |
| ImageBitmapLoader | Core class | ported | `ThreeLoaders` | `ImageBitmapLoader` | Ported with URLSession/Data/ImageIO native loading. |
| ImageLoader | Core class | ported | `ThreeLoaders` | `ImageLoader` | Ported with URLSession/Data/ImageIO native loading. |
| ImageUtils | Core class | ported | `ThreeTextures` | `ImageUtils` | Data URL encoding and sRGB-to-linear conversion for CoreGraphics, canvas, data, and typed-array sources through ImageIO. |
| ImportanceSampledEnvironment | Addon class | planned | `ThreeNodes` | `ImportanceSampledEnvironment` | Node/TSL addon; not ported yet. |
| ImprovedNoise | Addon class | planned | `ThreeMath` | `ImprovedNoise` | Addon not ported yet. |
| IndexNode | Node/TSL | planned | `ThreeNodes` | `IndexNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| IndirectStorageBufferAttribute | Renderer internal | planned | `ThreeNodes` | `IndirectStorageBufferAttribute` | WebGPU/TSL renderer internal; not ported. |
| Info | Renderer internal | ported | `ThreeRenderMetal` | `MetalRenderer` | Ported in ThreeRenderMetal. |
| InputNode | Node/TSL | ported | `ThreeNodes` | `InputNode` | Ported in ThreeNodes; InputNode is covered by the node graph and TSL lowering surface. |
| InspectorBase | Renderer internal | not applicable | — | — | Browser inspector UI; not part of the port. |
| InspectorNode | Node/TSL | planned | `ThreeNodes` | `InspectorNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| InstancedBufferAttribute | Core class | ported | `ThreeCore` | `InstancedBufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| InstancedBufferGeometry | Core class | ported | `ThreeGeometries` | `InstancedBufferGeometry` | Ported; Float32 attributes and typed Parameters. |
| InstancedFlow | Addon class | planned | `ThreeGeometries` | `InstancedFlow` | Addon not ported yet. |
| InstancedInterleavedBuffer | Core class | ported | `ThreeCore` | `InstancedInterleavedBuffer` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| InstancedMesh | Core class | ported | `ThreeObjects` | `InstancedMesh` | Matrices, colors, morph texture, bounds, raycast, dispose, and cached instanced GPU draws with shadow support ported; morph targets and skinning are deferred for instanced draws. |
| Int16BufferAttribute | Core class | ported | `ThreeCore` | `Int16BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Int32BufferAttribute | Core class | ported | `ThreeCore` | `Int32BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Int8BufferAttribute | Core class | ported | `ThreeCore` | `Int8BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| InteractionManager | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| InteractiveGroup | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| InterleavedBuffer | Core class | ported | `ThreeCore` | `InterleavedBuffer` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| InterleavedBufferAttribute | Core class | ported | `ThreeCore` | `InterleavedBufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Interpolant | Core class | ported | `ThreeMath` | `Interpolant` | Protocol with struct conformers rather than subclassing; custom interpolants conform and implement interpolate_. |
| IrradianceNode | Node/TSL | planned | `ThreeNodes` | `IrradianceNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| IsolateNode | Node/TSL | planned | `ThreeNodes` | `IsolateNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| JXLLoader | Addon class | planned | `ThreeLoaders` | `JXLLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| JoinNode | Node/TSL | planned | `ThreeNodes` | `JoinNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| JoltPhysics | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| KMZLoader | Addon class | planned | `ThreeLoaders` | `KMZLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| KSPLATLoader | Addon class | planned | `ThreeLoaders` | `KSPLATLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| KTX2Exporter | Addon class | partial | `ThreeExporters` | `KTX2Exporter` | Data texture 2D/3D/array export only; renderer readback variant is not ported. |
| KTX2Loader | Addon class | partial | `ThreeLoaders` | `KTX2Loader` | Uncompressed KTX2 textures ported through ThreeCodecs; Basis Universal supercompression is not available. |
| KTXLoader | Addon class | planned | `ThreeLoaders` | `KTXLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| KeyframeTrack | Core class | ported | `ThreeAnimation` | `KeyframeTrack` | Ported; typed value buffers and @MainActor mutators. |
| KnotCurve | Addon class | planned | `ThreeCurves` | `KnotCurve` | Addon not ported yet. |
| LDrawConditionalLineMaterial | Addon class | planned | `ThreeMaterials` | `LDrawConditionalLineMaterial` | Addon not ported yet. |
| LDrawLoader | Addon class | ported | `ThreeLoaders` | `LDrawLoader` | Embedded and external parts, color directives, BFC winding, lines, conditional lines, and building steps ported. |
| LDrawUtils | Addon class | planned | `ThreeLoaders` | `LDrawUtils` | Addon not ported yet. |
| LOD | Core class | ported | `ThreeObjects` | `LOD` | Ported; @MainActor scene class; math values are copied rather than shared. |
| LUT3DStyle | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| LUT3dlLoader | Addon class | planned | `ThreeLoaders` | `LUT3dlLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| LUTCubeLoader | Addon class | planned | `ThreeLoaders` | `LUTCubeLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| LUTImageLoader | Addon class | planned | `ThreeLoaders` | `LUTImageLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| LUTPass | Addon class | planned | `ThreePostprocessing` | `LUTPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| LWOLoader | Addon class | planned | `ThreeLoaders` | `LWOLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| LatheGeometry | Core class | ported | `ThreeGeometries` | `LatheGeometry` | Vector parameters serialize as coordinate pairs in JSON. |
| Layers | Core class | ported | `ThreeCore` | `Layers` | Sendable bitmask value type instead of a mutable reference object. |
| Lensflare | Addon class | planned | `ThreeObjects` | `Lensflare` | Addon not ported yet. |
| LensflareElement | Addon class | planned | `ThreeObjects` | `LensflareElement` | Addon not ported yet. |
| LensflareMesh | Addon class | planned | `ThreeObjects` | `LensflareMesh` | Addon not ported yet. |
| LensflareNode | Addon class | planned | `ThreeNodes` | `LensflareNode` | Node/TSL addon; not ported yet. |
| Light | Core class | ported | `ThreeObjects` | `Light` | Ported; @MainActor scene class; math values are copied rather than shared. |
| LightMapper | Addon class | planned | `ThreeRenderMetal` | `LightMapper` | Addon not ported yet. |
| LightProbe | Core class | ported | `ThreeObjects` | `LightProbe` | LightProbe API is ported with spherical harmonics payload; the Metal renderer skips LightProbe lighting. |
| LightProbeGenerator | Addon class | planned | `ThreeObjects` | `LightProbeGenerator` | Addon not ported yet. |
| LightProbeGrid | Addon class | planned | `ThreeRenderMetal` | `LightProbeGrid` | Addon not ported yet. |
| LightProbeGridHelperWebGL | Addon class | planned | `ThreeRenderMetal` | `LightProbeGridHelperWebGL` | Addon not ported yet. |
| LightProbeGridWebGL | Addon class | planned | `ThreeRenderMetal` | `LightProbeGridWebGL` | Addon not ported yet. |
| LightProbeHelper | Addon class | planned | `ThreeHelpers` | `LightProbeHelper` | Addon not ported yet. |
| LightProbeNode | Node/TSL | planned | `ThreeNodes` | `LightProbeNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| LightShadow | Core class | ported | `ThreeObjects` | `LightShadow` | Ported; @MainActor scene class; math values are copied rather than shared. |
| LightingContextNode | Node/TSL | planned | `ThreeNodes` | `LightingContextNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| LightingModel | Node/TSL | planned | `ThreeNodes` | `LightingModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| LightingNode | Node/TSL | planned | `ThreeNodes` | `LightingNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| LightsNode | Node/TSL | planned | `ThreeNodes` | `LightsNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Line | Core class | ported | `ThreeObjects` | `Line` | Ported; @MainActor scene class; math values are copied rather than shared. |
| Line2 | Addon class | planned | `ThreeObjects` | `Line2` | Addon not ported yet. |
| Line2NodeMaterial | Node/TSL | planned | `ThreeNodes` | `Line2NodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Line3 | Core class | ported | `ThreeMath` | `Line3` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| LineBasicMaterial | Core class | ported | `ThreeMaterials` | `LineBasicMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| LineBasicNodeMaterial | Node/TSL | planned | `ThreeNodes` | `LineBasicNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| LineCurve | Core class | ported | `ThreeCurves` | `LineCurve` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| LineCurve3 | Core class | ported | `ThreeCurves` | `LineCurve3` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| LineDashedMaterial | Core class | ported | `ThreeMaterials` | `LineDashedMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| LineDashedNodeMaterial | Node/TSL | planned | `ThreeNodes` | `LineDashedNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| LineGeometry | Addon class | planned | `ThreeGeometries` | `LineGeometry` | Addon not ported yet. |
| LineLoop | Core class | ported | `ThreeObjects` | `LineLoop` | Ported; @MainActor scene class; math values are copied rather than shared. |
| LineMaterial | Addon class | planned | `ThreeMaterials` | `LineMaterial` | Addon not ported yet. |
| LineSegments | Core class | ported | `ThreeObjects` | `LineSegments` | Ported; @MainActor scene class; math values are copied rather than shared. |
| LineSegments2 | Addon class | planned | `ThreeObjects` | `LineSegments2` | Addon not ported yet. |
| LineSegmentsGeometry | Addon class | planned | `ThreeGeometries` | `LineSegmentsGeometry` | Addon not ported yet. |
| LinearInterpolant | Core class | ported | `ThreeMath` | `LinearInterpolant` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Loader | Core class | ported | `ThreeCore` | `Loader` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| LoaderUtils | Core class | ported | `ThreeLoaders` | `LoaderUtils` | Ported with URLSession/Data/ImageIO native loading. |
| LoadingManager | Core class | ported | `ThreeCore` | `LoadingManager` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| LoftGeometry | Addon class | planned | `ThreeGeometries` | `LoftGeometry` | Addon not ported yet. |
| LoopNode | Node/TSL | ported | `ThreeNodes` | `LoopNode` | Ported in ThreeNodes; LoopNode is covered by the node graph and TSL lowering surface. |
| Lut | Addon class | planned | `ThreeMath` | `Lut` | Addon not ported yet. |
| Lut3DNode | Addon class | planned | `ThreeNodes` | `Lut3DNode` | Node/TSL addon; not ported yet. |
| MD2Character | Addon class | planned | `ThreeObjects` | `MD2Character` | Addon not ported yet. |
| MD2CharacterComplex | Addon class | planned | `ThreeObjects` | `MD2CharacterComplex` | Addon not ported yet. |
| MD2Loader | Addon class | ported | `ThreeLoaders` | `MD2Loader` | Frame meshes and morph animations ported. |
| MDDLoader | Addon class | planned | `ThreeLoaders` | `MDDLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| MRTNode | Node/TSL | planned | `ThreeNodes` | `MRTNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MTLLoader | Addon class | ported | `ThreeLoaders` | `MTLLoader` | Typed MaterialOptions and MaterialCreator; throwing parse. |
| MapControls | Addon class | ported | `ThreeControls` | `MapControls` | OrbitControls subclass with map-style pan; ControlsHost input adaptation. |
| MarchingCubes | Addon class | planned | `ThreeObjects` | `MarchingCubes` | Addon not ported yet. |
| MaskPass | Addon class | planned | `ThreePostprocessing` | `MaskPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| Material | Core class | ported | `ThreeMaterials` | `Material` | Typed Parameters structs and ShaderSource replace dynamic objects; Texture.toJSON is not available, so material JSON texture entries are minimal. |
| MaterialLoader | Core class | ported | `ThreeLoaders` | `MaterialLoader` | Ported with URLSession/Data/ImageIO native loading. |
| MaterialNode | Node/TSL | planned | `ThreeNodes` | `MaterialNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MaterialReferenceNode | Node/TSL | planned | `ThreeNodes` | `MaterialReferenceNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MaterialXLoader | Addon class | planned | `ThreeLoaders` | `MaterialXLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| MathNode | Node/TSL | ported | `ThreeNodes` | `MathNode` | Ported in ThreeNodes; MathNode is covered by the node graph and TSL lowering surface. |
| MathUtils | Core class | ported | `ThreeMath` | `MathUtils` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Matrix2 | Core class | ported | `ThreeMath` | `Matrix2` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Matrix3 | Core class | ported | `ThreeMath` | `Matrix3` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Matrix4 | Core class | ported | `ThreeMath` | `Matrix4` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| MaxMipLevelNode | Node/TSL | planned | `ThreeNodes` | `MaxMipLevelNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MemberNode | Node/TSL | ported | `ThreeNodes` | `MemberNode` | Ported in ThreeNodes; MemberNode is covered by the node graph and TSL lowering surface. |
| Mesh | Core class | ported | `ThreeObjects` | `Mesh` | Ported; @MainActor scene class; math values are copied rather than shared. |
| MeshBasicMaterial | Core class | ported | `ThreeMaterials` | `MeshBasicMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshBasicNodeMaterial | Node/TSL | ported | `ThreeNodes` | `MeshBasicNodeMaterial` | Ported in ThreeNodes; MeshBasicNodeMaterial is covered by the node graph and TSL lowering surface. |
| MeshDepthMaterial | Core class | ported | `ThreeMaterials` | `MeshDepthMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshDistanceMaterial | Core class | ported | `ThreeMaterials` | `MeshDistanceMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshLambertMaterial | Core class | ported | `ThreeMaterials` | `MeshLambertMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshLambertNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshLambertNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshMatcapMaterial | Core class | ported | `ThreeMaterials` | `MeshMatcapMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshMatcapNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshMatcapNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshNormalMaterial | Core class | ported | `ThreeMaterials` | `MeshNormalMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshNormalNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshNormalNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshPhongMaterial | Core class | ported | `ThreeMaterials` | `MeshPhongMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshPhongNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshPhongNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshPhysicalMaterial | Core class | ported | `ThreeMaterials` | `MeshPhysicalMaterial` | Full r187 parameter and property surface; Metal renderer currently renders the Standard metallic-roughness core and defers clearcoat, transmission, sheen, iridescence, anisotropy, and dispersion. |
| MeshPhysicalNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshPhysicalNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshSSSNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshSSSNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshStandardMaterial | Core class | ported | `ThreeMaterials` | `MeshStandardMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshStandardNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshStandardNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshSurfaceSampler | Addon class | planned | `ThreeMath` | `MeshSurfaceSampler` | Addon not ported yet. |
| MeshToonMaterial | Core class | ported | `ThreeMaterials` | `MeshToonMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| MeshToonNodeMaterial | Node/TSL | planned | `ThreeNodes` | `MeshToonNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| MeshletDrawingPipeline | Addon class | planned | `ThreeRenderMetal` | `MeshletDrawingPipeline` | Addon not ported yet. |
| ModelNode | Node/TSL | ported | `ThreeNodes` | `ModelNode` | Ported in ThreeNodes; ModelNode is covered by the node graph and TSL lowering surface. |
| Module | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| MorphAnimMesh | Addon class | planned | `ThreeObjects` | `MorphAnimMesh` | Addon not ported yet. |
| MorphBlendMesh | Addon class | planned | `ThreeObjects` | `MorphBlendMesh` | Addon not ported yet. |
| NRRDLoader | Addon class | planned | `ThreeLoaders` | `NRRDLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| NURBSCurve | Addon class | planned | `ThreeCurves` | `NURBSCurve` | Addon not ported yet. |
| NURBSSurface | Addon class | planned | `ThreeCurves` | `NURBSSurface` | Addon not ported yet. |
| NURBSVolume | Addon class | planned | `ThreeCurves` | `NURBSVolume` | Addon not ported yet. |
| Node | Node/TSL | ported | `ThreeNodes` | `Node` | Ported in ThreeNodes; Node is covered by the node graph and TSL lowering surface. |
| NodeAttribute | Node/TSL | ported | `ThreeNodes` | `NodeAttribute` | Ported in ThreeNodes; NodeAttribute is covered by the node graph and TSL lowering surface. |
| NodeBuilder | Node/TSL | ported | `ThreeNodes` | `NodeBuilder` | Ported in ThreeNodes; NodeBuilder is covered by the node graph and TSL lowering surface. |
| NodeCache | Node/TSL | ported | `ThreeNodes` | `NodeCache` | Ported in ThreeNodes; NodeCache is covered by the node graph and TSL lowering surface. |
| NodeCode | Node/TSL | ported | `ThreeNodes` | `NodeCode` | Ported in ThreeNodes; NodeCode is covered by the node graph and TSL lowering surface. |
| NodeError | Node/TSL | ported | `ThreeNodes` | `NodeError` | Ported in ThreeNodes; NodeError is covered by the node graph and TSL lowering surface. |
| NodeFrame | Node/TSL | ported | `ThreeNodes` | `NodeFrame` | Ported in ThreeNodes; NodeFrame is covered by the node graph and TSL lowering surface. |
| NodeFunction | Node/TSL | ported | `ThreeNodes` | `NodeFunction` | Ported in ThreeNodes; NodeFunction is covered by the node graph and TSL lowering surface. |
| NodeFunctionInput | Node/TSL | ported | `ThreeNodes` | `NodeFunctionInput` | Ported in ThreeNodes; NodeFunctionInput is covered by the node graph and TSL lowering surface. |
| NodeLoader | Node/TSL | planned | `ThreeLoaders` | `NodeLoader` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| NodeMaterial | Node/TSL | ported | `ThreeNodes` | `NodeMaterial` | Ported in ThreeNodes; NodeMaterial is covered by the node graph and TSL lowering surface. |
| NodeMaterialInstance | Node/TSL | planned | `ThreeNodes` | `NodeMaterialInstance` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| NodeMaterialLoader | Node/TSL | planned | `ThreeLoaders` | `NodeMaterialLoader` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| NodeMaterialObserver | Node/TSL | planned | `ThreeNodes` | `NodeMaterialObserver` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| NodeObjectLoader | Node/TSL | planned | `ThreeLoaders` | `NodeObjectLoader` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| NodeParser | Node/TSL | ported | `ThreeNodes` | `NodeParser` | Ported in ThreeNodes; NodeParser is covered by the node graph and TSL lowering surface. |
| NodeUniform | Node/TSL | ported | `ThreeNodes` | `NodeUniform` | Ported in ThreeNodes; NodeUniform is covered by the node graph and TSL lowering surface. |
| NodeVar | Node/TSL | ported | `ThreeNodes` | `NodeVar` | Ported in ThreeNodes; NodeVar is covered by the node graph and TSL lowering surface. |
| NodeVarying | Node/TSL | ported | `ThreeNodes` | `NodeVarying` | Ported in ThreeNodes; NodeVarying is covered by the node graph and TSL lowering surface. |
| NormalMapNode | Node/TSL | planned | `ThreeNodes` | `NormalMapNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| NumberKeyframeTrack | Core class | ported | `ThreeAnimation` | `NumberKeyframeTrack` | Ported; typed value buffers and @MainActor mutators. |
| OBB | Addon class | planned | `ThreeMath` | `OBB` | Addon not ported yet. |
| OBJExporter | Addon class | ported | `ThreeExporters` | `OBJExporter` | Text OBJ export ported; numeric formatting uses Swift shortest Float descriptions. |
| OBJLoader | Addon class | ported | `ThreeLoaders` | `OBJLoader` | Parser throws LoaderError on malformed data; Group.materialLibraries is backed by userData. |
| OITPassNode | Addon class | planned | `ThreeNodes` | `OITPassNode` | Node/TSL addon; not ported yet. |
| Object3D | Core class | ported | `ThreeCore` | `Object3D` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Object3DNode | Node/TSL | planned | `ThreeNodes` | `Object3DNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ObjectLoader | Core class | ported | `ThreeLoaders` | `ObjectLoader` | Ported with URLSession/Data/ImageIO native loading. |
| OctahedronGeometry | Core class | ported | `ThreeGeometries` | `OctahedronGeometry` | Ported; Float32 attributes and typed Parameters. |
| Octree | Addon class | planned | `ThreeMath` | `Octree` | Addon not ported yet. |
| OctreeHelper | Addon class | planned | `ThreeHelpers` | `OctreeHelper` | Addon not ported yet. |
| OculusHandModel | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| OculusHandPointerModel | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| OperatorNode | Node/TSL | ported | `ThreeNodes` | `OperatorNode` | Ported in ThreeNodes; OperatorNode is covered by the node graph and TSL lowering surface. |
| OrbitControls | Addon class | ported | `ThreeControls` | `OrbitControls` | ControlsHost replaces DOM listeners; emits change plus additive objectChange alias. |
| OrthographicCamera | Core class | ported | `ThreeObjects` | `OrthographicCamera` | Ported; @MainActor scene class; math values are copied rather than shared. |
| OutlineEffect | Addon class | planned | `ThreePostprocessing` | `OutlineEffect` | Addon not ported yet. |
| OutlineNode | Addon class | planned | `ThreeNodes` | `OutlineNode` | Node/TSL addon; not ported yet. |
| OutlinePass | Addon class | planned | `ThreePostprocessing` | `OutlinePass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| OutputPass | Addon class | ported | `ThreePostprocessing` | `OutputPass` | Pass ported in ThreePostprocessing. |
| OutputStructNode | Node/TSL | ported | `ThreeNodes` | `OutputStructNode` | Ported in ThreeNodes; OutputStructNode is covered by the node graph and TSL lowering surface. |
| OverrideContextNode | Node/TSL | planned | `ThreeNodes` | `OverrideContextNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PCDLoader | Addon class | ported | `ThreeLoaders` | `PCDLoader` | ASCII, binary, and LZF point clouds ported. |
| PDBLoader | Addon class | planned | `ThreeLoaders` | `PDBLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| PLYExporter | Addon class | ported | `ThreeExporters` | `PLYExporter` | ASCII and binary PLY export with PLYExportResult; synchronous onDone and shortest Float formatting. |
| PLYLoader | Addon class | ported | `ThreeLoaders` | `PLYLoader` | Float32 attributes; other property kinds keep integer/float storage and normalized flags. |
| PMREMGenerator | Core class | ported | `ThreeRenderMetal` | `PMREMGenerator` | PMREM environment prefiltering ported for equirectangular, cubemap, and scene inputs. |
| PMREMNode | Node/TSL | planned | `ThreeNodes` | `PMREMNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PVRLoader | Addon class | ported | `ThreeLoaders` | `PVRLoader` | PVR v2/v3 PVRTC textures, mipmaps, and cubemaps ported. |
| PackFloatNode | Node/TSL | planned | `ThreeNodes` | `PackFloatNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Packed4x8IntegerNode | Node/TSL | planned | `ThreeNodes` | `Packed4x8IntegerNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ParallaxBarrierEffect | Addon class | planned | `ThreePostprocessing` | `ParallaxBarrierEffect` | Addon not ported yet. |
| ParallaxBarrierPassNode | Addon class | planned | `ThreeNodes` | `ParallaxBarrierPassNode` | Node/TSL addon; not ported yet. |
| ParameterNode | Node/TSL | ported | `ThreeNodes` | `ParameterNode` | Ported in ThreeNodes; ParameterNode is covered by the node graph and TSL lowering surface. |
| ParametricGeometry | Addon class | planned | `ThreeGeometries` | `ParametricGeometry` | Addon not ported yet. |
| Pass | Addon class | ported | `ThreePostprocessing` | `Pass` | Base pass and FullScreenQuad ported; mask state is omitted pending stencil support. |
| PassMultipleTextureNode | Node/TSL | planned | `ThreeNodes` | `PassMultipleTextureNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PassNode | Node/TSL | planned | `ThreeNodes` | `PassNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PassTextureNode | Node/TSL | planned | `ThreeNodes` | `PassTextureNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Path | Core class | ported | `ThreeCurves` | `Path` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| PersonGenerator | Addon class | planned | `ThreeGeometries` | `PersonGenerator` | Addon not ported yet. |
| PerspectiveCamera | Core class | ported | `ThreeObjects` | `PerspectiveCamera` | Ported; @MainActor scene class; math values are copied rather than shared. |
| PhongLightingModel | Node/TSL | planned | `ThreeNodes` | `PhongLightingModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PhysicalLightingModel | Node/TSL | planned | `ThreeNodes` | `PhysicalLightingModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PixelationPassNode | Addon class | planned | `ThreeNodes` | `PixelationPassNode` | Node/TSL addon; not ported yet. |
| Plane | Core class | ported | `ThreeMath` | `Plane` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| PlaneGeometry | Core class | ported | `ThreeGeometries` | `PlaneGeometry` | Ported; Float32 attributes and typed Parameters. |
| PlaneHelper | Core class | ported | `ThreeHelpers` | `PlaneHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| PointLight | Core class | ported | `ThreeObjects` | `PointLight` | Ported; @MainActor scene class; math values are copied rather than shared. |
| PointLightDataNode | Addon class | planned | `ThreeNodes` | `PointLightDataNode` | Node/TSL addon; not ported yet. |
| PointLightHelper | Core class | ported | `ThreeHelpers` | `PointLightHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| PointLightNode | Node/TSL | planned | `ThreeNodes` | `PointLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PointLightShadow | Core class | ported | `ThreeObjects` | `PointLightShadow` | Ported; @MainActor scene class; math values are copied rather than shared. |
| PointShadowNode | Node/TSL | planned | `ThreeNodes` | `PointShadowNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PointUVNode | Node/TSL | planned | `ThreeNodes` | `PointUVNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PointerLockControls | Addon class | ported | `ThreeControls` | `PointerLockControls` | Pointer lock handled through ControlsHost; explicit key/pointer handlers. |
| Points | Core class | ported | `ThreeObjects` | `Points` | Ported; @MainActor scene class; math values are copied rather than shared. |
| PointsMaterial | Core class | ported | `ThreeMaterials` | `PointsMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| PointsNodeMaterial | Node/TSL | planned | `ThreeNodes` | `PointsNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PolarGridHelper | Core class | ported | `ThreeHelpers` | `PolarGridHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| PolyhedronGeometry | Core class | ported | `ThreeGeometries` | `PolyhedronGeometry` | Ported; Float32 attributes and typed Parameters. |
| PositionalAudio | Core class | ported | `ThreeAudio` | `PositionalAudio` | AVAudioEnvironmentNode replaces PannerNode; source orientation and cone fields are stored but not modeled. |
| PositionalAudioHelper | Addon class | planned | `ThreeHelpers` | `PositionalAudioHelper` | Addon not ported yet. |
| PostProcessing | Renderer internal | planned | `ThreeNodes` | `PostProcessing` | Node-based post-processing is not ported. |
| ProgressiveLightMap | Addon class | planned | `ThreeRenderMetal` | `ProgressiveLightMap` | Addon not ported yet. |
| Projector | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| ProjectorLight | Core class | planned | `ThreeNodes` | `ProjectorLight` | WebGPU-only light; not ported. |
| ProjectorLightNode | Node/TSL | planned | `ThreeNodes` | `ProjectorLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| PropertyBinding | Core class | ported | `ThreeAnimation` | `PropertyBinding` | Dynamic JS property lookup is limited to documented Object3D, Material, bone, material-array, and morph paths; unknown paths no-op. |
| PropertyMixer | Core class | ported | `ThreeAnimation` | `PropertyMixer` | Ported; typed value buffers and @MainActor mutators. |
| PropertyNode | Node/TSL | ported | `ThreeNodes` | `PropertyNode` | Ported in ThreeNodes; PropertyNode is covered by the node graph and TSL lowering surface. |
| QuadMesh | Renderer internal | partial | `ThreePostprocessing` | `FullScreenQuad` | WebGPU internal quad mesh is replaced by FullScreenQuad. |
| QuadraticBezierCurve | Core class | ported | `ThreeCurves` | `QuadraticBezierCurve` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| QuadraticBezierCurve3 | Core class | ported | `ThreeCurves` | `QuadraticBezierCurve3` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| Quaternion | Core class | ported | `ThreeMath` | `Quaternion` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| QuaternionKeyframeTrack | Core class | ported | `ThreeAnimation` | `QuaternionKeyframeTrack` | Ported; typed value buffers and @MainActor mutators. |
| QuaternionLinearInterpolant | Core class | ported | `ThreeMath` | `QuaternionLinearInterpolant` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| RGBShiftNode | Addon class | planned | `ThreeNodes` | `RGBShiftNode` | Node/TSL addon; not ported yet. |
| RTTNode | Node/TSL | planned | `ThreeNodes` | `RTTNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| RangeNode | Node/TSL | planned | `ThreeNodes` | `RangeNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| RapierHelper | Addon class | planned | `ThreeHelpers` | `RapierHelper` | Addon not ported yet. |
| RapierPhysics | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| RawShaderMaterial | Core class | ported | `ThreeMaterials` | `RawShaderMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| Ray | Core class | ported | `ThreeMath` | `Ray` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Raycaster | Core class | ported | `ThreeCore` | `Raycaster` | Camera and XR controller inputs use protocols RaycasterCamera and RaycasterXRController; face payload uses RaycastFace. |
| ReadbackBuffer | Renderer internal | partial | `ThreeRenderMetal` | `MetalReadback` | Internal readback buffer is replaced by full-target MetalReadback. |
| RectAreaLight | Core class | ported | `ThreeObjects` | `RectAreaLight` | RectAreaLight API is ported; the Metal renderer skips RectAreaLight lighting. |
| RectAreaLightHelper | Addon class | planned | `ThreeHelpers` | `RectAreaLightHelper` | Addon not ported yet. |
| RectAreaLightNode | Node/TSL | planned | `ThreeNodes` | `RectAreaLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| RectAreaLightTexturesLib | Addon class | planned | `ThreeRenderMetal` | `RectAreaLightTexturesLib` | Addon not ported yet. |
| RectAreaLightUniformsLib | Addon class | planned | `ThreeRenderMetal` | `RectAreaLightUniformsLib` | Addon not ported yet. |
| RecurrentDenoiseNode | Addon class | planned | `ThreeNodes` | `RecurrentDenoiseNode` | Node/TSL addon; not ported yet. |
| ReferenceAttributeNode | Node/TSL | planned | `ThreeNodes` | `ReferenceAttributeNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ReferenceBaseNode | Node/TSL | planned | `ThreeNodes` | `ReferenceBaseNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ReferenceElementNode | Node/TSL | planned | `ThreeNodes` | `ReferenceElementNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ReferenceNode | Node/TSL | planned | `ThreeNodes` | `ReferenceNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Reflector | Addon class | planned | `ThreeObjects` | `Reflector` | Addon not ported yet. |
| ReflectorForSSRPass | Addon class | planned | `ThreeObjects` | `ReflectorForSSRPass` | Addon not ported yet. |
| ReflectorNode | Node/TSL | planned | `ThreeNodes` | `ReflectorNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Refractor | Addon class | planned | `ThreeObjects` | `Refractor` | Addon not ported yet. |
| RenderOutputNode | Node/TSL | planned | `ThreeNodes` | `RenderOutputNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| RenderPass | Addon class | partial | `ThreePostprocessing` | `RenderPass` | Clear color/alpha overrides and overrideMaterial work; MetalRenderer always clears color/depth, so clear=false cannot preserve the destination. |
| RenderPipeline | Renderer internal | planned | `ThreeNodes` | `RenderPipeline` | WebGPU renderer pipeline internal; node renderer is not ported. |
| RenderPixelatedPass | Addon class | planned | `ThreePostprocessing` | `RenderPixelatedPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| RenderTarget | Core class | ported | `ThreeCore` | `RenderTarget` | Descriptor with RenderTargetTexture attachment descriptors; GPU resources live in MetalRenderTarget. |
| RenderTarget3D | Core class | ported | `ThreeCore` | `RenderTarget3D` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| RenderTransitionPass | Addon class | planned | `ThreePostprocessing` | `RenderTransitionPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| Renderer | Renderer internal | partial | `ThreeRenderMetal` | `MetalRenderer` | WebGPU common Renderer architecture is not ported; MetalRenderer is the single Metal backend. |
| RendererReferenceNode | Node/TSL | planned | `ThreeNodes` | `RendererReferenceNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| RetroPassNode | Addon class | planned | `ThreeNodes` | `RetroPassNode` | Node/TSL addon; not ported yet. |
| Rhino3dmLoader | Addon class | planned | `ThreeLoaders` | `Rhino3dmLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| RingGeometry | Core class | ported | `ThreeGeometries` | `RingGeometry` | Ported; Float32 attributes and typed Parameters. |
| RollerCoasterGeometry | Addon class | planned | `ThreeGeometries` | `RollerCoasterGeometry` | Addon not ported yet. |
| RollerCoasterLiftersGeometry | Addon class | planned | `ThreeGeometries` | `RollerCoasterLiftersGeometry` | Addon not ported yet. |
| RollerCoasterShadowGeometry | Addon class | planned | `ThreeGeometries` | `RollerCoasterShadowGeometry` | Addon not ported yet. |
| RoomEnvironment | Addon class | planned | `ThreeRenderMetal` | `RoomEnvironment` | Addon not ported yet. |
| RotateNode | Node/TSL | planned | `ThreeNodes` | `RotateNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| RoundedBoxGeometry | Addon class | planned | `ThreeGeometries` | `RoundedBoxGeometry` | Addon not ported yet. |
| SAOPass | Addon class | planned | `ThreePostprocessing` | `SAOPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| SMAANode | Addon class | planned | `ThreeNodes` | `SMAANode` | Node/TSL addon; not ported yet. |
| SMAAPass | Addon class | planned | `ThreePostprocessing` | `SMAAPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| SPLATLoader | Addon class | planned | `ThreeLoaders` | `SPLATLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| SPZLoader | Addon class | planned | `ThreeLoaders` | `SPZLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| SSAAPassNode | Addon class | planned | `ThreeNodes` | `SSAAPassNode` | Node/TSL addon; not ported yet. |
| SSAARenderPass | Addon class | planned | `ThreePostprocessing` | `SSAARenderPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| SSAONode | Addon class | planned | `ThreeNodes` | `SSAONode` | Node/TSL addon; not ported yet. |
| SSAOPass | Addon class | planned | `ThreePostprocessing` | `SSAOPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| SSGINode | Addon class | planned | `ThreeNodes` | `SSGINode` | Node/TSL addon; not ported yet. |
| SSRNode | Addon class | planned | `ThreeNodes` | `SSRNode` | Node/TSL addon; not ported yet. |
| SSRPass | Addon class | planned | `ThreePostprocessing` | `SSRPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| SSSLightingModel | Node/TSL | planned | `ThreeNodes` | `SSSLightingModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| SSSNode | Addon class | planned | `ThreeNodes` | `SSSNode` | Node/TSL addon; not ported yet. |
| STLExporter | Addon class | ported | `ThreeExporters` | `STLExporter` | Text and binary STL export with STLExportResult. |
| STLLoader | Addon class | ported | `ThreeLoaders` | `STLLoader` | Binary and ASCII parsing; hasColors/alpha exposed via geometry userData. |
| SVGLoader | Addon class | ported | `ThreeLoaders` | `SVGLoader` | Path, shape, CSS, and transform parsing with static shape, material, and stroke helpers ported. |
| SVGObject | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| SVGRenderer | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| SampleNode | Node/TSL | planned | `ThreeNodes` | `SampleNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| SavePass | Addon class | planned | `ThreePostprocessing` | `SavePass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| Scene | Core class | ported | `ThreeObjects` | `Scene` | background/fog use SceneBackground and SceneFog protocols; renderer supports background colors and fog but not background textures/environment. |
| SceneOptimizer | Addon class | planned | `ThreeObjects` | `SceneOptimizer` | Addon not ported yet. |
| ScreenNode | Node/TSL | planned | `ThreeNodes` | `ScreenNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Sculptor | Addon class | planned | `ThreeObjects` | `Sculptor` | Addon not ported yet. |
| SelectionBox | Addon class | planned | `ThreeObjects` | `SelectionBox` | Addon not ported yet. |
| SelectionHelper | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| SetNode | Node/TSL | planned | `ThreeNodes` | `SetNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ShaderMaterial | Core class | ported | `ThreeMaterials` | `ShaderMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| ShaderPass | Addon class | partial | `ThreePostprocessing` | `ShaderPass` | GLSL subset via ThreeShaderTranspiler only; loops, user functions, structs, arrays, and GLSL3 are rejected with diagnostics. |
| ShadowBaseNode | Node/TSL | planned | `ThreeNodes` | `ShadowBaseNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ShadowMapViewer | Addon class | planned | `ThreeHelpers` | `ShadowMapViewer` | Addon not ported yet. |
| ShadowMaskModel | Node/TSL | planned | `ThreeNodes` | `ShadowMaskModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ShadowMaterial | Core class | ported | `ThreeMaterials` | `ShadowMaterial` | Typed Parameters; transparent by default. |
| ShadowMesh | Addon class | planned | `ThreeObjects` | `ShadowMesh` | Addon not ported yet. |
| ShadowNode | Node/TSL | planned | `ThreeNodes` | `ShadowNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ShadowNodeMaterial | Node/TSL | planned | `ThreeNodes` | `ShadowNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Shape | Core class | ported | `ThreeCurves` | `Shape` | ExtractPoints is a typed nested value; mutating contour helpers take inout arrays. |
| ShapeGeometry | Core class | ported | `ThreeGeometries` | `ShapeGeometry` | Ported; Float32 attributes and typed Parameters. |
| ShapePath | Core class | ported | `ThreeCurves` | `ShapePath` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| ShapeUtils | Core class | ported | `ThreeGeometries` | `ShapeUtils` | Mutating array helpers take inout arrays; triangulateShape works on copies. |
| SharpenNode | Addon class | planned | `ThreeNodes` | `SharpenNode` | Node/TSL addon; not ported yet. |
| SidewalkGenerator | Addon class | planned | `ThreeGeometries` | `SidewalkGenerator` | Addon not ported yet. |
| SimplexNoise | Addon class | planned | `ThreeMath` | `SimplexNoise` | Addon not ported yet. |
| SimplifyModifier | Addon class | planned | `ThreeGeometries` | `SimplifyModifier` | Addon not ported yet. |
| Skeleton | Core class | ported | `ThreeObjects` | `Skeleton` | Ported; @MainActor scene class; math values are copied rather than shared. |
| SkeletonHelper | Core class | ported | `ThreeHelpers` | `SkeletonHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| SkinnedMesh | Core class | ported | `ThreeObjects` | `SkinnedMesh` | Binding, skin weights, skinned bounds/raycast ported; renderer skinning is deferred. |
| Sky | Addon class | planned | `ThreeObjects` | `Sky` | Addon not ported yet. |
| SkyGeometry | Addon class | planned | `ThreeGeometries` | `SkyGeometry` | Addon not ported yet. |
| SkyMesh | Addon class | planned | `ThreeObjects` | `SkyMesh` | Addon not ported yet. |
| SkyscraperGenerator | Addon class | planned | `ThreeGeometries` | `SkyscraperGenerator` | Addon not ported yet. |
| SobelOperatorNode | Addon class | planned | `ThreeNodes` | `SobelOperatorNode` | Node/TSL addon; not ported yet. |
| Source | Core class | ported | `ThreeTextures` | `Source` | Deprecated alias mapped to TextureSource. |
| Sphere | Core class | ported | `ThreeMath` | `Sphere` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| SphereGeometry | Core class | ported | `ThreeGeometries` | `SphereGeometry` | Ported; Float32 attributes and typed Parameters. |
| Spherical | Core class | ported | `ThreeMath` | `Spherical` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| SphericalHarmonics3 | Core class | ported | `ThreeMath` | `SphericalHarmonics3` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| SplineCurve | Core class | ported | `ThreeCurves` | `SplineCurve` | Ported; generic Curve&lt;Point&gt; and value-type target arguments. |
| SplitNode | Node/TSL | ported | `ThreeNodes` | `SplitNode` | Ported in ThreeNodes; SplitNode is covered by the node graph and TSL lowering surface. |
| SpotLight | Core class | ported | `ThreeObjects` | `SpotLight` | Ported; @MainActor scene class; math values are copied rather than shared. |
| SpotLightDataNode | Addon class | planned | `ThreeNodes` | `SpotLightDataNode` | Node/TSL addon; not ported yet. |
| SpotLightHelper | Core class | ported | `ThreeHelpers` | `SpotLightHelper` | Ported; helper value copies refresh via update/updateMatrixWorld. |
| SpotLightNode | Node/TSL | planned | `ThreeNodes` | `SpotLightNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| SpotLightShadow | Core class | ported | `ThreeObjects` | `SpotLightShadow` | Ported; @MainActor scene class; math values are copied rather than shared. |
| Sprite | Core class | ported | `ThreeObjects` | `Sprite` | Ported; @MainActor scene class; math values are copied rather than shared. |
| SpriteMaterial | Core class | ported | `ThreeMaterials` | `SpriteMaterial` | Ported; typed Parameters structs replace dynamic option objects. |
| SpriteNodeMaterial | Node/TSL | planned | `ThreeNodes` | `SpriteNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| StackNode | Node/TSL | ported | `ThreeNodes` | `StackNode` | Ported in ThreeNodes; StackNode is covered by the node graph and TSL lowering surface. |
| StackTrace | Node/TSL | planned | `ThreeNodes` | `StackTrace` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| StandardDrawingPipeline | Renderer internal | planned | `ThreeNodes` | `StandardDrawingPipeline` | WebGPU renderer pipeline internal; node renderer is not ported. |
| StandardNodeLibrary | Node/TSL | planned | `ThreeNodes` | — | Node/TSL class is not ported yet; planned for ThreeNodes. |
| StereoCamera | Core class | ported | `ThreeObjects` | `StereoCamera` | Ported; @MainActor scene class; math values are copied rather than shared. |
| StereoCompositePassNode | Addon class | planned | `ThreeNodes` | `StereoCompositePassNode` | Node/TSL addon; not ported yet. |
| StereoEffect | Addon class | planned | `ThreePostprocessing` | `StereoEffect` | Addon not ported yet. |
| StereoPassNode | Addon class | planned | `ThreeNodes` | `StereoPassNode` | Node/TSL addon; not ported yet. |
| Storage3DTexture | Renderer internal | planned | `ThreeNodes` | `Storage3DTexture` | WebGPU/TSL renderer internal; not ported. |
| StorageArrayElementNode | Node/TSL | planned | `ThreeNodes` | `StorageArrayElementNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| StorageArrayTexture | Renderer internal | planned | `ThreeNodes` | `StorageArrayTexture` | WebGPU/TSL renderer internal; not ported. |
| StorageBufferAttribute | Renderer internal | planned | `ThreeNodes` | `StorageBufferAttribute` | WebGPU/TSL renderer internal; not ported. |
| StorageBufferNode | Node/TSL | planned | `ThreeNodes` | `StorageBufferNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| StorageInstancedBufferAttribute | Renderer internal | planned | `ThreeNodes` | `StorageInstancedBufferAttribute` | WebGPU/TSL renderer internal; not ported. |
| StorageTexture | Renderer internal | planned | `ThreeNodes` | `StorageTexture` | WebGPU/TSL renderer internal; not ported. |
| StorageTexture3DNode | Node/TSL | planned | `ThreeNodes` | `StorageTexture3DNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| StorageTextureNode | Node/TSL | planned | `ThreeNodes` | `StorageTextureNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| StreetTreeGenerator | Addon class | planned | `ThreeGeometries` | `StreetTreeGenerator` | Addon not ported yet. |
| StreetlightGenerator | Addon class | planned | `ThreeGeometries` | `StreetlightGenerator` | Addon not ported yet. |
| StringKeyframeTrack | Core class | ported | `ThreeAnimation` | `StringKeyframeTrack` | Ported; typed value buffers and @MainActor mutators. |
| StructNode | Node/TSL | ported | `ThreeNodes` | `StructNode` | Ported in ThreeNodes; StructNode is covered by the node graph and TSL lowering surface. |
| StructTypeNode | Node/TSL | ported | `ThreeNodes` | `StructTypeNode` | Ported in ThreeNodes; StructTypeNode is covered by the node graph and TSL lowering surface. |
| SubBuildNode | Node/TSL | ported | `ThreeNodes` | `SubBuildNode` | Ported in ThreeNodes; SubBuildNode is covered by the node graph and TSL lowering surface. |
| SubgroupFunctionNode | Node/TSL | planned | `ThreeNodes` | `SubgroupFunctionNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| SunLight | Addon class | planned | `ThreeObjects` | `SunLight` | Addon not ported yet. |
| SunLightNode | Addon class | planned | `ThreeNodes` | `SunLightNode` | Addon not ported yet. |
| SunLightShadow | Addon class | planned | `ThreeObjects` | `SunLightShadow` | Addon not ported yet. |
| SunShadowNode | Addon class | planned | `ThreeNodes` | `SunShadowNode` | Addon not ported yet. |
| TAARenderPass | Addon class | planned | `ThreePostprocessing` | `TAARenderPass` | Postprocessing pass addon not ported yet; planned for ThreePostprocessing. |
| TAAUNode | Addon class | planned | `ThreeNodes` | `TAAUNode` | Node/TSL addon; not ported yet. |
| TDSLoader | Addon class | ported | `ThreeLoaders` | `TDSLoader` | 3DS chunk scenes, Phong materials, and texture references ported. |
| TGALoader | Addon class | ported | `ThreeLoaders` | `TGALoader` | Throwing parse; ImageIO-backed decode. |
| TIFFLoader | Addon class | planned | `ThreeLoaders` | `TIFFLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| TRAANode | Addon class | planned | `ThreeNodes` | `TRAANode` | Node/TSL addon; not ported yet. |
| TSL | TSL reference | ported | `ThreeNodes` | `TSL` | Ported in ThreeNodes; TSL is covered by the node graph and TSL lowering surface. |
| TTFLoader | Addon class | ported | `ThreeLoaders` | `TTFLoader` | TrueType glyph outlines, metrics, and name records ported. |
| Tab | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| TeapotGeometry | Addon class | planned | `ThreeGeometries` | `TeapotGeometry` | Addon not ported yet. |
| TempNode | Node/TSL | ported | `ThreeNodes` | `TempNode` | Ported in ThreeNodes; TempNode is covered by the node graph and TSL lowering surface. |
| TemporalReprojectNode | Addon class | planned | `ThreeNodes` | `TemporalReprojectNode` | Node/TSL addon; not ported yet. |
| TerrainGenerator | Addon class | planned | `ThreeGeometries` | `TerrainGenerator` | Addon not ported yet. |
| TessellateModifier | Addon class | planned | `ThreeGeometries` | `TessellateModifier` | Addon not ported yet. |
| TetrahedronGeometry | Core class | ported | `ThreeGeometries` | `TetrahedronGeometry` | Ported; Float32 attributes and typed Parameters. |
| TextGeometry | Addon class | planned | `ThreeGeometries` | `TextGeometry` | Addon not ported yet. |
| Texture | Core class | ported | `ThreeTextures` | `Texture` | Full r187 property surface with native ImageSource; transformUv, update ranges, dispose events, and version counters ported. |
| Texture3DNode | Node/TSL | planned | `ThreeNodes` | `Texture3DNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| TextureHelper | Addon class | planned | `ThreeHelpers` | `TextureHelper` | Addon not ported yet. |
| TextureLoader | Core class | ported | `ThreeLoaders` | `TextureLoader` | Ported with URLSession/Data/ImageIO native loading. |
| TextureNode | Node/TSL | ported | `ThreeNodes` | `TextureNode` | Ported in ThreeNodes; TextureNode is covered by the node graph and TSL lowering surface. |
| TexturePass | Addon class | ported | `ThreePostprocessing` | `TexturePass` | Uses a MeshBasicMaterial full-screen quad instead of CopyShader; samples upright; premultiplyAlpha expects premultiplied texels. |
| TextureSizeNode | Node/TSL | planned | `ThreeNodes` | `TextureSizeNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| TextureSource | Core class | ported | `ThreeTextures` | `TextureSource` | ImageSource replaces DOM image inputs; cube image arrays report the first face dimensions. |
| TextureUtils | Core class | ported | `ThreeTextures` | `TextureUtils` | Texture contain/cover/fill transforms and byte-length calculations for uncompressed and PVRTC formats. |
| ThreeMFLoader | Addon class | ported | `ThreeLoaders` | `ThreeMFLoader` | ZIP 3MF packages with components, build items, materials, vertex colors, and texture groups ported. |
| TileCreasedNormalsPlugin | Addon class | planned | `ThreeNodes` | `TileCreasedNormalsPlugin` | Addon not ported yet. |
| TileShadowNode | Addon class | planned | `ThreeNodes` | `TileShadowNode` | Node/TSL addon; not ported yet. |
| TileShadowNodeHelper | Addon class | planned | `ThreeNodes` | `TileShadowNodeHelper` | Node/TSL addon; not ported yet. |
| Timer | Core class | ported | `ThreeCore` | `Timer` | connect()/disconnect() take no document argument; DOM Page Visibility handling is a no-op. |
| TimestampQueryPool | Renderer internal | planned | `ThreeRenderMetal` | `TimestampQueryPool` | GPU timestamp queries are not ported yet. |
| ToneMappingNode | Node/TSL | planned | `ThreeNodes` | `ToneMappingNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ToonLightingModel | Node/TSL | planned | `ThreeNodes` | `ToonLightingModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ToonOutlinePassNode | Node/TSL | planned | `ThreeNodes` | `ToonOutlinePassNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| TorusGeometry | Core class | ported | `ThreeGeometries` | `TorusGeometry` | Ported; Float32 attributes and typed Parameters. |
| TorusKnot | Addon class | planned | `ThreeCurves` | `TorusKnot` | Addon not ported yet. |
| TorusKnotGeometry | Core class | ported | `ThreeGeometries` | `TorusKnotGeometry` | Ported; Float32 attributes and typed Parameters. |
| TrackballControls | Addon class | ported | `ThreeControls` | `TrackballControls` | DOM events use ControlsHost handlers; ordered key list exposed as keyCodes. |
| TrafficlightGenerator | Addon class | planned | `ThreeGeometries` | `TrafficlightGenerator` | Addon not ported yet. |
| TransformControls | Addon class | ported | `ThreeControls` | `TransformControls` | ControlsHost and normalized Vector2 pointer handlers replace DOM listeners; camera is the non-optional Controls slot and object is optional. |
| TransitionNode | Addon class | planned | `ThreeNodes` | `TransitionNode` | Node/TSL addon; not ported yet. |
| Transpiler | Addon class | planned | `ThreeNodes` | `Transpiler` | Addon not ported yet. |
| TrashcanGenerator | Addon class | planned | `ThreeGeometries` | `TrashcanGenerator` | Addon not ported yet. |
| TreeGenerator | Addon class | planned | `ThreeGeometries` | `TreeGenerator` | Addon not ported yet. |
| TreesGeometry | Addon class | planned | `ThreeGeometries` | `TreesGeometry` | Addon not ported yet. |
| TrefoilKnot | Addon class | planned | `ThreeCurves` | `TrefoilKnot` | Addon not ported yet. |
| TrefoilPolynomialKnot | Addon class | planned | `ThreeCurves` | `TrefoilPolynomialKnot` | Addon not ported yet. |
| Triangle | Core class | ported | `ThreeMath` | `Triangle` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| TubeGeometry | Core class | ported | `ThreeGeometries` | `TubeGeometry` | Ported; Float32 attributes and typed Parameters. |
| TubePainter | Addon class | planned | `ThreeObjects` | `TubePainter` | Addon not ported yet. |
| USDComposer | Addon class | planned | `ThreeLoaders` | `USDComposer` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| USDLoader | Addon class | ported | `ThreeLoaders` | `USDLoader` | ASCII USDA layers and USDZ packages ported; binary USDC layers report a typed LoaderError. |
| USDZExporter | Addon class | ported | `ThreeExporters` | `USDZExporter` | USDA serialization, UsdPreviewSurface materials, embedded textures, cameras, lights, animation, and aligned USDZ packaging ported. |
| Uint16BufferAttribute | Core class | ported | `ThreeCore` | `Uint16BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Uint32BufferAttribute | Core class | ported | `ThreeCore` | `Uint32BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Uint8BufferAttribute | Core class | ported | `ThreeCore` | `Uint8BufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| Uint8ClampedBufferAttribute | Core class | ported | `ThreeCore` | `Uint8ClampedBufferAttribute` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| UltraHDRLoader | Addon class | planned | `ThreeLoaders` | `UltraHDRLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| Uniform | Core class | ported | `ThreeCore` | `Uniform` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| UniformArrayElementNode | Node/TSL | planned | `ThreeNodes` | `UniformArrayElementNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| UniformArrayNode | Node/TSL | planned | `ThreeNodes` | `UniformArrayNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| UniformGroupNode | Node/TSL | ported | `ThreeNodes` | `UniformGroupNode` | Ported in ThreeNodes; UniformGroupNode is covered by the node graph and TSL lowering surface. |
| UniformNode | Node/TSL | ported | `ThreeNodes` | `UniformNode` | Ported in ThreeNodes; UniformNode is covered by the node graph and TSL lowering surface. |
| UniformsGroup | Core class | ported | `ThreeCore` | `UniformsGroup` | Ported; typed storage and closure listeners; see API mapping for value semantics. |
| UnpackFloatNode | Node/TSL | planned | `ThreeNodes` | `UnpackFloatNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| UnrealBloomPass | Addon class | ported | `ThreePostprocessing` | `UnrealBloomPass` | Pass ported in ThreePostprocessing. |
| UserDataNode | Node/TSL | planned | `ThreeNodes` | `UserDataNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| VOXLoader | Addon class | ported | `ThreeLoaders` | `VOXLoader` | Chunks, node scene graphs, greedy meshing, and 3D occupancy textures ported. |
| VRButton | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| VRMLLoader | Addon class | planned | `ThreeLoaders` | `VRMLLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| VTKLoader | Addon class | planned | `ThreeLoaders` | `VTKLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| VXGINode | Addon class | planned | `ThreeNodes` | `VXGINode` | Addon not ported yet. |
| VXGIVolume | Addon class | planned | `ThreeNodes` | `VXGIVolume` | Addon not ported yet. |
| VarNode | Node/TSL | ported | `ThreeNodes` | `VarNode` | Ported in ThreeNodes; VarNode is covered by the node graph and TSL lowering surface. |
| VaryingNode | Node/TSL | ported | `ThreeNodes` | `VaryingNode` | Ported in ThreeNodes; VaryingNode is covered by the node graph and TSL lowering surface. |
| Vector2 | Core class | ported | `ThreeMath` | `Vector2` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Vector3 | Core class | ported | `ThreeMath` | `Vector3` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| Vector4 | Core class | ported | `ThreeMath` | `Vector4` | Ported; Float32 simd value type; target objects become inout arguments where upstream uses them. |
| VectorKeyframeTrack | Core class | ported | `ThreeAnimation` | `VectorKeyframeTrack` | Ported; typed value buffers and @MainActor mutators. |
| VelocityNode | Node/TSL | planned | `ThreeNodes` | `VelocityNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| VertexColorNode | Node/TSL | ported | `ThreeNodes` | `VertexColorNode` | Ported in ThreeNodes; VertexColorNode is covered by the node graph and TSL lowering surface. |
| VertexNormalsHelper | Addon class | planned | `ThreeHelpers` | `VertexNormalsHelper` | Addon not ported yet. |
| VertexTangentsHelper | Addon class | planned | `ThreeHelpers` | `VertexTangentsHelper` | Addon not ported yet. |
| VideoFrameTexture | Core class | ported | `ThreeTextures` | `VideoFrameTexture` | CVPixelBuffer via setFrame(_:) replaces WebCodecs VideoFrame. |
| VideoTexture | Core class | ported | `ThreeTextures` | `VideoTexture` | AVPlayerItemVideoOutput/CVPixelBuffer via VideoFrameSource replace HTMLVideoElement and requestVideoFrameCallback. |
| ViewHelper | Addon class | planned | `ThreeHelpers` | `ViewHelper` | Addon not ported yet. |
| ViewportDepthNode | Node/TSL | planned | `ThreeNodes` | `ViewportDepthNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ViewportDepthTextureNode | Node/TSL | planned | `ThreeNodes` | `ViewportDepthTextureNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ViewportSharedTextureNode | Node/TSL | planned | `ThreeNodes` | `ViewportSharedTextureNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| ViewportTextureNode | Node/TSL | planned | `ThreeNodes` | `ViewportTextureNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| VisibilityBufferDrawingPipeline | Addon class | planned | `ThreeRenderMetal` | `VisibilityBufferDrawingPipeline` | Addon not ported yet. |
| VivianiCurve | Addon class | planned | `ThreeCurves` | `VivianiCurve` | Addon not ported yet. |
| Volume | Addon class | planned | `ThreeObjects` | `Volume` | Addon not ported yet. |
| VolumeNodeMaterial | Node/TSL | planned | `ThreeNodes` | `VolumeNodeMaterial` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| VolumeSlice | Addon class | planned | `ThreeObjects` | `VolumeSlice` | Addon not ported yet. |
| VolumetricLightingModel | Node/TSL | planned | `ThreeNodes` | `VolumetricLightingModel` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| WGSLNodeBuilder | Node/TSL | planned | `ThreeNodes` | `WGSLNodeBuilder` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| WGSLNodeFunction | Node/TSL | planned | `ThreeNodes` | `WGSLNodeFunction` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| WGSLNodeParser | Node/TSL | planned | `ThreeNodes` | `WGSLNodeParser` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| Water | Addon class | planned | `ThreeObjects` | `Water` | Addon not ported yet. |
| WaterMesh | Addon class | planned | `ThreeObjects` | `WaterMesh` | Addon not ported yet. |
| WebGL | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| WebGL3DRenderTarget | Core class | partial | `ThreeCore` | `RenderTarget3D` | RenderTarget3D descriptor is ported and tested; MetalRenderTarget has no 3D attachment yet. |
| WebGLArrayRenderTarget | Core class | planned | `ThreeCore` | `RenderTarget` | Array render target descriptor and GPU attachments are not ported. |
| WebGLCubeRenderTarget | Core class | partial | `ThreeRenderMetal` | `MetalCubeRenderTarget` | Cube target GPU attachments are represented by MetalCubeRenderTarget; the WebGLCubeRenderTarget class itself is not exposed. |
| WebGLNodesHandler | Addon class | planned | `ThreeNodes` | `WebGLNodesHandler` | Node/TSL addon; not ported yet. |
| WebGLRenderTarget | Core class | partial | `ThreeCore / ThreeRenderMetal` | `RenderTarget / MetalRenderTarget` | Descriptor and 2D color/depth target ported; MSAA, stencil, cube/3D/array attachments, partial reads, and mip-level/face selection are deferred. |
| WebGLRenderer | Core class | partial | `ThreeRenderMetal` | `MetalRenderer` | Metal-only renderer; scene slice renders single-material and instanced/batched meshes, lines, points, sprites, lights, directional/spot/point shadows, PMREM environments, tone mapping, MSAA render targets, and built-in material feature maps. Multi-material groups, skinning, morph targets, stencil, and browser WebGL APIs remain deferred or mapped to MetalCanvas. |
| WebGLTimestampQueryPool | Renderer internal | planned | `ThreeRenderMetal` | `WebGLTimestampQueryPool` | GPU timestamp queries are not ported yet. |
| WebGPU | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| WebGPURenderer | Renderer internal | planned | `ThreeNodes` | `NodeMetalRenderer` | Planned node/WebGPU renderer; WebGLRenderer typealias exists for migration only. |
| WebGPUTimestampQueryPool | Renderer internal | planned | `ThreeRenderMetal` | `WebGPUTimestampQueryPool` | GPU timestamp queries are not ported yet. |
| WebXRDepthSensing | Core class | not applicable | — | — | WebXR depth sensing is a browser API; not applicable to the Metal port. |
| WebXRManager | Core class | not applicable | — | — | WebXR is a browser API; visionOS ARKit integration is future work. |
| Wireframe | Addon class | planned | `ThreeObjects` | `Wireframe` | Addon not ported yet. |
| WireframeGeometry | Core class | ported | `ThreeGeometries` | `WireframeGeometry` | Ported; Float32 attributes and typed Parameters. |
| WireframeGeometry2 | Addon class | planned | `ThreeGeometries` | `WireframeGeometry2` | Addon not ported yet. |
| WoodNodeMaterial | Addon class | planned | `ThreeNodes` | `WoodNodeMaterial` | Addon not ported yet. |
| WorkerPool | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| WorkgroupInfoElementNode | Node/TSL | planned | `ThreeNodes` | `WorkgroupInfoElementNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| WorkgroupInfoNode | Node/TSL | planned | `ThreeNodes` | `WorkgroupInfoNode` | Node/TSL class is not ported yet; planned for ThreeNodes. |
| XRButton | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XRControllerModel | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XRControllerModelFactory | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XREstimatedLight | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XRHandMeshModel | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XRHandModel | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XRHandModelFactory | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XRHandPrimitiveModel | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XRManager | Renderer internal | not applicable | — | — | WebXR manager is a browser API; not applicable. |
| XRPlanes | Addon class | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| XYZLoader | Addon class | planned | `ThreeLoaders` | `XYZLoader` | Addon loader not ported yet; planned for ThreeLoaders with native decoding. |
| global | Manual | partial | `Multiple modules` | `compatibility constants` | Typed enums plus top-level compatibility constants cover math, material, texture, and shadow constants; WebGL DOM/GPU-only globals are absent. |
| index | Manual | not applicable | — | — | Empty docs index page with no API surface. |
| module-ACESFilmicToneMappingShader | Addon module | planned | `ThreePostprocessing` | `ACESFilmicToneMappingShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-AfterimageShader | Addon module | ported | `ThreePostprocessing` | `AfterimageShader` | Shader definition ported in ThreePostprocessing. |
| module-BasicShader | Addon module | planned | `ThreePostprocessing` | `BasicShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-Bayer | Addon module | planned | `ThreeNodes` | `Bayer` | Node/TSL addon module; not ported. |
| module-BleachBypassShader | Addon module | planned | `ThreePostprocessing` | `BleachBypassShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-BlendShader | Addon module | planned | `ThreePostprocessing` | `BlendShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-BokehShader | Addon module | ported | `ThreePostprocessing` | `BokehShader` | Shader definition ported in ThreePostprocessing. |
| module-BokehShader2 | Addon module | planned | `ThreePostprocessing` | `BokehShader2` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-BrightnessContrastShader | Addon module | planned | `ThreePostprocessing` | `BrightnessContrastShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-BufferGeometryUtils | Addon module | planned | `ThreeGeometries` | `BufferGeometryUtils` | Example utility module addon; not ported yet. |
| module-CSMShader | Addon module | planned | `ThreeRenderMetal` | `CSMShader` | Example module addon; not ported yet. |
| module-CameraUtils | Addon module | planned | `ThreeObjects` | `CameraUtils` | Example utility module addon; not ported yet. |
| module-ColorCorrectionShader | Addon module | ported | `ThreePostprocessing` | `ColorCorrectionShader` | Shader definition ported in ThreePostprocessing. |
| module-ColorSpaces | Addon module | ported | `ThreeMath` | `ColorSpace` | Display P3, linear Display P3, linear Rec.2020, and extended sRGB color-space constants and definitions. |
| module-ColorUtils | Addon module | ported | `ThreeMath` | `ColorUtils` | Kelvin color-temperature `setKelvin` helper using Tanner Helland's approximation with sRGB conversion. |
| module-ColorifyShader | Addon module | planned | `ThreePostprocessing` | `ColorifyShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-ConvolutionShader | Addon module | ported | `ThreePostprocessing` | `ConvolutionShader` | Shader definition ported in ThreePostprocessing. |
| module-CopyShader | Addon module | ported | `ThreePostprocessing` | `CopyShader` | GLSL copy shader fits the supported transpiler subset. |
| module-DOFMipMapShader | Addon module | planned | `ThreePostprocessing` | `DOFMipMapShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-DepthLimitedBlurShader | Addon module | planned | `ThreePostprocessing` | `DepthLimitedBlurShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-DigitalGlitch | Addon module | planned | `ThreePostprocessing` | `DigitalGlitch` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-DotScreenShader | Addon module | ported | `ThreePostprocessing` | `DotScreenShader` | Shader definition ported in ThreePostprocessing. |
| module-ExposureShader | Addon module | planned | `ThreePostprocessing` | `ExposureShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-FXAAShader | Addon module | ported | `ThreePostprocessing` | `FXAAShader` | Shader definition ported in ThreePostprocessing. |
| module-FilmShader | Addon module | ported | `ThreePostprocessing` | `FilmShader` | Shader definition ported in ThreePostprocessing. |
| module-FocusShader | Addon module | planned | `ThreePostprocessing` | `FocusShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-FreiChenShader | Addon module | planned | `ThreePostprocessing` | `FreiChenShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-GTAOShader | Addon module | planned | `ThreePostprocessing` | `GTAOShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-GammaCorrectionShader | Addon module | ported | `ThreePostprocessing` | `GammaCorrectionShader` | Shader definition ported in ThreePostprocessing. |
| module-GeometryCompressionUtils | Addon module | planned | `ThreeGeometries` | `GeometryCompressionUtils` | Example utility module addon; not ported yet. |
| module-GeometryUtils | Addon module | planned | `ThreeGeometries` | `GeometryUtils` | Example utility module addon; not ported yet. |
| module-GroundedSkybox | Addon module | planned | `ThreeNodes` | `GroundedSkybox` | Node/TSL addon module; not ported. |
| module-HalftoneShader | Addon module | ported | `ThreePostprocessing` | `HalftoneShader` | Shader definition ported in ThreePostprocessing. |
| module-HorizontalBlurShader | Addon module | planned | `ThreePostprocessing` | `HorizontalBlurShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-HorizontalTiltShiftShader | Addon module | ported | `ThreePostprocessing` | `HorizontalTiltShiftShader` | Shader definition ported in ThreePostprocessing. |
| module-HueSaturationShader | Addon module | planned | `ThreePostprocessing` | `HueSaturationShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-Interpolations | Module | ported | `ThreeCurves` | `Interpolations` | Static spline and Bezier interpolation helpers. |
| module-KaleidoShader | Addon module | planned | `ThreePostprocessing` | `KaleidoShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-LuminosityHighPassShader | Addon module | ported | `ThreePostprocessing` | `LuminosityHighPassShader` | Shader definition ported in ThreePostprocessing. |
| module-LuminosityShader | Addon module | planned | `ThreePostprocessing` | `LuminosityShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-MeshletGeometryUtils | Addon module | planned | `ThreeGeometries` | `MeshletGeometryUtils` | Example utility module addon; not ported yet. |
| module-MirrorShader | Addon module | planned | `ThreePostprocessing` | `MirrorShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-NURBSUtils | Addon module | planned | `ThreeCurves` | `NURBSUtils` | Example module addon; not ported yet. |
| module-NormalMapShader | Addon module | planned | `ThreePostprocessing` | `NormalMapShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-OutputShader | Addon module | ported | `ThreePostprocessing` | `OutputShader` | Shader definition ported in ThreePostprocessing. |
| module-ParametricFunctions | Addon module | planned | `ThreeGeometries` | `ParametricFunctions` | Example module addon; not ported yet. |
| module-PoissonDenoiseShader | Addon module | planned | `ThreePostprocessing` | `PoissonDenoiseShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-RGBShiftShader | Addon module | ported | `ThreePostprocessing` | `RGBShiftShader` | Shader definition ported in ThreePostprocessing. |
| module-Raymarching | Addon module | planned | `ThreeNodes` | `Raymarching` | Node/TSL addon module; not ported. |
| module-SAOShader | Addon module | planned | `ThreePostprocessing` | `SAOShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-SMAAShader | Addon module | planned | `ThreePostprocessing` | `SMAAShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-SSAOShader | Addon module | planned | `ThreePostprocessing` | `SSAOShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-SSRShader | Addon module | planned | `ThreePostprocessing` | `SSRShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-SceneUtils | Addon module | planned | `ThreeObjects` | `SceneUtils` | Example utility module addon; not ported yet. |
| module-SepiaShader | Addon module | planned | `ThreePostprocessing` | `SepiaShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-SkeletonUtils | Addon module | planned | `ThreeObjects` | `SkeletonUtils` | Example utility module addon; not ported yet. |
| module-SobelOperatorShader | Addon module | ported | `ThreePostprocessing` | `SobelOperatorShader` | Shader definition ported in ThreePostprocessing. |
| module-SoftParticles | Addon module | planned | `ThreeNodes` | `SoftParticles` | Node/TSL addon module; not ported. |
| module-SortUtils | Addon module | planned | `ThreeCore` | `SortUtils` | Example utility module addon; not ported yet. |
| module-SubsurfaceScatteringShader | Addon module | planned | `ThreePostprocessing` | `SubsurfaceScatteringShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-Text2D | Addon module | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| module-TriangleBlurShader | Addon module | planned | `ThreePostprocessing` | `TriangleBlurShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-UVsDebug | Addon module | planned | `ThreeGeometries` | `UVsDebug` | Example utility module addon; not ported yet. |
| module-UniformsUtils | Module | planned | `ThreeMaterials` | `UniformsUtils` | GLSL uniform clone/merge helpers are replaced by private ShaderMaterial copy logic; not exposed as a utility module. |
| module-UnpackDepthRGBAShader | Addon module | planned | `ThreePostprocessing` | `UnpackDepthRGBAShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-VelocityShader | Addon module | planned | `ThreePostprocessing` | `VelocityShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-VerticalBlurShader | Addon module | planned | `ThreePostprocessing` | `VerticalBlurShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-VerticalTiltShiftShader | Addon module | ported | `ThreePostprocessing` | `VerticalTiltShiftShader` | Shader definition ported in ThreePostprocessing. |
| module-VignetteShader | Addon module | ported | `ThreePostprocessing` | `VignetteShader` | Shader definition ported in ThreePostprocessing. |
| module-VolumeShader | Addon module | planned | `ThreePostprocessing` | `VolumeShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-VoronoiNoise | Addon module | planned | `ThreeNodes` | `VoronoiNoise` | Node/TSL addon module; not ported. |
| module-WaterRefractionShader | Addon module | planned | `ThreePostprocessing` | `WaterRefractionShader` | GLSL shader addon; not ported; ThreeShaderTranspiler supports only a small subset. |
| module-WebGLTextureUtils | Addon module | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |
| module-WebGPUTextureUtils | Addon module | not applicable | — | — | Browser/DOM/WebXR or external-dependency addon; not part of the Swift port. |