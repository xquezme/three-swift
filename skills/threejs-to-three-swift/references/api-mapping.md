# API mapping — Three.js → ThreeSwift

Status values: `done` = ported and tested, `in progress` = foundation shipped with remaining API pending, `planned` = API reserved, not yet shipped.

| Three.js () | ThreeSwift | Module | Status | Notes |
|---|---|---|---|---|
| `THREE.MathUtils` | `MathUtils` | `ThreeMath` | done | Static utility functions; `DEG2RAD`, `RAD2DEG`, seeded random, normalization helpers via `TypedArrayKind`, proper Euler via `ProperEulerOrder` |
| `THREE.Vector2` | `Vector2` | `ThreeMath` | done | Float32 `SIMD2<Float>` struct; mutations return `Self` |
| `THREE.Vector3` | `Vector3` | `ThreeMath` | done | Float32 `SIMD3<Float>` storage; mutation returns `Self`; camera projection via `CameraMatrixSource` |
| `THREE.Vector4` | `Vector4` | `ThreeMath` | done | Float32 `SIMD4<Float>` storage; `copy(_:)` accepts `Vector3` or `Vector4` |
| `THREE.Euler` | `Euler` | `ThreeMath` | done | Radians; `EulerOrder.xyz` default; change callbacks omitted for main-actor safety |
| `THREE.Quaternion` | `Quaternion` | `ThreeMath` | done | `simd_quatf` storage; flat array helpers; change callbacks omitted for main-actor safety |
| `THREE.Matrix2` | `Matrix2` | `ThreeMath` | done | Present math folder; column-major `elements` |
| `THREE.Matrix3` | `Matrix3` | `ThreeMath` | done | Column-major `elements` over `simd_float3x3`; deprecated `scale`/`rotate`/`translate` retained |
| `THREE.Matrix4` | `Matrix4` | `ThreeMath` | done | `simd_float4x4` storage, column-major; projection builders take `CoordinateSystem` |
| `THREE.Color` | `Color` | `ThreeMath` | done | Color-management aware; `Color.NAMES`; `getHSL`/`getRGB` use inout value targets |
| `THREE.ColorManagement` | `ColorManagement` | `ThreeMath` | done | Thread-safe global state; color-space definitions and conversions |
| `ColorConverter` (`examples/jsm/math/ColorConverter.js`) | `ColorConverter`, `ColorConverter.HSV` | `ThreeMath` | done | `setHSV`/`getHSV` with hue wrapping, clamping, achromatic handling, and linear working color space conversion |
| `ColorSpaces` (`examples/jsm/math/ColorSpaces.js`) | `DisplayP3ColorSpace`, `LinearDisplayP3ColorSpace`, `LinearRec2020ColorSpace`, `ExtendedSRGBColorSpace`, and `*Impl` definitions | `ThreeMath` | done | Display P3, linear Display P3, linear Rec.2020, and extended sRGB definitions with primaries, transfer, conversion matrices, luminance coefficients, and output configs |
| `ColorUtils` (`examples/jsm/utils/ColorUtils.js`) | `ColorUtils` | `ThreeMath` | done | `setKelvin` Tanner Helland color-temperature helper clamped to 1000–40000 K and converted from sRGB |
| `src/utils.js` | `arrayMin`, `arrayMax`, `getTypedArray`, `setConsoleFunction`, `getConsoleFunction`, `log`, `warn`, `error`, `warnOnce`, `ConsoleFunction` | `ThreeCore` / `ThreeTextures` | done | Numeric array helpers, typed-array lookup, custom console routing with `warnOnce` deduplication, and canvas element creation via `createCanvasElement` |
| Color-space definitions | `ColorSpaceDefinition` | `ThreeMath` | done | Nested `WorkingColorSpaceConfig` and `OutputColorSpaceConfig` structs |
| `THREE.SRGBColorSpace`, `LinearSRGBColorSpace`, `NoColorSpace` | `ColorSpace` | `ThreeMath` | done | Enum with raw string values and top-level compatibility constants |
| `THREE.LinearTransfer`, `THREE.SRGBTransfer` | `ColorTransfer` | `ThreeMath` | done | Enum with top-level compatibility constants |
| `Euler.order` strings | `EulerOrder` | `ThreeMath` | done | Raw values match Three.js order strings |
| `THREE.WebGLCoordinateSystem`, `WebGPUCoordinateSystem` | `CoordinateSystem` | `ThreeMath` | done | Enum plus top-level compatibility constants |
| `THREE.Spherical` | `Spherical` | `ThreeMath` | done | Supporting struct for `Vector3.setFromSpherical` |
| `THREE.Cylindrical` | `Cylindrical` | `ThreeMath` | done | Supporting struct for `Vector3.setFromCylindrical` |
| `BufferAttribute` input | `BufferAttributeReadable` | `ThreeMath` | done | Protocol keeps math independent; includes `count`; `ThreeCore.BufferAttribute` conforms |
| `Camera` matrices input | `CameraMatrixSource` | `ThreeMath` | done | Protocol used by `Vector3.project`/`unproject` and `FrustumArray`; includes coordinate system and reversed depth; `ThreeObjects.Camera` conforms |
| `THREE.Box2` | `Box2` | `ThreeMath` | done | Float32 value type; target arguments are `inout` |
| `THREE.Line3` | `Line3` | `ThreeMath` | done | Float32 value type; target arguments are `inout` |
| `THREE.Box3` | `Box3` | `ThreeMath` | done | Float32 value type; object bounds via `Object3DBoundsSource`; JSON via nested `Box3.JSON` |
| `THREE.Sphere` | `Sphere` | `ThreeMath` | done | Float32 value type; JSON via nested `Sphere.JSON` |
| `THREE.Ray` | `Ray` | `ThreeMath` | done | Float32 value type; intersection helpers write to `inout` targets |
| `THREE.Plane` | `Plane` | `ThreeMath` | done | Float32 value type; JSON via nested `Plane.JSON` |
| `THREE.Frustum` | `Frustum` | `ThreeMath` | done | Six `Plane` value array; objects and sprites via source protocols |
| `THREE.FrustumArray` | `FrustumArray` | `ThreeMath` | done | Reuses a frustum pool; array cameras via `ArrayCameraSource` |
| `THREE.Triangle` | `Triangle` | `ThreeMath` | done | Static helpers and `inout` target vectors |
| `THREE.SphericalHarmonics3` | `SphericalHarmonics3` | `ThreeMath` | done | Nine `Vector3` coefficients; flat array helpers |
| `THREE.DataUtils` | `DataUtils` | `ThreeMath` | done | Half-float conversions return `UInt16` bit patterns and accept `UInt16` |
| `THREE.Interpolant` | `Interpolant` | `ThreeMath` | done | Protocol with default seek/caching behavior; concrete interpolants are structs |
| `THREE.CubicInterpolant` | `CubicInterpolant` | `ThreeMath` | done | Hermite cubic spline with ending modes |
| `THREE.DiscreteInterpolant` | `DiscreteInterpolant` | `ThreeMath` | done | Holds the preceding sample value |
| `THREE.LinearInterpolant` | `LinearInterpolant` | `ThreeMath` | done | Linearly blends neighboring samples |
| `THREE.QuaternionLinearInterpolant` | `QuaternionLinearInterpolant` | `ThreeMath` | done | SLERP through `Quaternion.slerpFlat` |
| `THREE.ZeroCurvatureEnding`, `ZeroSlopeEnding`, `WrapAroundEnding` | `InterpolantEnding` | `ThreeMath` | done | Enum raw values match Three.js plus top-level compatibility constants |
| Interpolant settings object | `InterpolantSettings` | `ThreeMath` | done | `endingStart` and `endingEnd` |
| `Object3D` bounds input | `Object3DBoundsSource` | `ThreeMath` | done | Protocol used by `Box3` and `Frustum`; `Object3D` conforms through bounds-prefixed hooks (`boundsChildren`, `boundsBoundingBox`, `boundsPositionAttribute`) | 
| `Sprite` frustum input | `SpriteFrustumSource` | `ThreeMath` | done | Protocol used by `Frustum`; `Sprite` conforms |
| `ArrayCamera` input | `ArrayCameraSource` | `ThreeMath` | done | Protocol used by `FrustumArray`; requirement is `cameraSources`; `ArrayCamera` conforms |
| `THREE.EventDispatcher` | `EventDispatcher` | `ThreeCore` | done | Closure listeners return `EventListener` tokens; `Event` carries typed subscript access and `target` |
| `THREE.Object3D` | `Object3D` | `ThreeCore` | done | `@MainActor` class; transforms, hierarchy, layers, events, render callbacks, `raycast` override hook |
| `THREE.Scene` | `Scene` | `ThreeObjects` | done | `background: (any SceneBackground)?`, `fog: (any SceneFog)?`, environment, rotations, `autoUpdate`, typed JSON values |
| `THREE.Group` | `Group` | `ThreeObjects` | done | `@ThreeFlag("isGroup")` |
| `THREE.Mesh` | `Mesh` | `ThreeObjects` | done | `@ThreeFlag("isMesh")`; `materialArray` represents material arrays; morph targets, bounds hooks, raycast |
| `THREE.Points` | `Points` | `ThreeObjects` | done | `@ThreeFlag("isPoints")`; `materialArray`; points raycast threshold |
| `THREE.Line` | `Line` | `ThreeObjects` | done | `@ThreeFlag("isLine")`; `materialArray`; line distances and segment raycast |
| `THREE.LineSegments` | `LineSegments` | `ThreeObjects` | done | `@ThreeFlag("isLineSegments")`; pair drawing and distances |
| `THREE.LineLoop` | `LineLoop` | `ThreeObjects` | done | `@ThreeFlag("isLineLoop")`; closes loop during raycast |
| `THREE.Sprite` | `Sprite` | `ThreeObjects` | done | `@ThreeFlag("isSprite")`; shared billboard geometry, center, camera-dependent raycast |
| `THREE.LOD` | `LOD` | `ThreeObjects` | done | Levels with hysteresis, visibility update, clone/copy, JSON |
| `THREE.Bone` | `Bone` | `ThreeObjects` | done | `@ThreeFlag("isBone")` |
| `THREE.Skeleton` | `Skeleton` | `ThreeObjects` | done | Bone matrices, inverses, pose, update, bone texture, JSON |
| `THREE.SkinnedMesh` | `SkinnedMesh` | `ThreeObjects` | done | Binding, bone transforms, skin weight normalization, skinned bounds and raycast |
| `THREE.InstancedMesh` | `InstancedMesh` | `ThreeObjects` | done | Matrices, colors, morph texture, bounds, raycast, dispose; Metal renderer instanced draw path with cached per-instance matrix/color buffers, count-limited draws, union-bounds culling, and instanced shadow casters; `ShaderMaterial`, morph targets, and skinning deferred for instanced draws |
| `THREE.ClippingGroup` | `ClippingGroup` | `ThreeObjects` | done | `@ThreeFlag("isClippingGroup")`; clipping plane properties |
| `THREE.BatchedMesh` | `BatchedMesh` | `ThreeObjects` | done | `@ThreeFlag("isBatchedMesh")`; pooled vertex/index buffers (16/32-bit index switch), geometry add/replace/delete/optimize, instance add/delete/count resizing, matrices, RGB/RGBA colors, visibility, geometry reassignment, geometry ranges, per-geometry/instance bounds, raycast with `batchId`, custom sort, multi-draw and merged draw range computation, copy/clone, JSON round-trip, dispose; typed `BatchedMeshError` failures; Metal renderer draws active ranged instances from pooled buffers with per-instance transforms/colors, visibility/culling/sorting, transparent sorting, and shadow casting, issuing one draw per multi-draw range rather than hardware indirect commands; material arrays, wireframe, and `ShaderMaterial` deferred |
| `BatchedMesh` errors | `BatchedMeshError` | `ThreeObjects` | done | Typed `LocalizedError` matching Three.js `THREE.BatchedMesh` messages for capacity, geometry consistency, reserved space, identifier validation, and resize failures |
| `THREE.Camera` | `Camera` | `ThreeObjects` | done | `@ThreeFlag("isCamera")`; matrices, coordinate system, reversed depth, scale-free view matrix |
| `THREE.PerspectiveCamera` | `PerspectiveCamera` | `ThreeObjects` | done | Field of view, zoom, film gauge, focus, view offset, projection update, raycast conformance |
| `THREE.OrthographicCamera` | `OrthographicCamera` | `ThreeObjects` | done | Frustum planes, zoom, view offset, projection update, raycast conformance |
| `THREE.ArrayCamera` | `ArrayCamera` | `ThreeObjects` | done | `cameras`/`subCameras`, multiview flag, `ArrayCameraSource` conformance |
| `THREE.CubeCamera` | `CubeCamera` | `ThreeObjects` | done | Six face cameras, coordinate-system orientation, `onRender` hook in place of renderer update |
| `THREE.StereoCamera` | `StereoCamera` | `ThreeObjects` | done | Left/right eye cameras, cached off-axis projections |
| Camera view offset | `CameraView` | `ThreeObjects` | done | Sendable value type backing `view` on perspective and orthographic cameras |
| Scene background values | `SceneBackground` | `ThreeObjects` | done | Protocol conformed by `Color` and `Texture` |
| Scene fog values | `SceneFog` | `ThreeObjects` | done | Protocol conformed by `Fog` and `FogExp2` |
| `THREE.Fog` | `Fog` | `ThreeObjects` | done | `@ThreeFlag("isFog")`; linear fog with clone/JSON |
| `THREE.FogExp2` | `FogExp2` | `ThreeObjects` | done | `@ThreeFlag("isFogExp2")`; density, clone/JSON |
| `THREE.Light` | `Light` | `ThreeObjects` | done | `@ThreeFlag("isLight")`; color/intensity, copy/JSON |
| `THREE.AmbientLight` | `AmbientLight` | `ThreeObjects` | done | `@ThreeFlag("isAmbientLight")` |
| `THREE.DirectionalLight` | `DirectionalLight` | `ThreeObjects` | done | `@ThreeFlag("isDirectionalLight")`; target, shadow, dispose |
| `THREE.HemisphereLight` | `HemisphereLight` | `ThreeObjects` | done | `@ThreeFlag("isHemisphereLight")`; sky/ground colors |
| `THREE.PointLight` | `PointLight` | `ThreeObjects` | done | `@ThreeFlag("isPointLight")`; distance, decay, power, shadow |
| `THREE.RectAreaLight` | `RectAreaLight` | `ThreeObjects` | done | `@ThreeFlag("isRectAreaLight")`; width, height, power |
| `THREE.SpotLight` | `SpotLight` | `ThreeObjects` | done | `@ThreeFlag("isSpotLight")`; cone, penumbra, decay, map, target, shadow |
| `THREE.LightProbe` | `LightProbe` | `ThreeObjects` | done | `@ThreeFlag("isLightProbe")`; spherical harmonics payload |
| `THREE.LightShadow` | `LightShadow` | `ThreeObjects` | done | Camera, bias, map size, matrices, frustum, dispose, copy/clone, JSON |
| `THREE.DirectionalLightShadow` | `DirectionalLightShadow` | `ThreeObjects` | done | Orthographic shadow camera defaults |
| `THREE.PointLightShadow` | `PointLightShadow` | `ThreeObjects` | done | Perspective 90-degree shadow camera defaults |
| `THREE.SpotLightShadow` | `SpotLightShadow` | `ThreeObjects` | done | Focus, aspect, projection updates from spotlight cone |
| Bind modes | `BindMode` | `ThreeObjects` | done | Enum with `AttachedBindMode` and `DetachedBindMode` compatibility constants |
| `THREE.ArrowHelper` | `ArrowHelper` | `ThreeHelpers` | done | Line and cone children, shared geometries, `setDirection`, `setLength`, `setColor`, `copy`, `dispose` |
| `THREE.AxesHelper` | `AxesHelper` | `ThreeHelpers` | done | Line segments with vertex colors, `setColors`, `dispose` |
| `THREE.Box3Helper` | `Box3Helper` | `ThreeHelpers` | done | Visualizes a `Box3` value copy through `updateMatrixWorld`, `dispose` |
| `THREE.BoxHelper` | `BoxHelper` | `ThreeHelpers` | done | World bounds helper with `update()`, `setFromObject(_:)`, `copy`, `dispose` |
| `THREE.CameraHelper` | `CameraHelper` | `ThreeHelpers` | done | Frustum line segments, `pointMap`, `setColors`, `update()` for projection and coordinate-system changes, `dispose` |
| `THREE.DirectionalLightHelper` | `DirectionalLightHelper` | `ThreeHelpers` | done | Light plane and target line, optional color, `update()`, `dispose` |
| `THREE.GridHelper` | `GridHelper` | `ThreeHelpers` | done | Vertex-colored grid line segments with center line coloring, `dispose` |
| `THREE.HemisphereLightHelper` | `HemisphereLightHelper` | `ThreeHelpers` | done | Wireframe octahedron mesh with sky and ground vertex colors, `update()`, `dispose` |
| `THREE.PlaneHelper` | `PlaneHelper` | `ThreeHelpers` | done | Line outline and translucent plane mesh driven by a `Plane` value, `updateMatrixWorld`, `dispose` |
| `THREE.PointLightHelper` | `PointLightHelper` | `ThreeHelpers` | done | Wireframe sphere mesh following the light position, optional color, `update()`, `dispose` |
| `THREE.PolarGridHelper` | `PolarGridHelper` | `ThreeHelpers` | done | Sector and ring line segments with alternating colors, `dispose` |
| `THREE.SkeletonHelper` | `SkeletonHelper` | `ThreeHelpers` | done | Bone hierarchy line segments, `bones`, `setColors`, `updateMatrixWorld`, `dispose` |
| `THREE.SpotLightHelper` | `SpotLightHelper` | `ThreeHelpers` | done | Cone line segments from distance and angle, optional color, `update()`, `dispose` |
| `THREE.BoxGeometry` | `BoxGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, groups per face, `isBoxGeometry` |
| `THREE.BufferGeometry` | `BufferGeometry` | `ThreeGeometries` | done | Attributes via `any GeometryAttribute`, groups, draw range, bounds, normals, tangents, non-indexed conversion, JSON, dispose events, raycast helper |
| `THREE.BufferAttribute` | `BufferAttribute` | `ThreeCore` | done | `TypedArray` storage with float32/uint8/uint16/uint32 and sibling kinds; typed subclasses included |
| `THREE.Material` | `Material` | `ThreeMaterials` | done | Base material properties including typed `clippingPlanes: [Plane]?`, needsUpdate/version, `onBeforeCompile` with `ShaderSource`, `customProgramCacheKey`, `onBuild`, dispose event, copy/clone, JSON round-trip |
| `THREE.MeshBasicMaterial` | `MeshBasicMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct with all constructor keys |
| `THREE.MeshDepthMaterial` | `MeshDepthMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; depth packing enum |
| `THREE.MeshDistanceMaterial` | `MeshDistanceMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshLambertMaterial` | `MeshLambertMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshMatcapMaterial` | `MeshMatcapMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; `MATCAP` define |
| `THREE.MeshNormalMaterial` | `MeshNormalMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshPhongMaterial` | `MeshPhongMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshStandardMaterial` | `MeshStandardMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct with all constructor keys; `STANDARD` define |
| `THREE.MeshPhysicalMaterial` | `MeshPhysicalMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; clearcoat, transmission, sheen, iridescence, dispersion, retroreflectivity, `reflectivity`/`ior` coupling |
| `THREE.MeshToonMaterial` | `MeshToonMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; `TOON` define |
| `THREE.PointsMaterial` | `PointsMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.LineBasicMaterial` | `LineBasicMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.LineDashedMaterial` | `LineDashedMaterial` | `ThreeMaterials` | done | Extends `LineBasicMaterial`; dash, gap, and scale parameters |
| `THREE.SpriteMaterial` | `SpriteMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; transparent by default |
| `THREE.ShadowMaterial` | `ShadowMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; transparent by default |
| `THREE.ShaderMaterial` | `ShaderMaterial` | `ThreeMaterials` | done | Uniform dictionary over `ThreeCore.Uniform`, clone/JSON uniform serialization, `Extensions`, GLSL version enum; rendered in `MetalRenderer` for `Mesh` objects through `ThreeShaderTranspiler` with built-in declarations, MSL-aligned uniform packing, and `sampler2D` texture bindings; transpiler coverage includes user functions, loops, arrays, structs, `const`, full GLSL value types, conditionals, built-ins, and top-level `in`/`out` syntax |
| `THREE.RawShaderMaterial` | `RawShaderMaterial` | `ThreeMaterials` | done | Extends `ShaderMaterial`; rendered in `MetalRenderer` with verbatim GLSL source through `ThreeShaderTranspiler` (explicit uniform/attribute declarations required), using the same expanded GLSL coverage |
| Custom shader GLSL translation | `ShaderTranspiler`, `TranspiledShader`, `ShaderValueType`, `ShaderUniform`, `ShaderAttribute`, `ShaderVarying`, `ShaderSampler` | `ThreeShaderTranspiler` | done | Pure-Swift GLSL ES 3.00 translator with preprocessing, functions, loops, arrays, structs, `const`, full scalar/vector/matrix types, swizzle and index lvalues, compound assignments, built-in math/texture/derivative functions, GLSL ES 3.00 top-level `in`/`out`, source-located diagnostics, and extended metadata including array counts |
| Material class registry | `Materials` | `ThreeMaterials` | done | Creates built-in materials by Three.js type name |
| `THREE.FrontSide`, `BackSide`, `DoubleSide` | `Side` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.NoBlending` … `MaterialBlending` | `Blending` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.AddEquation` … `MaxEquation` | `BlendEquation` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.ZeroFactor` … `OneMinusConstantAlphaFactor` | `BlendFactor` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.NeverDepth` … `NotEqualDepth` | `DepthFunc` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.MultiplyOperation`, `MixOperation`, `AddOperation` | `CombineOperation` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.BasicDepthPacking` … `RGDepthPacking` | `DepthPacking` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.TangentSpaceNormalMap`, `ObjectSpaceNormalMap` | `NormalMapType` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.NeverStencilFunc` … `AlwaysStencilFunc` | `StencilFunc` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.ZeroStencilOp` … `InvertStencilOp` | `StencilOp` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `Material.precision` strings | `Precision` | `ThreeMaterials` | done | String-backed enum with literal support |
| `THREE.GLSL1`, `GLSL3` | `GLSLVersion` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| Color values in material parameters | `MaterialColorConvertible` | `ThreeMaterials` | done | Accepts `Color`, hex integers, and CSS strings |
| `onBeforeCompile` shader object | `ShaderSource` | `ThreeMaterials` | done | Sendable value type with vertex/fragment source and defines |
| `THREE.MeshBasicMaterial` (raw MSL escape hatch) | `MetalShaderMaterial` | `ThreeRenderMetal` | planned | Native Metal Shading Language material |
| `THREE.Texture` | `Texture` | `ThreeTextures` | done | Full property set, UV matrix update, `transformUv`, copy/clone, update ranges, `needsUpdate`/`needsPMREMUpdate` versions, dispose events, native `ImageSource` |
| `THREE.TextureSource` | `TextureSource` | `ThreeTextures` | done | Shared image source, dimensions, `dataReady`, `version`, `needsUpdate` |
| `THREE.ImageUtils` | `ImageUtils` | `ThreeTextures` | done | `getDataURL` for `CGImage`, `ImageSource`, and canvas snapshots through ImageIO; `sRGBToLinear` for CoreGraphics, byte data, and typed-array sources |
| `THREE.TextureUtils` | `TextureUtils` | `ThreeTextures` | done | `contain`, `cover`, `fill`, and `getByteLength` for uncompressed and PVRTC formats, plus top-level utility functions |
| TextureUtils errors | `TextureUtilsError` | `ThreeTextures` | done | Typed unknown-type and unsupported-format byte-length errors |
| `THREE.DataTexture` | `DataTexture` | `ThreeTextures` | done | `TypedArray` or raw `Data` constructor; nearest filters, no mipmaps, unpack alignment 1 |
| `THREE.DataArrayTexture` | `DataArrayTexture` | `ThreeTextures` | done | `wrapR`, `layerUpdates`, `addLayerUpdate`, `clearLayerUpdates` |
| `THREE.Data3DTexture` | `Data3DTexture` | `ThreeTextures` | done | `wrapR`, depth image source |
| `THREE.CubeTexture` | `CubeTexture` | `ThreeTextures` | done | Six-face image list, `images` alias, `flipY = false` |
| `THREE.DepthTexture` | `DepthTexture` | `ThreeTextures` | done | Depth/stencil formats, `compareFunction`, copy creates a fresh source |
| `THREE.CubeDepthTexture` | `CubeDepthTexture` | `ThreeTextures` | done | Six face descriptors, `isCubeDepthTexture` and `isCubeTexture` |
| `THREE.CompressedTexture` | `CompressedTexture` | `ThreeTextures` | done | Dimension image source, `TextureMipmap` list, no mipmap generation |
| `THREE.CompressedArrayTexture` | `CompressedArrayTexture` | `ThreeTextures` | done | `wrapR`, `layerUpdates`, depth image dimensions |
| `THREE.CompressedCubeTexture` | `CompressedCubeTexture` | `ThreeTextures` | done | Face `CompressedTexture` list stored as `ImageSource.compressedCube` |
| `THREE.CanvasTexture` | `CanvasTexture` | `ThreeTextures` | done | `Canvas2D` backend, immediate `needsUpdate` |
| `THREE.VideoTexture` | `VideoTexture` | `ThreeTextures` | done | `VideoFrameSource` over `AVPlayerItemVideoOutput`/`CVPixelBuffer`, linear filters, no mipmaps |
| `THREE.VideoFrameTexture` | `VideoFrameTexture` | `ThreeTextures` | done | `CVPixelBuffer` frames via `setFrame(_:)`, explicit updates |
| `THREE.FramebufferTexture` | `FramebufferTexture` | `ThreeTextures` | done | Native renderer copies framebuffer regions into the texture |
| `THREE.ExternalTexture` | `ExternalTexture` | `ThreeTextures` | done | External `MTLTexture` handle |
| `THREE.HTMLTexture` | `HTMLTexture` | `ThreeTextures` | done | Canvas-backed texture subclass with immediate upload and disabled mipmap generation; `createCanvasElement` helper |
| `THREE.NeverCompare` etc. | `DepthCompareFunction` | `ThreeTextures` | done | Depth comparison enum plus top-level compatibility constants |
| Texture image sources | `ImageSource` | `ThreeTextures` | done | `.cgImage`, `.pixelBuffer`, `.data`, `.typedArray`, `.dimensions`, `.canvas`, `.video`, `.images`, `.compressedCube` |
| Image dimensions | `ImageDimensions` | `ThreeTextures` | done | Width, height, and depth value type |
| Two-dimensional canvas input | `Canvas2D` | `ThreeTextures` | done | Protocol for drawing surfaces backed by `CGImage` snapshots |
| CoreGraphics canvas | `CGContextCanvas` | `ThreeTextures` | done | `CGContext` bitmap-backed `Canvas2D` |
| Video frame input | `VideoFrameSource` | `ThreeTextures` | done | `AVPlayerItemVideoOutput` polling and manual `CVPixelBuffer` frames |
| Texture mip level | `TextureMipmap` | `ThreeTextures` | done | Typed data plus width, height, and depth |
| `THREE.Source` (deprecated) | `Source` | `ThreeTextures` | done | Deprecated typealias for `TextureSource` |
| `THREE.AnimationMixer` | `AnimationMixer` | `ThreeAnimation` | done | `@MainActor`; extends `EventDispatcher`; accepts `Object3D` or `AnimationObjectGroup` through `AnimationRoot`; clip actions, uncache, stats, events, looping and warping |
| `THREE.AnimationAction` | `AnimationAction` | `ThreeAnimation` | done | Playback control, loop modes, weights, time scales, fading, cross-fades, warping, mixer/root access |
| `THREE.AnimationClip` | `AnimationClip` | `ThreeAnimation` | done | Duration, tracks, `resetDuration`, `trim`, `optimize`, `validate`, `setInterpolation`-style track JSON, parse, morph target sequence factories, clone and `findByName` |
| `THREE.AnimationObjectGroup` | `AnimationObjectGroup` | `ThreeAnimation` | done | Shared animation state for multiple objects with `add`, `remove`, `uncache`, live subscription lists and stats |
| `THREE.AnimationUtils` | `AnimationUtils` | `ThreeAnimation` | done | `arraySlice`, `getKeyframeOrder`, `sortedArray`, `flattenJSON`, `subclip`, `makeClipAdditive`, tangent checks; clip operations are `@MainActor` |
| `THREE.KeyframeTrack` | `KeyframeTrack` | `ThreeAnimation` | done | Base track with typed value storage, `ValueTypeName`, `DefaultInterpolation`, interpolant factories, shift/scale/trim/validate/optimize/clone/JSON |
| `THREE.BooleanKeyframeTrack` | `BooleanKeyframeTrack` | `ThreeAnimation` | done | Discrete boolean track; `values: [Bool]` |
| `THREE.ColorKeyframeTrack` | `ColorKeyframeTrack` | `ThreeAnimation` | done | Color track with flat value buffer |
| `THREE.NumberKeyframeTrack` | `NumberKeyframeTrack` | `ThreeAnimation` | done | Numeric track with flat value buffer |
| `THREE.QuaternionKeyframeTrack` | `QuaternionKeyframeTrack` | `ThreeAnimation` | done | Linear interpolant uses `ThreeMath.QuaternionLinearInterpolant` |
| `THREE.StringKeyframeTrack` | `StringKeyframeTrack` | `ThreeAnimation` | done | Discrete string track; `values: [String]` |
| `THREE.VectorKeyframeTrack` | `VectorKeyframeTrack` | `ThreeAnimation` | done | Vector track with flat value buffer |
| `THREE.PropertyBinding` | `PropertyBinding` | `ThreeAnimation` | done | Typed path parsing and binding for Object3D, Material, morph target, material array, and skeleton bone properties; includes `Composite` over `AnimationObjectGroup` |
| `THREE.PropertyMixer` | `PropertyMixer` | `ThreeAnimation` | done | Weighted accumulation, lerp/slerp/select mixing, additive accumulation, original-state save/restore |
| `THREE.PropertyBinding.Composite` | `PropertyBinding.Composite` | `ThreeAnimation` | done | Binding target over all active objects in an `AnimationObjectGroup` |
| `THREE.AnimationObjectGroup` binding list | `PropertyBindingList` | `ThreeAnimation` | done | Live reference list returned by object-group subscriptions |
| Property binding target | `PropertyBindingTarget` | `ThreeAnimation` | done | Protocol implemented by `PropertyBinding` and `PropertyBinding.Composite` |
| Animation root | `AnimationRoot` | `ThreeAnimation` | done | Protocol implemented by `Object3D` and `AnimationObjectGroup`; supplies `uuid` |
| `THREE.LoopOnce`, `LoopRepeat`, `LoopPingPong` | `LoopMode` | `ThreeAnimation` | done | Enum with raw values matching Three.js plus top-level compatibility constants |
| `THREE.InterpolateDiscrete`, `Linear`, `Smooth`, `Bezier` | `InterpolationMode` | `ThreeAnimation` | done | Enum plus top-level compatibility constants |
| `THREE.NormalAnimationBlendMode`, `AdditiveAnimationBlendMode` | `AnimationBlendMode` | `ThreeAnimation` | done | Enum plus top-level compatibility constants |
| `THREE.BezierInterpolant` | `BezierInterpolant` | `ThreeAnimation` | done | Cubic Bezier interpolant with tangent control points, conforming to `ThreeMath.Interpolant` |
| Keyframe track Bezier settings | `KeyframeTrackSettings` | `ThreeAnimation` | done | `inTangents` and `outTangents` value arrays |
| Animation errors | `AnimationError` | `ThreeAnimation` | done | Message-carrying `Error` value type for parsing and track validation failures |
| `THREE.OrbitControls` | `OrbitControls` | `ThreeControls` | done | Orbit/dolly/pan, damping, limits, auto-rotate, keys, touch modes; `ControlsHost` and explicit event handlers; emits `change`/`objectChange`, `start`, and `end` |
| `THREE.MapControls` | `MapControls` | `ThreeControls` | done | Extends `OrbitControls`; map presets, screen-space panning disabled, world-plane pan |
| `THREE.TrackballControls` | `TrackballControls` | `ThreeControls` | done | Orbit/zoom/pan without a fixed up vector, damping, touch zoom-pan, roll, distance/zoom limits; `keyCodes` array replaces `keys` |
| `THREE.FlyControls` | `FlyControls` | `ThreeControls` | done | Keyboard and pointer flight, drag-to-look, auto-forward, `update(delta:)` |
| `THREE.FirstPersonControls` | `FirstPersonControls` | `ThreeControls` | done | Damped first-person movement and look, height speed, vertical constraints, `lookAt`, `update(delta:)` |
| `THREE.DragControls` | `DragControls` | `ThreeControls` | done | Raycast picking, pan/rotate modes, transform groups, hover and drag events |
| `THREE.PointerLockControls` | `PointerLockControls` | `ThreeControls` | done | Pointer lock via `ControlsHost`, look limits, `moveForward`/`moveRight`, `getObject`, `getDirection` |
| `THREE.TransformControls` | `TransformControls` | `ThreeControls` | done | Gizmo scene graph (arrows, rings, planes, pickers, helper lines), raycast axis selection, world/local translate/rotate/scale, snapping, axis limits, show flags, colors, attach/detach, reset, and `change`/`mouseDown`/`mouseUp`/`objectChange`/`dragging-changed` events; explicit pointer handlers via `ControlsHost` and `EventDispatcher` |
| `THREE.ArcballControls` | `ArcballControls` | `ThreeControls` | done | Virtual trackball rotation, pan, zoom, and FOV wheel, touch rotation and pinch, mouse action bindings, optional scene gizmo rings, state save/reset, and `start`/`change`/`end` events; advanced focus/damping animations, clipboard state, and grid visuals are documented differences |
| `THREE.WebGLRenderer` | `MetalRenderer` | `ThreeRenderMetal` | in progress | Metal only; includes `Parameters` options (including `shadowMapEnabled`), offscreen/layer canvases, clear, RGBA8 readback, pipeline/buffer caches, test triangle rendering, render-target switching (`setRenderTarget(_:)`, `renderTarget`) with `readRenderTargetPixels(_:)`, `renderer.shadowMap` configuration (`ShadowMapConfig`, `ShadowMapType`), and `render(_:_:)` for `Mesh` with `MeshBasicMaterial`, `MeshLambertMaterial`, `MeshPhongMaterial`, `MeshStandardMaterial`, `MeshPhysicalMaterial` (clearcoat, transmission, IOR, attenuation, specular basics), `MeshNormalMaterial`, `MeshDepthMaterial`, `MeshDistanceMaterial`, `MeshToonMaterial`, `MeshMatcapMaterial`, `ShadowMaterial`, `ShaderMaterial`, and `RawShaderMaterial`, `InstancedMesh` and `BatchedMesh` with per-instance transforms/colors, visibility/culling/sorting, and shadow casting, `Line`/`LineSegments`/`LineLoop` with `LineBasicMaterial` and `LineDashedMaterial`, `Points` with `PointsMaterial`, and `Sprite` with `SpriteMaterial` (depth, culling, transforms, vertex colors and alpha, wireframe edges, alpha test, transparent blending, map/emissive/roughness/metalness/specular/alpha/AO/light/normal/bump/displacement/gradient/matcap/clearcoat/transmission textures with UV-set channel selection, background colors and textures, environment maps via `PMREMGenerator`, linear/exp2 fog, ambient/hemisphere/directional/point/spot lights up to four per type, directional, spot, and point light cube shadow maps with Basic/PCF/PCFSoft sampling, shadow map cache/resizing, custom GLSL transpiled to MSL with built-in declarations, per-stage packed uniform buffers, and `sampler2D` texture bindings with white fallback); instanced/batched `ShaderMaterial`, morph targets, skinning, multi-material groups, and remaining scene features pending; migration typealias `WebGLRenderer` |
| `renderer.shadowMap` settings | `ShadowMapConfig` | `ThreeRenderMetal` | done | `enabled` (default `false`), `type` (`ShadowMapType`), `autoUpdate`, and `needsUpdate`; initialized from `MetalRenderer.Parameters.shadowMapEnabled`; directional, spot, and point light cube shadow maps for lights and meshes with `castShadow`/`receiveShadow` |
| `THREE.NoToneMapping` … `THREE.NeutralToneMapping` | `ToneMapping` | `ThreeRenderMetal` | done | Enum raw values match Three.js constants 0...7 plus top-level compatibility constants; `NoToneMapping`, `LinearToneMapping`, `ReinhardToneMapping`, `CineonToneMapping`, `ACESFilmicToneMapping`, `CustomToneMapping`, `AgXToneMapping`, and `NeutralToneMapping` |
| `renderer.toneMapping`, `renderer.toneMappingExposure` | `MetalRenderer.toneMapping`, `MetalRenderer.toneMappingExposure` | `ThreeRenderMetal` | done | Defaults `NoToneMapping` and `1`; applied in built-in material shaders when `Material.toneMapped` is true, before output color-space encoding; exposure is a uniform and updates without pipeline rebuilds; `Material.toneMapped = false` bypasses the operator |
| `THREE.BasicShadowMap` / `PCFShadowMap` / `PCFSoftShadowMap` | `ShadowMapType` | `ThreeRenderMetal` | done | `basic` (one tap), `pcf` (3x3 PCF), `pcfSoft` (center-weighted 3x3 PCF); raw values match Three.js constants 0/1/2 |
| Browser canvas target | `MetalCanvas` | `ThreeRenderMetal` | done | Main-actor protocol for drawables and render pass creation |
| Offscreen render target | `OffscreenMetalCanvas` | `ThreeRenderMetal` | done | Headless texture target; RGBA8 readback with BGRA swizzle and 256-byte aligned rows |
| `THREE.WebGLRenderTarget` GPU resources | `MetalRenderTarget` | `ThreeRenderMetal` | done | Fixed-size color and optional depth textures for `MetalRenderer.setRenderTarget(_:)`; sRGB/non-sRGB RGBA8 and RGBA16Float color formats, depth32Float/depth16Unorm/`.invalid` depth, optional mipmap generation, MSAA `sampleCount` (1/2/4/8 where supported) with multisample color/depth attachments and a resolved single-sample color texture for sampling and readback, and full-target RGBA8 readback |
| `THREE.WebGL3DRenderTarget`, `THREE.WebGLArrayRenderTarget` | `WebGL3DRenderTarget`, `WebGLArrayRenderTarget` | `ThreeCore` | done | 3D and array render target descriptors with depth, array attachment metadata, and clone support |
| `THREE.WebGLCubeRenderTarget` | `WebGLCubeRenderTarget`, `MetalCubeRenderTarget` | `ThreeRenderMetal` | done | Cube target surface with six-face cube texture, render-target flag, equirectangular conversion through `PMREMGenerator`, clear, and dispose |
| `THREE.WebGLUtils` | `WebGLUtils` | `ThreeRenderMetal` | done | Converts Three.js texture data types and color spaces to Metal pixel formats |
| `THREE.ShaderChunk`, `THREE.ShaderLib` | `ShaderChunk`, `ShaderLib` | `ThreeRenderMetal` | done | MSL shader chunk registry and built-in shader definition entries for structured custom-material tooling |
| `THREE.UniformsLib`, `THREE.UniformsUtils` | `UniformsLib`, `UniformsUtils` | `ThreeCore` | done | Shared uniform groups plus deep-copy, merge, and uniforms-group clone helpers |
| `THREE.WebXRController` | `WebXRController`, `WebXRControllerSpace`, `WebXRInputSource`, `WebXRPose`, `WebXRInputState` | `ThreeObjects` | done | Target-ray, grip, and hand controller spaces, connect/disconnect/move/pinch/grip events, typed poses, velocities, and hand joints |
| `CAMetalLayer` canvas | `CAMetalLayerCanvas` | `ThreeRenderMetal` | done | Layer wrapper conforming to `MetalCanvas`; configurable drawable count, display sync, and next-drawable timeout; optional MSAA canvas rendering through an internal multisample target; no AppKit/UIKit views |
| MetalKit platform view | `MTKViewCanvas`, `PlatformMetalView` | `ThreeRenderMetal` | done | `MTKView`-backed canvas, MSAA configuration, Retina drawable resizing, ProMotion/Reduce Motion frame pacing, multiple-display and screen-change refresh, and native iOS/macOS pointer, touch, key, scroll, pinch, and rotation events as `MetalViewEvent` values |
| Application lifecycle | `MetalAppLifecycle` | `ThreeRenderMetal` | done | Main-actor lifecycle state (`active`, `inactive`, `background`, `terminated`) with `AsyncStream` events for state changes, memory warnings, display configuration changes, and Reduce Motion accessibility changes |
| Display traits | `MetalDisplayTraits` | `ThreeRenderMetal` | done | Current `pixelScale`/`nativeScale` (Retina), `maximumFramesPerSecond` and `isProMotion` (ProMotion 120 Hz), `displayCount` (multiple monitors), `screenPixelSize`/`screenPointSize`, `isReduceMotionEnabled`, and `preferredFramesPerSecond` capped at 60 FPS under Reduce Motion |
| Platform render host | `MetalRenderHost` | `ThreeRenderMetal` | done | `MTKViewDelegate` host connecting `PlatformMetalView`, `MetalRenderer`, lifecycle pause/resume, display traits/Reduce Motion callbacks, frame callbacks, and memory/display hooks |
| Platform input events | `MetalPointerEvent`, `MetalKeyEvent`, `MetalScrollEvent`, `MetalGestureEvent`, `MetalViewEvent`, `MetalModifiers`, `MetalPoint`, `MetalPointerButton`, `MetalGestureKind` | `ThreeRenderMetal` | done | `Sendable` normalized event value types with view/pixel coordinates, buttons, gates/gestures, modifiers, pressure, and timestamps |
| Metal device capabilities and capture | `MetalDeviceCapabilities`, `MetalFrameCapture`, `MetalCaptureError` | `ThreeRenderMetal` | done | Device name, unified memory, working set, buffer and threadgroup limits, argument buffer and read-write texture tiers, sample counts, Apple/Mac GPU family support, ray tracing support, and `MTLCaptureManager` GPU trace capture |
| Frame timing concurrency | `MetalFrameMetrics`, `MetalFrameMetricsRecorder` | `ThreeRenderMetal` | done | Actor-isolated frame timestamp accumulation with frame count, min/max/average intervals, and FPS snapshots |
| Metal ray tracing | `MetalRayTracingScene`, `MetalRayTracingRay`, `MetalRayTracingHit`, `MetalRayTracingInstance`, `MetalRayTracingError` | `ThreeRenderMetal` | done | Hardware ray tracing with bottom-level triangle acceleration structures from `BufferGeometry`, top-level instance acceleration structures from scenes or explicit transforms, instanced-mesh expansion, compute `intersector<triangle_data, instancing>` ray queries, batch async trace results with barycentrics, primitive/instance/geometry indices, and mesh/geometry lookup |
| Metal heap allocation | `MetalHeapAllocator` | `ThreeRenderMetal` | done | `MTLHeap` wrapper for sub-allocating shared/private buffers and textures with size, used/committed byte accounting, alignment availability, and purgeable-state control |
| Metal binary archives | `MetalPipelineArchive`, `MetalBinaryArchiveError` | `ThreeRenderMetal` | done | `MTLBinaryArchive` wrapper for loading/serializing shader archives and adding render, compute, mesh render, library, and stitched-library pipeline functions |
| Metal async readback | `MetalTextureReadback` | `ThreeRenderMetal` | done | Sync and continuation-based async RGBA8/RGBA16F readback through shared/managed buffers with BGRA swizzle and 256-byte aligned rows |
| `THREE.WebGLCubeRenderTarget` GPU resources | `MetalCubeRenderTarget` | `ThreeRenderMetal` | done | Cube render target with six face textures and mipchain resolution, usable as `scene.environment`/material `envMap` after PMREM processing or direct face rendering |
| `THREE.PMREMGenerator` | `PMREMGenerator` | `ThreeRenderMetal` | done | Prefiltered mipmapped radiance environment generation from equirectangular texture, cubemap, or scene capture; GGX roughness mips, `fromEquirectangular`, `fromCubemap`, `fromScene`, `dispose` |
| Offscreen readback | `MetalReadback` | `ThreeRenderMetal` | done | Sendable width, height, and tightly packed RGBA8 pixels |
| Renderer errors | `MetalRenderError` | `ThreeRenderMetal` | done | Typed errors with shader/pipeline diagnostics |
| `THREE.WebGLRenderTarget` | `RenderTarget` | `ThreeCore` | done | Render target descriptor and texture attachment metadata; GPU texture ownership lives in `MetalRenderTarget` in `ThreeRenderMetal` |
| `THREE.EffectComposer` | `EffectComposer` | `ThreePostprocessing` | done | Ping-pong `MetalRenderTarget` buffers sized from the renderer canvas or a template target, optional `sampleCount` for MSAA buffers, pass chain management (`addPass`, `insertPass`, `removePass`, `isLastEnabledPass`), `renderToScreen` handling, buffer swaps, `setSize`, `setPixelRatio`, `reset`, and `dispose`; `MaskPass` stencil masking and the internal mask copy pass are omitted |
| `THREE.Pass` | `Pass` | `ThreePostprocessing` | done | Base pass with `enabled`, `needsSwap`, `clear`, `renderToScreen`, `setSize(width:height:)`, `render(renderer:writeBuffer:readBuffer:deltaTime:maskActive:)`, and `dispose()`; `@ThreeFlag("isPass")` |
| `FullScreenQuad` (`examples/jsm/postprocessing/Pass.js`) | `FullScreenQuad` | `ThreePostprocessing` | done | `PlaneGeometry(2, 2)` mesh with an orthographic clip-space camera; flips V for shader materials and render-target maps so Metal samples them upright |
| `THREE.RenderPass` | `RenderPass` | `ThreePostprocessing` | done | Renders `scene`/`camera` into the read buffer ( behavior) or the canvas with `needsSwap = false`, temporary clear color/alpha overrides, `clearDepth`, and single-material mesh `overrideMaterial`; scenes always clear color and depth in `MetalRenderer` |
| `THREE.ShaderPass` | `ShaderPass` | `ThreePostprocessing` | done | `ShaderPass.Shader` definition with `name`, cloned `uniforms`, `vertexShader`, `fragmentShader`, and `defines`; copy-style default vertex shader, `textureID` binding, `resolution` `Vector2` on `setSize`, and full-screen quad output; open class for effect pass subclasses; shader source uses `ThreeShaderTranspiler` coverage |
| `THREE.CopyShader` (`examples/jsm/shaders/CopyShader.js`) | `CopyShader` | `ThreePostprocessing` | done | Public shader definition with `tDiffuse` and `opacity` uniforms plus `ShaderPass.Shader.copy`; copy GLSL fits the transpiler coverage |
| `THREE.ClearPass` | `ClearPass` | `ThreePostprocessing` | done | Clears color and optional depth on the read buffer or canvas with temporary clear color/alpha; no stencil attachment |
| `THREE.TexturePass` | `TexturePass` | `ThreePostprocessing` | done | Full-screen `MeshBasicMaterial` quad with `map`, `opacity`, and `premultiplyAlpha`; image textures and render-target textures both sample upright |
| `THREE.OutputPass`, `OutputShader` (`examples/jsm/postprocessing/OutputPass.js`, `examples/jsm/shaders/OutputShader.js`) | `OutputPass`, `OutputShader` | `ThreePostprocessing` | done | `toneMappingExposure` and `tDiffuse` uniforms; `OutputShader` supports linear, Reinhard, Cineon, ACES filmic, AgX, neutral, custom, and `SRGB_TRANSFER` defines; `OutputPass` enables sRGB transfer only for non-sRGB destinations because sRGB attachments encode in hardware |
| `THREE.UnrealBloomPass` (`examples/jsm/postprocessing/UnrealBloomPass.js`) | `UnrealBloomPass` | `ThreePostprocessing` | done | `strength`, `radius`, `threshold`, `resolution`, `clearColor`, five mip target pairs, bright target, separable blur materials with baked kernels, mip composite material, `bloomFactors`/`bloomTintColors`, and additive blend material metadata; scene and bloom are composited in one shader and copied into the read buffer to preserve `needsSwap = false` under the renderer's clear-on-render behavior |
| `THREE.LuminosityHighPassShader` (`examples/jsm/shaders/LuminosityHighPassShader.js`) | `LuminosityHighPassShader` | `ThreePostprocessing` | done | Public shader definition with `tDiffuse`, `luminosityThreshold`, `smoothWidth`, `defaultColor`, and `defaultOpacity` plus `ShaderPass.Shader.luminosityHighPass` |
| `THREE.BloomPass` (`examples/jsm/postprocessing/BloomPass.js`) | `BloomPass` | `ThreePostprocessing` | done | `strength`, `kernelSize`, and `sigma` constructor, `blurX`/`blurY` constants, `combineUniforms`, `materialCombine`, `convolutionUniforms`, and `materialConvolution`; Gaussian convolution kernel baked into unrolled taps and scene plus blur composited into the read buffer |
| `THREE.ConvolutionShader` (`examples/jsm/shaders/ConvolutionShader.js`) | `ConvolutionShader` | `ThreePostprocessing` | done | Public shader definition with `tDiffuse`, `uImageIncrement`, `cKernel`, and kernel-size defines; Gaussian kernel weights are baked into the fragment shader (`init(sigma:kernelSize:)` rebakes) because uniform arrays and loops are outside the translator subset |
| `THREE.FXAAPass`, `FXAAShader` (`examples/jsm/postprocessing/FXAAPass.js`, `examples/jsm/shaders/FXAAShader.js`) | `FXAAPass`, `FXAAShader` | `ThreePostprocessing` | done | Unrolled FXAA edge search with `tDiffuse` and reciprocal `resolution`; `FXAAPass` sets `resolution` to `1/width, 1/height` on `setSize` |
| `THREE.FilmPass`, `FilmShader` (`examples/jsm/postprocessing/FilmPass.js`, `examples/jsm/shaders/FilmShader.js`) | `FilmPass`, `FilmShader` | `ThreePostprocessing` | done | `intensity`/`grayscale` constructor, `time` uniform advanced by frame delta, grain and grayscale shader; `ShaderPass.Shader.film` |
| `THREE.DotScreenPass`, `DotScreenShader` (`examples/jsm/postprocessing/DotScreenPass.js`, `examples/jsm/shaders/DotScreenShader.js`) | `DotScreenPass`, `DotScreenShader` | `ThreePostprocessing` | done | `center`/`angle`/`scale` constructor, `tSize` updated from read buffer in `render`, rotated pattern shader; `ShaderPass.Shader.dotScreen` |
| `THREE.RGBShiftShader` (`examples/jsm/shaders/RGBShiftShader.js`) | `RGBShiftShader`, `RGBShiftPass` | `ThreePostprocessing` | done | Public shader with `tDiffuse`, `amount`, and `angle` plus convenience pass with `amount`/`angle` properties; `ShaderPass.Shader.rgbShift` |
| `THREE.VignetteShader` (`examples/jsm/shaders/VignetteShader.js`) | `VignetteShader`, `VignettePass` | `ThreePostprocessing` | done | Eskil vignette with `offset`/`darkness` uniforms and convenience pass; `ShaderPass.Shader.vignette` |
| `THREE.GammaCorrectionShader` (`examples/jsm/shaders/GammaCorrectionShader.js`) | `GammaCorrectionShader`, `GammaCorrectionPass` | `ThreePostprocessing` | done | sRGB output transfer with piecewise branch per channel and convenience pass; `ShaderPass.Shader.gammaCorrection` |
| `THREE.ColorCorrectionShader` (`examples/jsm/shaders/ColorCorrectionShader.js`) | `ColorCorrectionShader`, `ColorCorrectionPass` | `ThreePostprocessing` | done | `powRGB`/`mulRGB`/`addRGB` uniforms with convenience pass properties; `ShaderPass.Shader.colorCorrection` |
| `THREE.AfterimagePass`, `AfterimageShader` (`examples/jsm/postprocessing/AfterimagePass.js`, `examples/jsm/shaders/AfterimageShader.js`) | `AfterimagePass`, `AfterimageShader` | `ThreePostprocessing` | done | `damp` property and uniforms, `compFsMaterial`/`copyFsMaterial`, internal `rgba16Float` ping-pong history buffers initialized black, with resize and disposal; `ShaderPass.Shader.afterimage` |
| `THREE.BokehPass`, `BokehShader` (`examples/jsm/postprocessing/BokehPass.js`, `examples/jsm/shaders/BokehShader.js`) | `BokehPass`, `BokehShader` | `ThreePostprocessing` | done | `focus`/`aperture`/`maxblur` constructor options, packed RGBA depth rendered through an internal override `ShaderMaterial`, 41-tap bokeh blur, `nearClip`/`farClip`/`aspect` updates, resize and disposal; `ShaderPass.Shader.bokeh` |
| `THREE.HorizontalTiltShiftShader`, `VerticalTiltShiftShader` (`examples/jsm/shaders`) | `HorizontalTiltShiftShader`, `VerticalTiltShiftShader`, `TiltShiftPass` | `ThreePostprocessing` | done | 9-tap tilt-shift shaders with `h`/`v` and `r` uniforms; convenience `TiltShiftPass(focus:)` runs both stages through an internal `rgba16Float` target and sets `h`/`v` from buffer size |
| `THREE.HalftonePass`, `HalftoneShader` (`examples/jsm/postprocessing/HalftonePass.js`, `examples/jsm/shaders/HalftoneShader.js`) | `HalftonePass`, `HalftoneShader` | `ThreePostprocessing` | done | `Parameters` matches the Three.js parameter keys; shape, radius, channel rotations, scatter, blending mode, greyscale, and disable supported; shader is generated as flattened GLSL with unrolled cell/sample taps; `setSize` updates `width`/`height` |
| `THREE.TechnicolorShader` (`examples/jsm/shaders/TechnicolorShader.js`) | `TechnicolorShader`, `TechnicolorPass` | `ThreePostprocessing` | done | Two-strip technicolor shader and convenience pass; `ShaderPass.Shader.technicolor` |
| `PixelationPass` (custom convenience; `RenderPixelatedPass.js` is not ported) | `PixelationPass` | `ThreePostprocessing` | done | Quantizes UVs into `pixelSize` blocks over the read buffer; `setSize` updates `resolution`; Three.js `RenderPixelatedPass` with normal/depth edge targets is not ported |
| `THREE.SobelOperatorShader` (`examples/jsm/shaders/SobelOperatorShader.js`) | `SobelOperatorShader`, `SobelPass` | `ThreePostprocessing` | done | 3x3 Sobel gradient magnitude with `resolution` uniform and convenience pass; `ShaderPass.Shader.sobelOperator` |
| `THREE.MaskPass`, `ClearMaskPass` (`examples/jsm/postprocessing/MaskPass.js`) | not ported | `ThreePostprocessing` | planned | Stencil masking needs stencil attachments that `MetalRenderTarget` and `MetalRenderer` do not support yet; omitted rather than stubbed |
| `THREE.WebGPURenderer` | `NodeMetalRenderer` | `ThreeRenderNodeMetal` | planned | Node/TSL material graph lowered to MSL |

| `THREE.Clock` | `Clock` | `ThreeCore` | done | Injectable `now` provider for deterministic timing |
| `THREE.Timer` | `Timer` | `ThreeCore` | done | `connect()`/`disconnect()` retained as no-ops without DOM Page Visibility |
| `THREE.Audio` | `Audio` | `ThreeAudio` | done | `Object3D` subclass backed by `AVAudioPlayerNode` and `AVAudioPCMBuffer`; detune and playback rate use `AVAudioUnitTimePitch`; browser media element/stream source setters are not applicable |
| `THREE.AudioListener` | `AudioListener` | `ThreeAudio` | done | `Object3D` subclass with master volume mixer and optional filter; transform drives registered `AVAudioEnvironmentNode` panners |
| `THREE.AudioContext` | `AudioContext` | `ThreeAudio` | done | `AVAudioEngine` wrapper with shared static context, explicit `start()`/`startOffline(...)`, and offline `renderOffline(_:)` |
| `AudioContext.start/startOffline` failures | `AudioContextError` | `ThreeAudio` | done | Typed errors for unavailable audio hardware, invalid formats, start failures, and offline rendering failures |
| `THREE.PositionalAudio` | `PositionalAudio` | `ThreeAudio` | done | `Audio` subclass backed by `AVAudioEnvironmentNode`; distance model, reference distance, rolloff factor, and maximum distance map to attenuation parameters; directional cone values are retained on the object |
| `THREE.AudioAnalyser` | `AudioAnalyser` | `ThreeAudio` | done | `AnalyserNode` with Accelerate vDSP FFT; `getFrequencyData()`/`getAverageFrequency()` match , with forwarding helpers for Web Audio analysis methods and direct `process(_:)` for offline PCM |
| Web Audio `AnalyserNode` | `AnalyserNode` | `ThreeAudio` | done | `fftSize`, `frequencyBinCount`, `smoothingTimeConstant`, `minDecibels`, `maxDecibels`, byte/float frequency data, and time-domain data over offline PCM or live engine taps |
| `Audio.sourceType` | `AudioSourceType` | `ThreeAudio` | done | Enum raw values match Three.js source type strings |
| Web Audio `PannerNode.distanceModel` | `AudioDistanceModel` | `ThreeAudio` | done | Enum raw values match `linear`, `inverse`, and `exponential`; maps to AVAudioEnvironmentDistanceAttenuationModel |
| `THREE.Layers` | `Layers` | `ThreeCore` | done | Sendable 32-bit bitmask value type |
| `THREE.Uniform` | `Uniform` | `ThreeCore` | done | `UniformValue` protocol supplies cloning for math values |
| `THREE.UniformsGroup` | `UniformsGroup` | `ThreeCore` | done | `@ThreeFlag("isUniformsGroup")` |
| `THREE.BufferAttribute` | `BufferAttribute` | `ThreeCore` | done | Typed storage, normalization, update ranges, matrix transforms, JSON |
| `THREE.Int8BufferAttribute` | `Int8BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint8BufferAttribute` | `Uint8BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint8ClampedBufferAttribute` | `Uint8ClampedBufferAttribute` | `ThreeCore` | done | Clamps float inputs to 0...255 |
| `THREE.Int16BufferAttribute` | `Int16BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint16BufferAttribute` | `Uint16BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Int32BufferAttribute` | `Int32BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint32BufferAttribute` | `Uint32BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Float16BufferAttribute` | `Float16BufferAttribute` | `ThreeCore` | done | Half-float values encoded through `UInt16` storage |
| `THREE.Float32BufferAttribute` | `Float32BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.GLBufferAttribute` | `GLBufferAttribute` | `ThreeCore` | done | External buffer handle is `AnyObject?`; native type and element size retained |
| `THREE.InterleavedBuffer` | `InterleavedBuffer` | `ThreeCore` | done | Shared `TypedArrayBuffer` views; clone context preserves shared ranges |
| `THREE.InterleavedBufferAttribute` | `InterleavedBufferAttribute` | `ThreeCore` | done | De-interleaving clone; shared clone context |
| `THREE.InstancedBufferAttribute` | `InstancedBufferAttribute` | `ThreeCore` | done | `@ThreeFlag("isInstancedBufferAttribute")` |
| `THREE.InstancedInterleavedBuffer` | `InstancedInterleavedBuffer` | `ThreeCore` | done | `@ThreeFlag("isInstancedInterleavedBuffer")` |
| `THREE.Raycaster` | `Raycaster` | `ThreeCore` | done | Intersection hook via `Object3D.raycast(_:_:)`; camera via `RaycasterCamera` |
| `Raycaster` camera input | `RaycasterCamera` | `ThreeCore` | done | Protocol keeps cameras in `ThreeObjects` independent |
| `Raycaster` XR controller input | `RaycasterXRController` | `ThreeCore` | done | Minimal `matrixWorld` provider |
| `Raycaster` face payload | `RaycastFace` | `ThreeCore` | done | Sendable face marker protocol for intersections |
| `THREE.RenderTarget` | `RenderTarget` | `ThreeCore` | done | Descriptor with `Options`, attachments, depth texture association, copy/clone |
| `THREE.RenderTarget3D` | `RenderTarget3D` | `ThreeCore` | done | 3D texture attachments |
| Render target attachment | `RenderTargetTexture` | `ThreeCore` | done | Lightweight attachment descriptor until `ThreeTextures` lands |
| `THREE.Loader` | `Loader` | `ThreeCore` | done | Base class with request settings, `load`/`parse` abstract entry points |
| `THREE.LoadingManager` | `LoadingManager` | `ThreeCore` | done | Item lifecycle, URL modifier, regex handlers, abort controller |
| `THREE.Cache` | `Cache` | `ThreeCore` | done | Global static cache gated by `enabled` |
| `THREE.LoaderUtils` | `LoaderUtils` | `ThreeLoaders` | done | `extractUrlBase`, `resolveURL`, and charset-aware `decodeText` |
| `THREE.FileLoader` | `FileLoader` | `ThreeLoaders` | done | `URLSession` HTTP(S) and local file reads; text/arraybuffer/json/blob responses; `document` reported as not applicable |
| `Loader` failures | `LoaderError` | `ThreeLoaders` | done | Message-carrying `Sendable` `Error` value reported by loaders |
| `THREE.ImageLoader` | `ImageLoader` | `ThreeLoaders` | done | ImageIO/CoreGraphics decoding to `ImageSource` |
| `THREE.ImageBitmapLoader` | `ImageBitmapLoader` | `ThreeLoaders` | done | Adaptive image loader over `ImageIO`; `Cache`-backed concurrent request sharing; `abort()` cancels tasks |
| `ImageBitmapLoader` options | `ImageBitmapOptions` | `ThreeLoaders` | done | Native mapping of browser decode options; resize and vertical flip are applied through ImageIO/CoreGraphics |
| `THREE.TextureLoader` | `TextureLoader` | `ThreeLoaders` | done | Loads a `Texture` through `ImageLoader` |
| `THREE.CubeTextureLoader` | `CubeTextureLoader` | `ThreeLoaders` | done | Six face images into a sRGB `CubeTexture` |
| `THREE.DataTextureLoader` | `DataTextureLoader` | `ThreeLoaders` | done | Abstract base with nested `TexData` parse hook, `createDataTexture`, and `DataTexture` application |
| `THREE.CompressedTextureLoader` | `CompressedTextureLoader` | `ThreeLoaders` | done | Abstract base with nested `TexData` parse hook, single-image/cubemap and face-array loading |
| `THREE.AudioLoader` | `AudioLoader` | `ThreeLoaders` | done | `AVAudioFile` decoding to `AVAudioPCMBuffer` |
| `THREE.AnimationLoader` | `AnimationLoader` | `ThreeLoaders` | done | Parses `AnimationClip` JSON through `AnimationClip.parse(_:)` |
| `THREE.BufferGeometryLoader` | `BufferGeometryLoader` | `ThreeLoaders` | done | Attributes, instanced attributes, interleaved buffers, indices, morph targets, groups, bounding spheres |
| `THREE.MaterialLoader` | `MaterialLoader` | `ThreeLoaders` | done | Uses the `Materials` registry plus `registerMaterial`; injectable texture dictionary; round-trips material JSON |
| `THREE.ObjectLoader` | `ObjectLoader` | `ThreeLoaders` | done | Full Object/Scene JSON parsing for scenes, objects, cameras, lights, materials, geometries, textures, skeletons, animations, and image loading |
| `THREE.STLLoader` | `STLLoader` | `ThreeLoaders` | done | ASCII and binary STL (including Magics header colors and ASCII solid groups) to non-indexed `BufferGeometry` |
| `THREE.PLYLoader` | `PLYLoader` | `ThreeLoaders` | done | ASCII and binary little/big-endian PLY with standard/custom property mappings, face triangulation, and per-face attributes |
| `THREE.TGALoader` | `TGALoader` | `ThreeLoaders` | done | Uncompressed and RLE true-color, grayscale, and colormapped TGA (8/16/24/32-bit) decoded to RGBA8 `DataTexture` data |
| `THREE.HDRLoader` | `HDRLoader` | `ThreeLoaders` | done | Radiance RGBE `.hdr` decoding (flat and RLE scanlines) to linear half-float or float `DataTexture` data; header/gamma/exposure exposed on `TexData` |
| `THREE.RGBELoader` | `RGBELoader` | `ThreeLoaders` | done | Deprecated  alias subclass of `HDRLoader` with the same behavior |
| `THREE.MTLLoader` | `MTLLoader` | `ThreeLoaders` | done | Parses MTL text into a `MaterialCreator`; material options, colors, opacity, shininess, and map parameters |
| `MTLLoader~MaterialOptions` | `MTLLoader.MaterialOptions` | `ThreeLoaders` | done | Side, wrapping, RGB normalization, zero-RGB filtering, and transparency inversion options |
| `MTLLoader~MaterialCreator` | `MaterialCreator` | `ThreeLoaders` | done | Creates `MeshPhongMaterial` instances; `create`, `preload`, `setMaterials`, `getAsArray`, `getTextureParams`, and open `loadTexture` hook |
| `THREE.OBJLoader` | `OBJLoader` | `ThreeLoaders` | done | Parses OBJ text into a `Group` of `Mesh`, `LineSegments`, and `Points` with positions, normals, UVs, colors, material groups, negative indices, and attached `MaterialCreator` |
| `THREE.GLTFLoader` | `GLTFLoader` | `ThreeLoaders` | done | Parses `.gltf` JSON and `.glb` binary containers into scenes, meshes, PBR/unlit materials, textures, cameras, punctual lights, skins, and animations; supports embedded data URIs, GLB binary chunks, and external resources through `FileLoader` |
| `GLTFLoader` result | `GLTF` | `ThreeLoaders` | done | Carries the selected scene, all scenes, cameras, animations, raw asset metadata, parser, and user data |
| `GLTFLoader` errors | `GLTFError` | `ThreeLoaders` | done | Typed `Sendable` errors for invalid containers, unsupported versions and required extensions, malformed JSON, missing resources, invalid data, and image decoding failures |
| `THREE.FBXLoader` | `FBXLoader` | `ThreeLoaders` | done | Binary FBX 6400+ and ASCII FBX 7000+ parsing into `Group`/`Mesh`/`Bone` hierarchy with triangulated geometry, normals, UV sets, vertex colors, material indices, `MeshStandardMaterial` parameters, texture file metadata, transforms, and translation/rotation/scale animation clips from animation stacks |
| `THREE.ColladaLoader` | `ColladaLoader` | `ThreeLoaders` | done | XML `.dae` parsing with `XMLParser` for triangles, polylists, and polygons, positions/normals/UVs/colors, `profile_COMMON` materials and effects, scene node transforms, up-axis rotation, and unit scaling; animations, skinning, cameras, lights, and texture image decoding are not composed |
| `ColladaLoader` result | `ColladaResult` | `ThreeLoaders` | done | Carries the composed scene group, animation clips, kinematics dictionary, and parsed library identifiers |
| `THREE.USDLoader` | `USDLoader` | `ThreeLoaders` | done | Parses ASCII USDA layers directly and USDZ packages through `ThreeCodecs` ZIP, composing mesh prims, points/face indices, normals, `primvars:st` UVs, display colors, inherited `material:binding` with `UsdPreviewSurface` materials, xform ops, meters-per-unit scaling, and Z-up conversion; embedded USDZ textures decode synchronously |
| `THREE.USDZLoader` | `USDZLoader` | `ThreeLoaders` | done | Deprecated  alias subclass of `USDLoader` with the same behavior |
| `THREE.TDSLoader` | `TDSLoader` | `ThreeLoaders` | done | 3DS binary chunk parsing for named objects, triangle meshes, UVs, local matrices, face material groups, `MeshPhongMaterial` colors/specular/shininess/transparency, and texture map references |
| `THREE.KTX2Loader` | `KTX2Loader` | `ThreeLoaders` | done | Parses KTX2 containers through `ThreeCodecs`, returns `CompressedTexture` mipmaps for uncompressed RGBA8/RGB8/RG8/R8/BGRA8 and 32-bit float formats, supports cubemaps and `loadMipmaps`, and reports typed `KTX2LoaderError` failures for Basis supercompression, unsupported formats, and layouts |
| `KTX2Loader` errors | `KTX2LoaderError` | `ThreeLoaders` | done | Typed `Sendable` errors for invalid containers, unsupported supercompression, Basis transcoding, unsupported Vulkan formats, unsupported layouts, and missing loaded textures |
| `THREE.DRACOLoader` | `DRACOLoader` | `ThreeLoaders` | done | Matches decoder path/config/worker-limit/preload/dispose configuration; parsing and loading report `DRACOLoaderError.decoderUnavailable` until a Draco decoder is present in `ThreeCodecs` |
| `DRACOLoader` errors | `DRACOLoaderError` | `ThreeLoaders` | done | Typed `Sendable` errors for unavailable Draco decoding and invalid buffers |
| `MeshoptDecoder` | `MeshoptDecoder` | `ThreeLoaders` | done | Decoder hook consumed by `GLTFLoader.setMeshoptDecoder`; decode entry points validate modes and report `MeshoptDecoderError.decoderUnavailable` until a meshoptimizer decoder is present in `ThreeCodecs` |
| `MeshoptDecoder` errors | `MeshoptDecoderError` | `ThreeLoaders` | done | Typed `Sendable` errors for unavailable meshopt decoding, unsupported modes, and malformed buffers |
| `GLTFLoader~GLTFParser` | `GLTFParser` | `ThreeLoaders` | done | Exposes the raw glTF JSON document on `GLTF.parser`; internal caches and decoders build the scene objects |
| `THREE.EXRLoader` | `EXRLoader` | `ThreeLoaders` | done | Scanline OpenEXR header and channel parsing with uncompressed, RLE, ZIPS, and ZIP blocks decoded to half-float or float `DataTexture`; PIZ and other compression modes throw `LoaderError` |
| `EXRLoader` metadata | `EXRHeader` | `ThreeLoaders` | done | Typed header metadata: channels, compression name, data/display windows, line order, pixel aspect ratio, version, and spec flags |
| `THREE.SVGLoader` | `SVGLoader` | `ThreeLoaders` | done | Extracts `ShapePath` paths, colors, styles, and transforms from `path`, `rect`, `polygon`, `polyline`, `circle`, `ellipse`, `line`, `g`, `defs`, `use`, and `style`; static `createShapes`, fill/stroke material, and stroke helpers; gradients and filters omitted |
| `SVGLoader` result | `SVGResult` | `ThreeLoaders` | done | Carries parsed paths and the raw XML text; a live DOM is not exposed |
| `SVGLoader` stroke style | `SVGLoader.StrokeStyle` | `ThreeLoaders` | done | Typed value carrying stroke color, width, line join, line cap, and miter limit |
| `THREE.ThreeMFLoader` | `ThreeMFLoader` | `ThreeLoaders` | done | Reads ZIP 3MF packages through `ThreeCodecs`, parses relationships and model XML, builds component build items, mesh groups, base/color materials, vertex colors, and texture 2D groups; beam lattices and extensions omitted |
| `THREE.AMFLoader` | `AMFLoader` | `ThreeLoaders` | done | XML and ZIP-compressed AMF with materials, colors, transparency, object names, multi-volume meshes, and unit scaling; constellations unsupported |
| `THREE.MD2Loader` | `MD2Loader` | `ThreeLoaders` | done | Quake II MD2 header, skin, texture coordinates, embedded normal table, frame morph position/normal targets, and frame `AnimationClip` |
| `THREE.PCDLoader` | `PCDLoader` | `ThreeLoaders` | done | ASCII, binary, and LZF binary-compressed point clouds with x/y/z, rgb, normals, intensity, and label attributes into `Points` |
| `THREE.VOXLoader` | `VOXLoader` | `ThreeLoaders` | done | MagicaVoxel header and `SIZE`, `XYZI`, `RGBA`, `nTRN`, `nGRP`, and `nSHP` chunks; node scene graph assembly; static greedy mesh and 3D occupancy texture builders |
| `VOXLoader` chunk | `VOXChunk` | `ThreeLoaders` | done | Value type with palette, grid size, and raw voxel record data; includes the default 256-color palette |
| `VOXLoader` result | `VOXResult` | `ThreeLoaders` | done | Carries parsed model chunks and an optional scene graph |
| `THREE.GCodeLoader` | `GCodeLoader` | `ThreeLoaders` | done | Linear `G0`/`G1` toolpaths as per-layer or merged `LineSegments` groups with extruded and travel materials, positioning and extrusion modes; arcs skipped |
| `THREE.LDrawLoader` | `LDrawLoader` | `ThreeLoaders` | done | LDraw line parsing with embedded and external parts through `FileLoader`, `0 !COLOUR` materials, BFC winding, building steps, faces, lines, conditional lines, and file-map remapping |
| `THREE.PVRLoader` | `PVRLoader` | `ThreeLoaders` | done | PVR v2 and v3 PVRTC RGB/RGBA 2-bpp and 4-bpp compressed texture parsing with mip levels and six-face cubemaps; PVRTC format constants in `ThreeCore` |
| `THREE.TTFLoader` | `TTFLoader` | `ThreeLoaders` | done | TrueType `glyf` outlines with simple and composite glyphs, cmap formats 4 and 12, name/post/head metrics, reversed-command option, and 1000-unit typeface scaling; CFF and collections rejected |
| `TTFLoader` result | `TTFFontData` | `ThreeLoaders` | done | Typeface value with per-character glyph metrics and outline strings, ascender/descender, bounding box, underline metrics, and decoded name records |
| `THREE.NodeLoader` | `NodeLoader` | `ThreeLoaders` | planned | Requires `ThreeNodes`; intentionally omitted rather than stubbed |
| `THREE.NodeMaterialLoader` | `NodeMaterialLoader` | `ThreeLoaders` | planned | Requires `ThreeNodes`; intentionally omitted rather than stubbed |
| `THREE.NodeObjectLoader` | `NodeObjectLoader` | `ThreeLoaders` | planned | Requires `ThreeNodes`; intentionally omitted rather than stubbed |
| `OBJExporter` | `OBJExporter` | `ThreeExporters` | done | Merged geometry OBJ output with vertices, normals, UVs, sRGB vertex colors, faces, objects, `usemtl` names, lines, and points |
| `STLExporter` | `STLExporter` | `ThreeExporters` | done | ASCII and little-endian binary STL output with computed facet normals; typed `STLExportResult` |
| `STLExporter` result | `STLExportResult` | `ThreeExporters` | done | `ascii(String)` / `binary(Data)` value enum replacing the JavaScript string-or-ArrayBuffer union |
| `PLYExporter` | `PLYExporter` | `ThreeExporters` | done | ASCII and binary big/little-endian PLY with positions, normals, UVs, sRGB colors, faces, points, exclusions, and custom property mapping; typed `PLYExportResult` |
| `PLYExporter` result | `PLYExportResult` | `ThreeExporters` | done | `ascii(String)` / `binary(Data)` value enum replacing the JavaScript string-or-ArrayBuffer union |
| `GLTFExporter` | `GLTFExporter` | `ThreeExporters` | done | glTF 2.0 JSON and GLB export: scenes, nodes, meshes, accessors, buffer views, materials, PNG/JPEG/WebP images, `KHR_texture_transform`, `EXT_texture_webp`, cameras, `KHR_lights_punctual`, skins with inverse bind matrices, morph targets with weights and target names, multiple animation clips including weights and bone tracks, `KHR_materials_unlit`, `KHR_materials_emissive_strength`, `KHR_materials_clearcoat`, and `KHR_materials_transmission` |
| `KTX2Exporter` | `KTX2Exporter` | `ThreeExporters` | done | Single-level KTX2 containers for `DataTexture` and `Data3DTexture` in RGBA/RG/RED formats with unsigned-byte, half-float, and float data |
| `USDZExporter` | `USDZExporter` | `ThreeExporters` | done | USDA scene serialization with transform ops, meshes with normals/UVs/display colors, `UsdPreviewSurface` materials with embedded PNG/JPEG textures, cameras, basic UsdLux lights, animation time samples, AR anchoring, and 64-byte aligned stored USDZ packaging |
| `USDZExporter~Options` | `USDZExporter.Options`, `USDZExporter.AR` | `ThreeExporters` | done | Texture size, visibility, AR anchoring, Quick Look texture compatibility, animation clips and frame rate; typed nested anchoring settings |
| `USDZExporter~OnDone` / `OnError` | `parse` closure overloads, `parseAsync(_:_:)` | `ThreeExporters` | done | Callbacks run synchronously on the main actor; `parseAsync` returns archive `Data` |
| `USDZExporter` texture utils | `USDZTextureUtils` | `ThreeExporters` | done | Decompression hook for `CompressedTexture` inputs; assign through `setTextureUtils(_:)` |
| `USDZExporter` errors | `USDZExportError` | `ThreeExporters` | done | Typed errors for compressed textures without utils, invalid image data, unsupported image sources, encoding failures, and archive size limits |
| `EXRExporter` | `EXRExporter` | `ThreeExporters` | done | Scanline OpenEXR writer from `FloatType`/`HalfFloatType` RGBA `DataTexture` inputs with `FloatType`/`HalfFloatType` output, vertical flip, and NONE/RLE/ZIPS/ZIP compression |
| `EXRExporter~Options` | `EXRExporter.Options`, `EXRCompression`, `NO_COMPRESSION`, `RLE_COMPRESSION`, `ZIPS_COMPRESSION`, `ZIP_COMPRESSION`, `PIZ_COMPRESSION` | `ThreeExporters` | done | Output type, compression method, and texture index; compatibility constants keep the  names |
| `EXRExporter` errors | `EXRExportError` | `ThreeExporters` | done | Typed errors for unsupported inputs, texture type/format mismatches, invalid data and dimensions, unsupported output types, and PIZ requests |
| `DRACOExporter` | `DRACOExporter` | `ThreeExporters` | planned | Requires a pure-Swift Draco geometry encoder (Edgebreaker or sequential mesh and point cloud coding with attribute quantization); intentionally omitted rather than shipping a stub that cannot produce valid `.drc` buffers |
| `THREE.Controls` | `Controls` | `ThreeCore` | done | Base class over platform-neutral pointer elements |
| Controls pointer input | `ControlsPointerEvent` | `ThreeControls` | done | Sendable pointer value with pointer id, type, positions, button, buttons, modifiers, and movement deltas |
| Pointer kind values | `ControlsPointerType` | `ThreeControls` | done | `.mouse`, `.pen`, `.touch` |
| Controls wheel input | `ControlsWheelEvent` | `ThreeControls` | done | Sendable wheel value with position, deltas, mode, and modifiers |
| Wheel delta units | `ControlsWheelDeltaMode` | `ThreeControls` | done | `.pixel`, `.line`, `.page` |
| Controls key input | `ControlsKeyEvent` | `ThreeControls` | done | Sendable key value with key, code, and modifiers |
| Controls viewport rectangle | `ControlsRect` | `ThreeControls` | done | `left`, `top`, `width`, `height`; shared by hosts and control handlers |
| Controls DOM adapter | `ControlsHost` | `ThreeControls` | done | Supplies viewport bounds, cursor style, pointer capture, and pointer lock requests |
| Mouse action values | `ControlsMouseAction` | `ThreeControls` | done | `.rotate`, `.dolly`, `.pan` raw values for `Controls.MouseButtons` |
| Touch action values | `ControlsTouchAction` | `ThreeControls` | done | `.rotate`, `.pan`, `.dollyPan`, `.dollyRotate` raw values for `Controls.TouchButtons` |
| Arcball mouse bindings | `ArcballMouseAction` | `ThreeControls` | done | `operation` (`PAN`/`ROTATE`/`ZOOM`/`FOV`), `mouse` button or `"WHEEL"` string, and optional `CTRL`/`SHIFT` modifier |
| Abort support | `AbortController` | `ThreeCore` | done | Loader request cancellation controller |
| Abort support | `AbortSignal` | `ThreeCore` | done | Cancellation signal with `aborted` state |
| `TypedArray` storage | `TypedArray` | `ThreeCore` | done | Typed numeric array view over shared bytes |
| `ArrayBuffer` storage | `TypedArrayBuffer` | `ThreeCore` | done | Sendable shared byte buffer with mutex protection |
| `THREE.StaticDrawUsage` etc. | `Usage` | `ThreeCore` | done | Enum plus top-level compatibility constants |
| `attribute.updateRanges` entries | `UpdateRange` | `ThreeCore` | done | `start`/`count` value type |
| `Uniform` cloneable values | `UniformValue` | `ThreeCore` | done | Protocol for cloning uniform payloads |
| Texture filters | `TextureFilter` | `ThreeCore` | done | Shared render-target/file filter enum plus top-level constants |
| Texture wrapping | `TextureWrapping` | `ThreeCore` | done | Shared wrapping enum plus top-level constants |
| Texture formats | `TextureFormat` | `ThreeCore` | done | Shared pixel format enum plus top-level constants |
| Texture data types | `TextureDataType` | `ThreeCore` | done | Shared component type enum plus top-level constants |
| Texture mappings | `TextureMapping` | `ThreeCore` | done | Shared mapping enum plus top-level constants |
| `THREE.Event` payload | `Event` | `ThreeCore` | done | Event type, target, details dictionary, typed accessors |
| Event listener token | `EventListener` | `ThreeCore` | done | Callable listener wrapper used for identity and removal |
| `THREE.InstancedBufferGeometry` | `InstancedBufferGeometry` | `ThreeGeometries` | done | `instanceCount` defaults to infinity; `isInstancedBufferGeometry` |
| Geometry attribute dictionary values | `GeometryAttribute` | `ThreeGeometries` | done | `@MainActor` protocol conformed by `BufferAttribute` and `InterleavedBufferAttribute` |
| `BufferGeometry.groups` entries | `GeometryGroup` | `ThreeGeometries` | done | `start`, `count`, `materialIndex` value type |
| `BufferGeometry.drawRange` | `DrawRange` | `ThreeGeometries` | done | `start` is `Int`; `count` is `Float` with default infinity |
| BufferGeometry raycast face | `BufferGeometry.Face` | `ThreeGeometries` | done | Sendable `RaycastFace` payload with vertex indices, normal, material index |
| `THREE.CapsuleGeometry` | `CapsuleGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isCapsuleGeometry` |
| `THREE.CircleGeometry` | `CircleGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isCircleGeometry` |
| `THREE.ConeGeometry` | `ConeGeometry` | `ThreeGeometries` | done | Extends `CylinderGeometry`; `isConeGeometry` |
| `THREE.CylinderGeometry` | `CylinderGeometry` | `ThreeGeometries` | done | Torso and cap groups, typed `Parameters`, `isCylinderGeometry` |
| `THREE.DodecahedronGeometry` | `DodecahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isDodecahedronGeometry` |
| `THREE.EdgesGeometry` | `EdgesGeometry` | `ThreeGeometries` | done | Threshold angle edge extraction, `isEdgesGeometry` |
| `THREE.IcosahedronGeometry` | `IcosahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isIcosahedronGeometry` |
| `THREE.OctahedronGeometry` | `OctahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isOctahedronGeometry` |
| `THREE.PlaneGeometry` | `PlaneGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isPlaneGeometry` |
| `THREE.PolyhedronGeometry` | `PolyhedronGeometry` | `ThreeGeometries` | done | Subdivision and UV seam correction, `isPolyhedronGeometry` |
| `THREE.RingGeometry` | `RingGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isRingGeometry` |
| `THREE.SphereGeometry` | `SphereGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isSphereGeometry` |
| `THREE.TetrahedronGeometry` | `TetrahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isTetrahedronGeometry` |
| `THREE.TorusGeometry` | `TorusGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isTorusGeometry` |
| `THREE.TorusKnotGeometry` | `TorusKnotGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isTorusKnotGeometry` |
| `THREE.WireframeGeometry` | `WireframeGeometry` | `ThreeGeometries` | done | Deduplicated edges, `isWireframeGeometry` |
| `THREE.ExtrudeGeometry` | `ExtrudeGeometry` | `ThreeGeometries` | done | Typed `Parameters`/`Options`, bevels, steps, depth, `extrudePath`, `WorldUVGenerator`; `isExtrudeGeometry` |
| `THREE.LatheGeometry` | `LatheGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isLatheGeometry` |
| `THREE.ShapeGeometry` | `ShapeGeometry` | `ThreeGeometries` | done | Single shape or array groups, typed `Parameters`, `isShapeGeometry` |
| `THREE.TubeGeometry` | `TubeGeometry` | `ThreeGeometries` | done | `Curve<Vector3>` path, Frenet frames, typed `Parameters`, `isTubeGeometry` |
| `THREE.ShapeUtils` | `ShapeUtils` | `ThreeGeometries` | done | `area`, `isClockWise`, `removeDupEndPts`, `addContour`, `triangulateShape` |
| `THREE.Earcut` | `Earcut` | `ThreeGeometries` | done | Static `triangulate(_:_:_:)` pure-Swift ear clipping |
| `ExtrudeGeometry~Options` / `WorldUVGenerator` | `ExtrudeGeometry.Options`, `ExtrudeGeometry.UVGenerator`, `WorldUVGenerator` | `ThreeGeometries` | done | Typed options struct, UV generator protocol, and world-space UV generator |
| `THREE.Curve` | `Curve<Point: CurvePoint>` | `ThreeCurves` | done | `@MainActor` generic base; `Point` is `Vector2` or `Vector3`; `computeFrenetFrames` is available on `Curve<Vector3>` |
| Curve return point type | `CurvePoint` | `ThreeCurves` | done | Protocol requiring point ops; `Vector2` and `Vector3` conform |
| `Curve#computeFrenetFrames` result object | `FrenetFrames` | `ThreeCurves` | done | Sendable struct with `tangents`, `normals`, and `binormals` arrays |
| `THREE.CurvePath` | `CurvePath<Point: CurvePoint>` | `ThreeCurves` | done | `@MainActor` class; `add`, `closePath`, `getPoint`, `getLength`, `getCurveLengths`, `updateArcLengths`, `getPoints`, `getSpacedPoints`, `toJSON`/`fromJSON` |
| `THREE.Path` | `Path` | `ThreeCurves` | done | `CurvePath<Vector2>` subclass; Canvas-style path commands, arcs, ellipses, splines, `currentPoint` |
| `THREE.Shape` | `Shape` | `ThreeCurves` | done | `Path` subclass with `uuid`, `holes`, `getPointsHoles`, and nested `Shape.ExtractPoints` |
| `THREE.ShapePath` | `ShapePath` | `ThreeCurves` | done | Holds `Color`, `subPaths`, `currentPath`, `userData`, and converts paths to shapes with nonzero/evenodd fill rules via `userData.style.fillRule` |
| `THREE.Interpolations`, `CatmullRom`, `QuadraticBezier`, `CubicBezier` | `Interpolations` | `ThreeCurves` | done | Static spline and Bezier functions |
| `THREE.Curves` namespace | `Curves` | `ThreeCurves` | done | Nested type aliases for all built-in curve classes; internal type-name registry used by `CurvePath.fromJSON` |
| `THREE.ArcCurve` | `ArcCurve` | `ThreeCurves` | done | `EllipseCurve` subclass with `isArcCurve` |
| `THREE.CatmullRomCurve3` | `CatmullRomCurve3` | `ThreeCurves` | done | `closed`, `tension`, and `CurveType` enum (`centripetal`, `chordal`, `catmullrom`) |
| `THREE.CubicBezierCurve` | `CubicBezierCurve` | `ThreeCurves` | done | 2D cubic Bezier with `v0`...`v3` |
| `THREE.CubicBezierCurve3` | `CubicBezierCurve3` | `ThreeCurves` | done | 3D cubic Bezier with `v0`...`v3` |
| `THREE.EllipseCurve` | `EllipseCurve` | `ThreeCurves` | done | Center, radii, angles, clockwise flag, and rotation |
| `THREE.LineCurve` | `LineCurve` | `ThreeCurves` | done | 2D line segment with direct tangent methods |
| `THREE.LineCurve3` | `LineCurve3` | `ThreeCurves` | done | 3D line segment with direct tangent methods |
| `THREE.QuadraticBezierCurve` | `QuadraticBezierCurve` | `ThreeCurves` | done | 2D quadratic Bezier with `v0`...`v2` |
| `THREE.QuadraticBezierCurve3` | `QuadraticBezierCurve3` | `ThreeCurves` | done | 3D quadratic Bezier with `v0`...`v2` |
| `THREE.SplineCurve` | `SplineCurve` | `ThreeCurves` | done | 2D Catmull-Rom spline through a point list |
| `THREE.Node` | `Node` | `ThreeNodes` | done | `@MainActor` base graph node with IDs, version/cache keys, traversal, update callbacks, build/generate; `NodeUpdateType`, `NodeShaderStage`, `NodeAccess`, `NodeType`, and `NodeBuildStage` constants exposed as Swift enums/namespaces |
| `THREE.NodeBuilder` | `NodeBuilder` | `ThreeNodes` | done | MSL code generator for vertex/fragment entry points, uniform struct layout and packing, varying/attribute bindings, texture/sampler declarations, user functions, conditionals, loops, structs, and diagnostics; `NodeShaderProgram`, `NodeUniformLayout`, `NodeUniformField`, `NodeUniformBinding`, `NodeTextureBinding`, `NodeBuiltinUniforms` describe generated programs |
| `THREE.NodeFrame`, `THREE.NodeCache`, `THREE.NodeCode`, `THREE.NodeError` | `NodeFrame`, `NodeCache`, `NodeCode`, `NodeError` | `ThreeNodes` | done | Frame update scheduling, per-build node data cache, native code entries, and typed build diagnostic errors |
| `THREE.NodeUniform`, `THREE.NodeVar`, `THREE.NodeVarying`, `THREE.NodeAttribute` | `NodeUniform`, `NodeVar`, `NodeVarying`, `NodeAttribute` | `ThreeNodes` | done | Value descriptors for generated uniform, variable, varying, and attribute metadata |
| `THREE.NodeFunction`, `THREE.NodeFunctionInput`, `THREE.NodeParser` | `NodeFunction`, `NodeFunctionInput`, `NodeParser` | `ThreeNodes` | done | Native function base, input descriptors, and parser base hook; concrete `GLSLNodeParser`/`GLSLNodeFunction` remain planned |
| `THREE.StructType`, `THREE.StructTypeNode`, `THREE.StructNode`, `THREE.OutputStructNode` | `StructType`, `StructTypeNode`, `StructNode`, `OutputStructNode` | `ThreeNodes` | done | Structure member declarations, structure value construction via declared variables, and output structure emission |
| `THREE.TempNode` | `TempNode` | `ThreeNodes` | done | Base node for default-value nodes |
| `THREE.ConstNode` | `ConstNode` | `ThreeNodes` | done | Constant literals; additive typed convenience nodes `FloatNode`, `IntNode`, `UIntNode`, `BoolNode`, `ColorNode`, `Matrix3Node`, `Matrix4Node` |
| `THREE.ColorNode`, vector nodes | `ColorNode`, `Vector2Node`, `Vector3Node`, `Vector4Node` | `ThreeNodes` | done | Swift value constructors for color and float vectors with component-node support; additive names over Three.js value types |
| `THREE.UniformNode`, `THREE.UniformGroupNode` | `UniformNode`, `UniformGroupNode`, `UniformGroups` | `ThreeNodes` | done | Value-backed uniforms updated by `setValue`; groups `frameGroup()`, `renderGroup()`, `objectGroup()`, `uniformGroup(_:order:updateType:)`, `sharedUniformGroup(_:order:updateType:)` |
| `THREE.VarNode` | `VarNode` | `ThreeNodes` | done | Mutable/read-only declarations via `toVar(_:)`/`toConst(_:)`; variables are declared once per stage |
| `THREE.AssignNode` | `AssignNode` | `ThreeNodes` | done | Assignment statements and `assign`, `addAssign`, `subAssign`, `mulAssign`, `divAssign`, `modAssign` methods |
| `THREE.InputNode` | `InputNode` | `ThreeNodes` | done | Base input value node with inferred type and precision metadata |
| `THREE.AttributeNode`, `THREE.VertexColorNode` | `AttributeNode`, `VertexColorNode` | `ThreeNodes` | done | Vertex attributes for `position`, `normal`, `uv`, and `color` with vertex/fragment stage mapping; unsupported attribute names report diagnostics |
| `THREE.PropertyNode`, `THREE.ParameterNode` | `PropertyNode`, `ParameterNode` | `ThreeNodes` | done | Named shared shader properties and function parameter placeholders |
| `THREE.VaryingNode` | `VaryingNode` | `ThreeNodes` | done | Custom interpolated varyings; fixed position/normal/UV/color varyings are generated for all node materials |
| `THREE.StackNode`, `THREE.ContextNode`, `THREE.SubBuildNode` | `StackNode`, `ContextNode`, `SubBuildNode` | `ThreeNodes` | done | Ordered statement lists and context/sub-build passthrough nodes |
| `THREE.BypassNode` | `BypassNode` | `ThreeNodes` | done | Side-effect node evaluated before a value node |
| `THREE.ConvertNode` | `ConvertNode` | `ThreeNodes` | done | Type conversion with overload matching; `convert(_:_:)` and `toFloat`/`toInt`/`toUint`/`toBool`/`toVec2`/`toVec3`/`toVec4`/`toColor` methods |
| `THREE.OperatorNode` | `OperatorNode` | `ThreeNodes` | done | Arithmetic, comparison, logical, and bitwise operators with vector/matrix type promotion; chainable Swift methods |
| `THREE.MathNode` | `MathNode` | `ThreeNodes` | done | Shader math functions including trig, exp/log, sqrt, normalize/length/dot/cross/distance, mix/clamp/saturate, step/smoothstep, reflect/refract, matrix helpers, and derivatives; free functions and Node methods |
| `THREE.ConditionalNode` | `ConditionalNode` | `ThreeNodes` | done | `select`/`cond` ternary conditions and `.select`; `ConditionalNode` emits MSL ternary expressions |
| `THREE.SplitNode`, `THREE.MemberNode` | `SplitNode`, `MemberNode` | `ThreeNodes` | done | Swizzle extraction (`.xyz`, `.rgb`, `.x` properties and `split(_:)`) and structure member access (`get(_:)`) |
| `THREE.LoopNode`, `THREE.IfNode`, `THREE.ExpressionNode`, `THREE.DiscardNode` | `LoopNode`, `IfNode`, `ExpressionNode`, `DiscardNode` | `ThreeNodes` | done | Statement loops/ifs for functions, raw expressions, and fragment discard |
| `THREE.CodeNode`, `THREE.FunctionNode`, `THREE.FunctionCallNode` | `CodeNode`, `FunctionNode`, `FunctionCallNode` | `ThreeNodes` | done | Node-graph user functions (`Fn`), native MSL function templates, function calls with uniform/texture/context parameters, and code nodes |
| `THREE.TextureNode` | `TextureNode` | `ThreeNodes` | done | 2D texture sampling declares texture/sampler bindings and returns vec4 samples; level/bias/grad/compare/cube/3D variants planned |
| `THREE.UVNode`, `THREE.PositionNode`, `THREE.NormalNode`, `THREE.CameraNode`, `THREE.ModelNode`, `THREE.FrontFacingNode` | `UVNode`, `PositionNode`, `NormalNode`, `CameraNode`, `ModelNode`, `FrontFacingNode` | `ThreeNodes` | done | TSL accessors for UV, local/world/view position and normal, camera position/matrices, model matrices/position/direction/scale, and fragment facing |
| `THREE.TSL` | `TSL` | `ThreeNodes` | done | Free function surface (`float`, `int`, `uint`, `bool`, `vec2/3/4`, `ivec`/`uvec`, `mat2/3/4`, `color`, `uniform`, `attribute`, `uv`, position/normal/camera/model accessors, `texture`, `sampler`, `varying`, `property`, `convert`, `split`, `select`, `cond`, `Fn`, `If`, `Loop`, math functions), Node methods, swizzle properties, and `TSL` constants |
| `NodeMaterial`, `MeshBasicNodeMaterial` | `NodeMaterial`, `MeshBasicNodeMaterial` | `ThreeNodes` | done | Unlit node material with `colorNode`, `opacityNode`, `positionNode`, `vertexNode`, `fragmentNode`, `alphaTest`, alpha testing, map/vertex-color defaults, and `MetalRenderer` integration; `normalNode` is stored for future lit materials |
| Swizzle property surface | `.x`, `.y`, `.z`, `.w`, `.r`, `.g`, `.b`, `.a`, `.xy`, `.xz`, `.yz`, `.xyz`, `.rgb`, `.rgba`, `.st`, `split(_:)` | `ThreeNodes` | done | Swift properties replace the JavaScript prototype swizzle getters; arbitrary swizzles use `split(_:)` |
| Remaining node materials (`MeshStandardNodeMaterial`, `MeshPhysicalNodeMaterial`, `MeshLambertNodeMaterial`, `MeshPhongNodeMaterial`, `MeshToonNodeMaterial`, `MeshMatcapNodeMaterial`, `MeshNormalNodeMaterial`, `PointsNodeMaterial`, `LineBasicNodeMaterial`, `LineDashedNodeMaterial`, `SpriteNodeMaterial`, `ShadowNodeMaterial`, `VolumeNodeMaterial`, `Line2NodeMaterial`, `MeshSSSNodeMaterial`, `NodeMaterialInstance`) | — | `ThreeNodes` | planned | Standard/physical/lambert/phong/toon/matcap/normal/points/line/dashed/sprite/shadow/volume/line2/SSS node materials are not ported yet |
| `src/nodes/math` remaining classes (`BitcastNode`, `BitcountNode`, `Hash`, `PackFloatNode`, `Packed4x8IntegerNode`, `UnpackFloatNode`, `TriNoise3D`, node `MathUtils`) | — | `ThreeNodes` | planned | Bit manipulation, hashing, packing, and noise nodes are not ported yet |
| `src/nodes/accessors` remaining classes (`Arrays`, `BufferAttributeNode`, `BufferNode`, `BuiltinNode`, `ClippingNode`, `CubeTextureNode`, `Instance`, `Lights`, `MaterialNode`, `MaterialProperties`, `MaterialReferenceNode`, `ModelViewProjectionNode`, `Morph`, `Object3DNode`, `PointUVNode`, `ReferenceAttributeNode`, `ReferenceBaseNode`, `ReferenceElementNode`, `ReferenceNode`, `RendererReferenceNode`, `SceneProperties`, `Skinning`, `StorageBufferNode`, `StorageTexture3DNode`, `StorageTextureNode`, `Tangent`, `TangentUtils`, `Texture3DNode`, `TextureBicubic`, `TextureSizeNode`, `UniformArrayNode`, `UserDataNode`, `VelocityNode`) | — | `ThreeNodes` | planned | Storage buffers, arrays, skinning/morph/clipping/instancing/tangent/bitangent/cube/3D texture and reference/material accessors are not ported yet |
| `src/nodes/display` remaining classes (`BlendModes`, `BumpMapNode`, `ColorAdjustment`, `ColorSpaceFunctions`, `ColorSpaceNode`, `NormalMapNode`, `PassNode`, `PremultiplyAlphaFunctions`, `RenderOutputNode`, `ScreenNode`, `ToneMappingFunctions`, `ToneMappingNode`, `ToonOutlinePassNode`, `ViewportDepthNode`, `ViewportDepthTextureNode`, `ViewportSharedTextureNode`, `ViewportTextureNode`) | — | `ThreeNodes` | planned | Display/post-processing, color-space, tone-mapping, normal/bump map, and viewport nodes are not ported yet |
| `src/nodes/utils` remaining classes (`ArrayElementNode`, `CubeMapNode`, `DebugNode`, `EquirectUV`, `EventNode`, `FlipNode`, `FunctionOverloadingNode`, `JoinNode`, `MatcapUV`, `MaxMipLevelNode`, `Oscillators`, `Packing`, `PostProcessingUtils`, `RTTNode`, `ReflectorNode`, `Remap`, `RotateNode`, `SampleNode`, `SetNode`, `SpriteSheetUV`, `SpriteUtils`, `StorageArrayElementNode`, `Timer`, `TriplanarTextures`, `UVUtils`, `ViewportUtils`) | — | `ThreeNodes` | planned | Utility nodes for packing, remapping, rotating, sprites, textures, timers, RTT, reflectors, and event/debug helpers are not ported yet |
| `src/nodes/lighting`, `src/nodes/functions` lighting models (`AONode`, `AmbientLightNode`, `AnalyticLightNode`, `BasicEnvironmentNode`, `BasicLightMapNode`, `DirectionalLightNode`, `EnvironmentNode`, `HemisphereLightNode`, `IESSpotLightNode`, `IrradianceNode`, `LightProbeNode`, `LightUtils`, `LightingContextNode`, `LightingNode`, `LightsNode`, `PointLightNode`, `PointShadowNode`, `ProjectorLightNode`, `RectAreaLightNode`, `ShadowBaseNode`, `ShadowFilterNode`, `ShadowNode`, `SpotLightNode`, `BasicLightingModel`, `PhongLightingModel`, `PhysicalLightingModel`, `ShadowMaskModel`, `ToonLightingModel`, `VolumetricLightingModel`, BSDF functions, `getAlphaHashThreshold`, `getGeometryRoughness`, `getParallaxCorrectNormal`, `getRoughness`, `getShIrradianceAt`) | — | `ThreeNodes` | planned | Lighting node models, shadow nodes, and BSDF functions are not wired to `NodeMaterial` yet; node materials currently render unlit |
| `src/nodes/gpgpu`, `src/nodes/materialx`, `src/nodes/pmrem`, `src/nodes/procedural`, `src/nodes/shapes`, `src/nodes/fog`, `src/nodes/geometry`, `src/nodes/core` remaining classes (`ArrayNode`, `IndexNode`, `IsolateNode`, `LightingModel`, `MRTNode`, `OverrideContextNode`, `InspectorNode`, `StackTrace`, `AtomicFunctionNode`, `BarrierNode`, `ComputeBuiltinNode`, `ComputeNode`, `SubgroupFunctionNode`, `WorkgroupInfoNode`, `PMREMNode`, `PMREMUtils`, `Checker`, `Shapes`, `Fog`, `RangeNode`, MaterialX nodes) | — | `ThreeNodes` | planned | Compute, storage, MRT, fog, shape, range, procedural, PMREM, and MaterialX node systems are not ported yet |
| `src/nodes/parsers` (`GLSLNodeParser`, `GLSLNodeFunction`) | — | `ThreeNodes` | planned | Node function parsers for GLSL source remain planned; `NodeParser` base and native MSL function templates are available |
| `NodeLoader`, `NodeMaterialLoader`, `NodeObjectLoader` | — | `ThreeLoaders` | planned | Loader support for node graphs and node materials is planned with `ThreeNodes` |

| `THREE.CullFaceNone`, `CullFaceBack`, `CullFaceFront`, `CullFaceFrontBack` | `CullFace`, compatibility constants | `ThreeMaterials` | done | Face culling constants matching Three.js raw values |
| `THREE.MOUSE`, `THREE.TOUCH` | `MOUSE`, `TOUCH` | `ThreeCore` | done | Mouse button/action and touch action constants matching Three.js raw values |

| CurveExtras (`examples/jsm/curves/CurveExtras.js`) | `CinquefoilKnot`, `DecoratedTorusKnot4a`, `DecoratedTorusKnot4b`, `DecoratedTorusKnot5a`, `DecoratedTorusKnot5c`, `FigureEightPolynomialKnot`, `GrannyKnot`, `HeartCurve`, `HelixCurve`, `KnotCurve`, `TorusKnot`, `TrefoilKnot`, `TrefoilPolynomialKnot`, `VivianiCurve` | `ThreeCurves` | done | 14 parametric knot and heart curves matching upstream formulas and default scales |

| `ImprovedNoise`, `Capsule`, `Lut`, `ColorMapKeywords`, `ColorMapStop` | `ImprovedNoise`, `Capsule`, `Lut`, `ColorMapKeywords`, `ColorMapStop` | `ThreeMath` | done | Perlin improved noise, capsule geometry/box intersection helpers, and color lookup tables with built-in and custom color maps |

| `BoxLineGeometry`, `ParametricGeometry`, `AnimationClipCreator`, `RectAreaLightHelper` | `BoxLineGeometry`, `ParametricGeometry`, `AnimationClipCreator`, `RectAreaLightHelper` | `ThreeGeometries` / `ThreeAnimation` / `ThreeHelpers` | done | Box wireframe geometry, parametric surface geometry (closure returns `Vector3`), procedural clip factory, and rectangular area light helper |

| `SPLATLoader`, `GaussianSplatUtils` | `SPLATLoader`, `GaussianSplatUtils` | `ThreeLoaders` | done | Fixed-width `.splat` Gaussian splat decoding and shared covariance, color, and spherical harmonics helpers |

| `VertexNormalsHelper`, `VertexTangentsHelper` | `VertexNormalsHelper`, `VertexTangentsHelper` | `ThreeHelpers` | done | Per-vertex normal and tangent line helpers with geometry transform updates and dispose |

| `MeshSurfaceSampler` | `MeshSurfaceSampler` | `ThreeObjects` | done | Weighted mesh surface sampling with deterministic random generators and normal/color/UV interpolation |

| `BasicShader`, `BrightnessContrastShader`, `HueSaturationShader`, `KaleidoShader`, `LuminosityShader`, `SepiaShader` | `BasicShader`, `BrightnessContrastShader`, `HueSaturationShader`, `KaleidoShader`, `LuminosityShader`, `SepiaShader` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for basic, brightness/contrast, hue/saturation, kaleido, luminosity, and sepia effects |

| `BleachBypassShader`, `BlendShader`, `ColorifyShader`, `ExposureShader`, `MirrorShader`, `HorizontalBlurShader`, `VerticalBlurShader`, `UnpackDepthRGBAShader` | `BleachBypassShader`, `BlendShader`, `ColorifyShader`, `ExposureShader`, `MirrorShader`, `HorizontalBlurShader`, `VerticalBlurShader`, `UnpackDepthRGBAShader` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for bleach bypass, blend, colorify, exposure, mirror, separable blur, and depth unpack effects |

| `ACESFilmicToneMappingShader`, `DOFMipMapShader`, `DigitalGlitch`, `NormalMapShader`, `TriangleBlurShader`, `WaterRefractionShader` | `ACESFilmicToneMappingShader`, `DOFMipMapShader`, `DigitalGlitch`, `NormalMapShader`, `TriangleBlurShader`, `WaterRefractionShader` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for ACES tone mapping, DOF mipmaps, digital glitch, tangent normal maps, triangle blur, and water refraction effects |

| Objective-C compatibility | `TSWObject3D`, `TSWScene`, `TSWPerspectiveCamera`, `TSWGeometry`, `TSWBoxGeometry`, `TSWSphereGeometry`, `TSWMaterial`, `TSWMeshStandardMaterial`, `TSWMeshBasicMaterial`, `TSWMesh`, `TSWAmbientLight`, `TSWDirectionalLight`, `TSWPointLight`, `TSWMetalHost`, `TSWOffscreenRenderer` | `ThreeObjC` | done | `@objc` facade over scenes, nodes, perspective camera, geometries, materials, lights, live Metal host, and offscreen PNG renderer; runnable Objective-C example in `Examples/ObjectiveC` |

| `FocusShader`, `FreiChenShader`, `DepthLimitedBlurShader`, `BlurShaderUtils` | `FocusShader`, `FreiChenShader`, `DepthLimitedBlurShader`, `BlurShaderUtils` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for focus blur, Frei-Chen edges, and depth-limited blur, plus Gaussian kernel sampling helpers |

| `PackedSphericalHarmonicsBand` | `PackedSphericalHarmonicsBand` | `ThreeLoaders` | done | Packed uint32 spherical harmonics band value with byte view |

| `SortUtils`, `CameraUtils` | `SortUtils`, `CameraUtils` | `ThreeCore`, `ThreeObjects` | done | Stable radix sorting for unsigned 32-bit keys; perspective camera corner framing |

| `GeometryUtils` | `GeometryUtils` | `ThreeGeometries` | done | Hilbert 2D/3D curves and Gosper island generator |

| `FlakesTexture` | `FlakesTexture` | `ThreeTextures` | done | Random flake normal-map image generator on `CGContextCanvas` |

| `ParametricFunctions` | `ParametricFunctions` | `ThreeGeometries` | done | Klein bottle, plane, Möbius strip, and volumetric Möbius strip functions |
