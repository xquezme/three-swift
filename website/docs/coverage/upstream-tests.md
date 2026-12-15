---
title: Upstream Test Coverage
sidebar_label: Upstream Tests
description: Migration status of all 269 three.js r187 upstream test files against Swift Testing suites.
sidebar_position: 3
---

Snapshot: 269 upstream test files from `test/unit/**/*.tests.js`.

## Status legend

- `migrated` — a Swift Testing suite covers the upstream test file's class and primary behavior.
- `partially migrated` — a Swift suite covers part of the class or behavior; the missing slice is listed in the notes.
- `native-only equivalent` — the upstream behavior is covered by a native Swift suite under a different name, because the Metal path replaces the upstream implementation.
- `planned` — no Swift test suite covers this upstream test file yet.

## Swift test files

Paths are relative to `Tests/`. Test support files are omitted.

## Summary

| Status | Test files |
|---|---:|
| `migrated` | 197 |
| `partially migrated` | 4 |
| `native-only equivalent` | 5 |
| `planned` | 63 |
| **Total** | **269** |

| Area | Test files |
|---|---:|
| `addons` | 24 |
| `src` | 244 |
| `tsl` | 1 |
| **Total** | **269** |

## Mapping

| Upstream test path | Area / class | Swift test file(s) | Status | Notes |
|---|---|---|---|---|
| `addons/curves/NURBSCurve.tests.js` | addons/curves / NURBSCurve | — | planned | NURBS addon is not ported. |
| `addons/exporters/EXRExporter.tests.js` | addons/exporters / EXRExporter | `ThreeExportersTests/EXRExporterTests.swift` | migrated | Scanline OpenEXR output, compression modes, and ImageIO validation covered. |
| `addons/exporters/OBJExporter.tests.js` | addons/exporters / OBJExporter | `ThreeExportersTests/OBJExporterTests.swift` | migrated | Text OBJ export covered. |
| `addons/exporters/USDZExporter.tests.js` | addons/exporters / USDZExporter | `ThreeExportersTests/USDZExporterTests.swift` | migrated | USDZ packaging, USDA output, textures, materials, cameras, lights, and animations covered. |
| `addons/lighting/LightMapper.tests.js` | addons/lighting / LightMapper | — | planned | LightMapper addon is not ported. |
| `addons/loaders/FBXLoader.tests.js` | addons/loaders / FBXLoader | `ThreeLoadersTests/FBXLoaderTests.swift` | migrated | Binary and ASCII FBX hierarchy, geometry, materials, and transform animations covered. |
| `addons/loaders/GLTFLoader.tests.js` | addons/loaders / GLTFLoader | `ThreeLoadersTests/GLTFLoaderTests.swift` | partially migrated | Core glTF/GLB, accessors, materials, skins, cameras, lights, animations, and KTX2/Draco/meshopt plugin hook wiring covered; advanced physical-material extension cases remain deferred. |
| `addons/loaders/GaussianSplatPLYLoader.tests.js` | addons/loaders / GaussianSplatPLYLoader | — | planned | Addon loader is not ported yet. |
| `addons/loaders/HDRLoader.tests.js` | addons/loaders / HDRLoader | `ThreeLoadersTests/HDRLoaderTests.swift` | migrated | Radiance HDR parsing and deprecated RGBELoader alias covered. |
| `addons/loaders/KSPLATLoader.tests.js` | addons/loaders / KSPLATLoader | — | planned | Addon loader is not ported yet. |
| `addons/loaders/MaterialXLoader.tests.js` | addons/loaders / MaterialXLoader | — | planned | Addon loader is not ported yet. |
| `addons/loaders/SPLATLoader.tests.js` | addons/loaders / SPLATLoader | — | planned | Addon loader is not ported yet. |
| `addons/loaders/SPZLoader.tests.js` | addons/loaders / SPZLoader | — | planned | Addon loader is not ported yet. |
| `addons/loaders/USDLoader.tests.js` | addons/loaders / USDLoader | `ThreeLoadersTests/USDZLoaderTests.swift` | migrated | ASCII USDA layers, USDZ packages, and the deprecated USDZLoader alias covered; typed error paths included. |
| `addons/math/ColorConverter.tests.js` | addons/math / ColorConverter | `ThreeMathTests/ColorConverterTests.swift` | migrated | Upstream HSV set/get cases, achromatic colors, primary colors, clamping, hue wrapping, round trips, and working color space behavior covered. |
| `addons/math/ColorSpaces.tests.js` | addons/math / ColorSpaces | `ThreeMathTests/ColorSpacesTests.swift` | migrated | Display P3, linear Display P3, linear Rec.2020 conversions/styles, and extended sRGB definition covered. |
| `addons/math/Octree.tests.js` | addons/math / Octree | — | planned | Octree addon is not ported. |
| `addons/postprocessing/GTAOPass.tests.js` | addons/postprocessing / GTAOPass | — | planned | GTAOPass is not ported. |
| `addons/tsl/ClusteredLightsNode.tests.js` | addons/tsl / ClusteredLightsNode | — | planned | Node/TSL lighting is not ported. |
| `addons/tsl/WebGLNodesHandler.tests.js` | addons/tsl / WebGLNodesHandler | — | planned | Node/TSL renderer handler is not ported. |
| `addons/utils/BufferGeometryUtils.tests.js` | addons/utils / BufferGeometryUtils | — | planned | BufferGeometryUtils addon is not ported. |
| `addons/utils/ColorUtils.tests.js` | addons/utils / ColorUtils | `ThreeMathTests/ColorUtilsTests.swift` | migrated | Kelvin clamping, 1900K candle, 6500K daylight, and 10000K blue-sky behavior covered. |
| `addons/utils/GaussianSplatUtils.tests.js` | addons/utils / GaussianSplatUtils | — | planned | Gaussian splat utilities are not ported. |
| `addons/utils/unwrapUVs.tests.js` | addons/utils / unwrapUVs | — | planned | unwrapUVs addon is not ported. |
| `src/animation/AnimationAction.tests.js` | src/animation / AnimationAction | `ThreeAnimationTests/AnimationActionTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/AnimationClip.tests.js` | src/animation / AnimationClip | `ThreeAnimationTests/AnimationClipTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/AnimationMixer.tests.js` | src/animation / AnimationMixer | `ThreeAnimationTests/AnimationMixerTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/AnimationObjectGroup.tests.js` | src/animation / AnimationObjectGroup | `ThreeAnimationTests/AnimationObjectGroupTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/KeyframeTrack.tests.js` | src/animation / KeyframeTrack | `ThreeAnimationTests/KeyframeTrackTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/PropertyBinding.tests.js` | src/animation / PropertyBinding | `ThreeAnimationTests/PropertyBindingTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/tracks/BooleanKeyframeTrack.tests.js` | src/animation/tracks / BooleanKeyframeTrack | `ThreeAnimationTests/BooleanKeyframeTrackTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/tracks/ColorKeyframeTrack.tests.js` | src/animation/tracks / ColorKeyframeTrack | `ThreeAnimationTests/ColorKeyframeTrackTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/tracks/NumberKeyframeTrack.tests.js` | src/animation/tracks / NumberKeyframeTrack | `ThreeAnimationTests/NumberKeyframeTrackTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/tracks/QuaternionKeyframeTrack.tests.js` | src/animation/tracks / QuaternionKeyframeTrack | `ThreeAnimationTests/QuaternionKeyframeTrackTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/tracks/StringKeyframeTrack.tests.js` | src/animation/tracks / StringKeyframeTrack | `ThreeAnimationTests/StringKeyframeTrackTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/animation/tracks/VectorKeyframeTrack.tests.js` | src/animation/tracks / VectorKeyframeTrack | `ThreeAnimationTests/VectorKeyframeTrackTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/audio/Audio.tests.js` | src/audio / Audio | `ThreeAudioTests/AudioTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/audio/AudioContext.tests.js` | src/audio / AudioContext | `ThreeAudioTests/AudioContextTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/audio/AudioListener.tests.js` | src/audio / AudioListener | `ThreeAudioTests/AudioListenerTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/audio/PositionalAudio.tests.js` | src/audio / PositionalAudio | `ThreeAudioTests/PositionalAudioTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/cameras/ArrayCamera.tests.js` | src/cameras / ArrayCamera | `ThreeObjectsTests/ArrayCameraTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/cameras/Camera.tests.js` | src/cameras / Camera | `ThreeObjectsTests/CameraTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/cameras/CubeCamera.tests.js` | src/cameras / CubeCamera | `ThreeObjectsTests/CubeCameraTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/cameras/OrthographicCamera.tests.js` | src/cameras / OrthographicCamera | `ThreeObjectsTests/OrthographicCameraTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/cameras/PerspectiveCamera.tests.js` | src/cameras / PerspectiveCamera | `ThreeObjectsTests/PerspectiveCameraTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/cameras/StereoCamera.tests.js` | src/cameras / StereoCamera | `ThreeObjectsTests/StereoCameraTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/constants.tests.js` | src / constants | `ThreeMaterialsTests/MaterialsTests.swift`<br/>`ThreeCoreTests/ControlsTests.swift` | partially migrated | Typed enum raw values cover material/texture/shadow constants; CullFace and DOM MOUSE/TOUCH constants are not exposed. |
| `src/core/BufferAttribute.tests.js` | src/core / BufferAttribute | `ThreeCoreTests/BufferAttributeTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/BufferGeometry.tests.js` | src/core / BufferGeometry | `ThreeGeometriesTests/BufferGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/Clock.tests.js` | src/core / Clock | `ThreeCoreTests/ClockTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/EventDispatcher.tests.js` | src/core / EventDispatcher | `ThreeCoreTests/EventDispatcherTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/GLBufferAttribute.tests.js` | src/core / GLBufferAttribute | `ThreeCoreTests/GLBufferAttributeTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/InstancedBufferAttribute.tests.js` | src/core / InstancedBufferAttribute | `ThreeCoreTests/InstancedBufferAttributeTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/InstancedBufferGeometry.tests.js` | src/core / InstancedBufferGeometry | `ThreeGeometriesTests/InstancedBufferGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/InstancedInterleavedBuffer.tests.js` | src/core / InstancedInterleavedBuffer | `ThreeCoreTests/InstancedInterleavedBufferTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/InterleavedBuffer.tests.js` | src/core / InterleavedBuffer | `ThreeCoreTests/InterleavedBufferTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/InterleavedBufferAttribute.tests.js` | src/core / InterleavedBufferAttribute | `ThreeCoreTests/InterleavedBufferAttributeTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/Layers.tests.js` | src/core / Layers | `ThreeCoreTests/LayersTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/Object3D.tests.js` | src/core / Object3D | `ThreeCoreTests/Object3DTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/Raycaster.tests.js` | src/core / Raycaster | `ThreeCoreTests/RaycasterTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/RenderTarget.tests.js` | src/core / RenderTarget | `ThreeCoreTests/RenderTargetTests.swift`<br/>`ThreeRenderMetalTests/RenderTargetTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/RenderTarget3D.tests.js` | src/core / RenderTarget3D | `ThreeCoreTests/RenderTargetTests.swift` | migrated | RenderTarget3D suites live in RenderTargetTests.swift. |
| `src/core/Uniform.tests.js` | src/core / Uniform | `ThreeCoreTests/UniformTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/core/UniformsGroup.tests.js` | src/core / UniformsGroup | `ThreeCoreTests/UniformsGroupTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/DataUtils.tests.js` | src/extras / DataUtils | `ThreeMathTests/DataUtilsTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/core/Curve.tests.js` | src/extras/core / Curve | `ThreeCurvesTests/CurveTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/core/CurvePath.tests.js` | src/extras/core / CurvePath | `ThreeCurvesTests/CurvePathTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/core/Path.tests.js` | src/extras/core / Path | `ThreeCurvesTests/PathTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/core/Shape.tests.js` | src/extras/core / Shape | `ThreeCurvesTests/ShapeTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/core/ShapePath.tests.js` | src/extras/core / ShapePath | `ThreeCurvesTests/ShapePathTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/ArcCurve.tests.js` | src/extras/curves / ArcCurve | `ThreeCurvesTests/ArcCurveTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/CatmullRomCurve3.tests.js` | src/extras/curves / CatmullRomCurve3 | `ThreeCurvesTests/CatmullRomCurve3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/CubicBezierCurve.tests.js` | src/extras/curves / CubicBezierCurve | `ThreeCurvesTests/CubicBezierCurveTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/CubicBezierCurve3.tests.js` | src/extras/curves / CubicBezierCurve3 | `ThreeCurvesTests/CubicBezierCurve3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/EllipseCurve.tests.js` | src/extras/curves / EllipseCurve | `ThreeCurvesTests/EllipseCurveTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/LineCurve.tests.js` | src/extras/curves / LineCurve | `ThreeCurvesTests/LineCurveTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/LineCurve3.tests.js` | src/extras/curves / LineCurve3 | `ThreeCurvesTests/LineCurve3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/QuadraticBezierCurve.tests.js` | src/extras/curves / QuadraticBezierCurve | `ThreeCurvesTests/QuadraticBezierCurveTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/QuadraticBezierCurve3.tests.js` | src/extras/curves / QuadraticBezierCurve3 | `ThreeCurvesTests/QuadraticBezierCurve3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/extras/curves/SplineCurve.tests.js` | src/extras/curves / SplineCurve | `ThreeCurvesTests/SplineCurveTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/BoxGeometry.tests.js` | src/geometries / BoxGeometry | `ThreeGeometriesTests/BoxGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/CapsuleGeometry.tests.js` | src/geometries / CapsuleGeometry | `ThreeGeometriesTests/CapsuleGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/CircleGeometry.tests.js` | src/geometries / CircleGeometry | `ThreeGeometriesTests/CircleGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/ConeGeometry.tests.js` | src/geometries / ConeGeometry | `ThreeGeometriesTests/ConeGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/CylinderGeometry.tests.js` | src/geometries / CylinderGeometry | `ThreeGeometriesTests/CylinderGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/DodecahedronGeometry.tests.js` | src/geometries / DodecahedronGeometry | `ThreeGeometriesTests/DodecahedronGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/EdgesGeometry.tests.js` | src/geometries / EdgesGeometry | `ThreeGeometriesTests/EdgesGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/ExtrudeGeometry.tests.js` | src/geometries / ExtrudeGeometry | `ThreeGeometriesTests/ExtrudeGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/IcosahedronGeometry.tests.js` | src/geometries / IcosahedronGeometry | `ThreeGeometriesTests/IcosahedronGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/LatheGeometry.tests.js` | src/geometries / LatheGeometry | `ThreeGeometriesTests/LatheGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/OctahedronGeometry.tests.js` | src/geometries / OctahedronGeometry | `ThreeGeometriesTests/OctahedronGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/PlaneGeometry.tests.js` | src/geometries / PlaneGeometry | `ThreeGeometriesTests/PlaneGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/PolyhedronGeometry.tests.js` | src/geometries / PolyhedronGeometry | `ThreeGeometriesTests/PolyhedronGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/RingGeometry.tests.js` | src/geometries / RingGeometry | `ThreeGeometriesTests/RingGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/ShapeGeometry.tests.js` | src/geometries / ShapeGeometry | `ThreeGeometriesTests/ShapeGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/SphereGeometry.tests.js` | src/geometries / SphereGeometry | `ThreeGeometriesTests/SphereGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/TetrahedronGeometry.tests.js` | src/geometries / TetrahedronGeometry | `ThreeGeometriesTests/TetrahedronGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/TorusGeometry.tests.js` | src/geometries / TorusGeometry | `ThreeGeometriesTests/TorusGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/TorusKnotGeometry.tests.js` | src/geometries / TorusKnotGeometry | `ThreeGeometriesTests/TorusKnotGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/TubeGeometry.tests.js` | src/geometries / TubeGeometry | `ThreeGeometriesTests/TubeGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/geometries/WireframeGeometry.tests.js` | src/geometries / WireframeGeometry | `ThreeGeometriesTests/WireframeGeometryTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/ArrowHelper.tests.js` | src/helpers / ArrowHelper | `ThreeHelpersTests/ArrowHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/AxesHelper.tests.js` | src/helpers / AxesHelper | `ThreeHelpersTests/AxesHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/Box3Helper.tests.js` | src/helpers / Box3Helper | `ThreeHelpersTests/Box3HelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/BoxHelper.tests.js` | src/helpers / BoxHelper | `ThreeHelpersTests/BoxHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/CameraHelper.tests.js` | src/helpers / CameraHelper | `ThreeHelpersTests/CameraHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/DirectionalLightHelper.tests.js` | src/helpers / DirectionalLightHelper | `ThreeHelpersTests/DirectionalLightHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/GridHelper.tests.js` | src/helpers / GridHelper | `ThreeHelpersTests/GridHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/HemisphereLightHelper.tests.js` | src/helpers / HemisphereLightHelper | `ThreeHelpersTests/HemisphereLightHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/PlaneHelper.tests.js` | src/helpers / PlaneHelper | `ThreeHelpersTests/PlaneHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/PointLightHelper.tests.js` | src/helpers / PointLightHelper | `ThreeHelpersTests/PointLightHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/PolarGridHelper.tests.js` | src/helpers / PolarGridHelper | `ThreeHelpersTests/PolarGridHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/SkeletonHelper.tests.js` | src/helpers / SkeletonHelper | `ThreeHelpersTests/SkeletonHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/helpers/SpotLightHelper.tests.js` | src/helpers / SpotLightHelper | `ThreeHelpersTests/SpotLightHelperTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/AmbientLight.tests.js` | src/lights / AmbientLight | `ThreeObjectsTests/AmbientLightTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/DirectionalLight.tests.js` | src/lights / DirectionalLight | `ThreeObjectsTests/DirectionalLightTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/DirectionalLightShadow.tests.js` | src/lights / DirectionalLightShadow | `ThreeObjectsTests/DirectionalLightShadowTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/HemisphereLight.tests.js` | src/lights / HemisphereLight | `ThreeObjectsTests/HemisphereLightTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/Light.tests.js` | src/lights / Light | `ThreeObjectsTests/LightTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/LightProbe.tests.js` | src/lights / LightProbe | `ThreeObjectsTests/LightProbeTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/LightShadow.tests.js` | src/lights / LightShadow | `ThreeObjectsTests/LightShadowTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/PointLight.tests.js` | src/lights / PointLight | `ThreeObjectsTests/PointLightTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/PointLightShadow.tests.js` | src/lights / PointLightShadow | `ThreeObjectsTests/PointLightShadowTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/RectAreaLight.tests.js` | src/lights / RectAreaLight | `ThreeObjectsTests/RectAreaLightTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/SpotLight.tests.js` | src/lights / SpotLight | `ThreeObjectsTests/SpotLightTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/lights/SpotLightShadow.tests.js` | src/lights / SpotLightShadow | `ThreeObjectsTests/SpotLightShadowTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/AnimationLoader.tests.js` | src/loaders / AnimationLoader | `ThreeLoadersTests/AnimationLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/AudioLoader.tests.js` | src/loaders / AudioLoader | `ThreeLoadersTests/AudioLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/BufferGeometryLoader.tests.js` | src/loaders / BufferGeometryLoader | `ThreeLoadersTests/BufferGeometryLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/Cache.tests.js` | src/loaders / Cache | `ThreeCoreTests/CacheTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/CompressedTextureLoader.tests.js` | src/loaders / CompressedTextureLoader | `ThreeLoadersTests/CompressedTextureLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/CubeTextureLoader.tests.js` | src/loaders / CubeTextureLoader | `ThreeLoadersTests/CubeTextureLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/DataTextureLoader.tests.js` | src/loaders / DataTextureLoader | `ThreeLoadersTests/DataTextureLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/FileLoader.tests.js` | src/loaders / FileLoader | `ThreeLoadersTests/FileLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/ImageBitmapLoader.tests.js` | src/loaders / ImageBitmapLoader | `ThreeLoadersTests/ImageBitmapLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/ImageLoader.tests.js` | src/loaders / ImageLoader | `ThreeLoadersTests/ImageLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/Loader.tests.js` | src/loaders / Loader | `ThreeCoreTests/LoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/LoaderUtils.tests.js` | src/loaders / LoaderUtils | `ThreeLoadersTests/LoaderUtilsTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/LoadingManager.tests.js` | src/loaders / LoadingManager | `ThreeCoreTests/LoadingManagerTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/MaterialLoader.tests.js` | src/loaders / MaterialLoader | `ThreeLoadersTests/MaterialLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/ObjectLoader.tests.js` | src/loaders / ObjectLoader | `ThreeLoadersTests/ObjectLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/loaders/TextureLoader.tests.js` | src/loaders / TextureLoader | `ThreeLoadersTests/TextureLoaderTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/LineBasicMaterial.tests.js` | src/materials / LineBasicMaterial | `ThreeMaterialsTests/LineBasicMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/LineDashedMaterial.tests.js` | src/materials / LineDashedMaterial | `ThreeMaterialsTests/LineDashedMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/Material.tests.js` | src/materials / Material | `ThreeMaterialsTests/MaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshBasicMaterial.tests.js` | src/materials / MeshBasicMaterial | `ThreeMaterialsTests/MeshBasicMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshDepthMaterial.tests.js` | src/materials / MeshDepthMaterial | `ThreeMaterialsTests/MeshDepthMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshDistanceMaterial.tests.js` | src/materials / MeshDistanceMaterial | `ThreeMaterialsTests/MeshDistanceMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshLambertMaterial.tests.js` | src/materials / MeshLambertMaterial | `ThreeMaterialsTests/MeshLambertMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshMatcapMaterial.tests.js` | src/materials / MeshMatcapMaterial | `ThreeMaterialsTests/MeshMatcapMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshNormalMaterial.tests.js` | src/materials / MeshNormalMaterial | `ThreeMaterialsTests/MeshNormalMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshPhongMaterial.tests.js` | src/materials / MeshPhongMaterial | `ThreeMaterialsTests/MeshPhongMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshPhysicalMaterial.tests.js` | src/materials / MeshPhysicalMaterial | `ThreeMaterialsTests/MeshPhysicalMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshStandardMaterial.tests.js` | src/materials / MeshStandardMaterial | `ThreeMaterialsTests/MeshStandardMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/MeshToonMaterial.tests.js` | src/materials / MeshToonMaterial | `ThreeMaterialsTests/MeshToonMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/NodeMaterialInstance.tests.js` | src/materials / NodeMaterialInstance | — | planned | Not represented by a Swift test yet. |
| `src/materials/PointsMaterial.tests.js` | src/materials / PointsMaterial | `ThreeMaterialsTests/PointsMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/RawShaderMaterial.tests.js` | src/materials / RawShaderMaterial | `ThreeMaterialsTests/RawShaderMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/ShaderMaterial.tests.js` | src/materials / ShaderMaterial | `ThreeMaterialsTests/ShaderMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/ShadowMaterial.tests.js` | src/materials / ShadowMaterial | `ThreeMaterialsTests/ShadowMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/materials/SpriteMaterial.tests.js` | src/materials / SpriteMaterial | `ThreeMaterialsTests/SpriteMaterialTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Box2.tests.js` | src/math / Box2 | `ThreeMathTests/Box2Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Box3.tests.js` | src/math / Box3 | `ThreeMathTests/Box3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Color.tests.js` | src/math / Color | `ThreeMathTests/ColorTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/ColorManagement.tests.js` | src/math / ColorManagement | `ThreeMathTests/ColorManagementTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Cylindrical.tests.js` | src/math / Cylindrical | `ThreeMathTests/CylindricalTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Euler.tests.js` | src/math / Euler | `ThreeMathTests/EulerTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Frustum.tests.js` | src/math / Frustum | `ThreeMathTests/FrustumTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Interpolant.tests.js` | src/math / Interpolant | `ThreeMathTests/InterpolantTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Line3.tests.js` | src/math / Line3 | `ThreeMathTests/Line3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/MathUtils.tests.js` | src/math / MathUtils | `ThreeMathTests/MathUtilsTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Matrix3.tests.js` | src/math / Matrix3 | `ThreeMathTests/Matrix3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Matrix4.tests.js` | src/math / Matrix4 | `ThreeMathTests/Matrix4Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Plane.tests.js` | src/math / Plane | `ThreeMathTests/PlaneTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Quaternion.tests.js` | src/math / Quaternion | `ThreeMathTests/QuaternionTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Ray.tests.js` | src/math / Ray | `ThreeMathTests/RayTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Sphere.tests.js` | src/math / Sphere | `ThreeMathTests/SphereTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Spherical.tests.js` | src/math / Spherical | `ThreeMathTests/SphericalTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/SphericalHarmonics3.tests.js` | src/math / SphericalHarmonics3 | `ThreeMathTests/SphericalHarmonics3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Triangle.tests.js` | src/math / Triangle | `ThreeMathTests/TriangleTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Vector2.tests.js` | src/math / Vector2 | `ThreeMathTests/Vector2Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Vector3.tests.js` | src/math / Vector3 | `ThreeMathTests/Vector3Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/Vector4.tests.js` | src/math / Vector4 | `ThreeMathTests/Vector4Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/interpolants/CubicInterpolant.tests.js` | src/math/interpolants / CubicInterpolant | `ThreeMathTests/CubicInterpolantTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/interpolants/CustomInterpolant.tests.js` | src/math/interpolants / CustomInterpolant | `ThreeMathTests/InterpolantTests.swift` | migrated | Custom interpolant protocol conformance covered by the CustomInterpolant suite. |
| `src/math/interpolants/DiscreteInterpolant.tests.js` | src/math/interpolants / DiscreteInterpolant | `ThreeMathTests/DiscreteInterpolantTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/interpolants/LinearInterpolant.tests.js` | src/math/interpolants / LinearInterpolant | `ThreeMathTests/LinearInterpolantTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/math/interpolants/QuaternionLinearInterpolant.tests.js` | src/math/interpolants / QuaternionLinearInterpolant | `ThreeMathTests/QuaternionLinearInterpolantTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/nodes/display/ViewportDepthTextureNode.tests.js` | src/nodes/display / ViewportDepthTextureNode | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/display/ViewportTextureNode.tests.js` | src/nodes/display / ViewportTextureNode | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/lighting/EnvironmentNode.tests.js` | src/nodes/lighting / EnvironmentNode | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUAtomicsStorage.tests.js` | src/nodes/tsl / GPUAtomicsStorage | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUBarriers.tests.js` | src/nodes/tsl / GPUBarriers | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUComputeBuiltins.tests.js` | src/nodes/tsl / GPUComputeBuiltins | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUSubgroup.tests.js` | src/nodes/tsl / GPUSubgroup | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUSubgroupAllAny.tests.js` | src/nodes/tsl / GPUSubgroupAllAny | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUSubgroupBroadcastFirst.tests.js` | src/nodes/tsl / GPUSubgroupBroadcastFirst | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUTest.tests.js` | src/nodes/tsl / GPUTest | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/GPUWorkgroupAtomic.tests.js` | src/nodes/tsl / GPUWorkgroupAtomic | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSL.Irradiance.tests.js` | src/nodes/tsl / TSL.Irradiance | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLBRDF.tests.js` | src/nodes/tsl / TSLBRDF | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLBSDFLightingRemainder.tests.js` | src/nodes/tsl / TSLBSDFLightingRemainder | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLBitOps.tests.js` | src/nodes/tsl / TSLBitOps | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLBlendModes.tests.js` | src/nodes/tsl / TSLBlendModes | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLColorAdjustmentExtra.tests.js` | src/nodes/tsl / TSLColorAdjustmentExtra | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLColorSpace.tests.js` | src/nodes/tsl / TSLColorSpace | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLColorSpaceConversion.tests.js` | src/nodes/tsl / TSLColorSpaceConversion | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLConditionalSelect.tests.js` | src/nodes/tsl / TSLConditionalSelect | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLConversion.tests.js` | src/nodes/tsl / TSLConversion | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLCore.tests.js` | src/nodes/tsl / TSLCore | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLCurveUtils.tests.js` | src/nodes/tsl / TSLCurveUtils | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLDepthConversion.tests.js` | src/nodes/tsl / TSLDepthConversion | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLDeterminant.tests.js` | src/nodes/tsl / TSLDeterminant | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLFaceForward.tests.js` | src/nodes/tsl / TSLFaceForward | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLGainPcurve.tests.js` | src/nodes/tsl / TSLGainPcurve | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLLogicBitwise.tests.js` | src/nodes/tsl / TSLLogicBitwise | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLMath.tests.js` | src/nodes/tsl / TSLMath | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLMathExtra.tests.js` | src/nodes/tsl / TSLMathExtra | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLNoise.tests.js` | src/nodes/tsl / TSLNoise | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLPacked4x8Integer.tests.js` | src/nodes/tsl / TSLPacked4x8Integer | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLPacking.tests.js` | src/nodes/tsl / TSLPacking | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLProceduralUtils.tests.js` | src/nodes/tsl / TSLProceduralUtils | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLRotate.tests.js` | src/nodes/tsl / TSLRotate | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLSinc.tests.js` | src/nodes/tsl / TSLSinc | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLToneMapping.tests.js` | src/nodes/tsl / TSLToneMapping | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLTypeConstructors.tests.js` | src/nodes/tsl / TSLTypeConstructors | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLUtilsMisc.tests.js` | src/nodes/tsl / TSLUtilsMisc | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/nodes/tsl/TSLVectorMatrix.tests.js` | src/nodes/tsl / TSLVectorMatrix | — | planned | Node/TSL support is partial; this upstream test file is not represented by a Swift Testing suite yet. |
| `src/objects/BatchedMesh.tests.js` | src/objects / BatchedMesh | `ThreeObjectsTests/BatchedMeshTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/Bone.tests.js` | src/objects / Bone | `ThreeObjectsTests/BoneTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/Group.tests.js` | src/objects / Group | `ThreeObjectsTests/GroupTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/InstancedMesh.tests.js` | src/objects / InstancedMesh | `ThreeObjectsTests/InstancedMeshTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/LOD.tests.js` | src/objects / LOD | `ThreeObjectsTests/LODTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/Line.tests.js` | src/objects / Line | `ThreeObjectsTests/LineTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/LineLoop.tests.js` | src/objects / LineLoop | `ThreeObjectsTests/LineLoopTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/LineSegments.tests.js` | src/objects / LineSegments | `ThreeObjectsTests/LineSegmentsTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/Mesh.tests.js` | src/objects / Mesh | `ThreeObjectsTests/MeshTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/Points.tests.js` | src/objects / Points | `ThreeObjectsTests/PointsTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/Skeleton.tests.js` | src/objects / Skeleton | `ThreeObjectsTests/SkeletonTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/SkinnedMesh.tests.js` | src/objects / SkinnedMesh | `ThreeObjectsTests/SkinnedMeshTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/objects/Sprite.tests.js` | src/objects / Sprite | `ThreeObjectsTests/SpriteTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/renderers/WebGL3DRenderTarget.tests.js` | src/renderers / WebGL3DRenderTarget | `ThreeCoreTests/RenderTargetTests.swift` | partially migrated | RenderTarget3D descriptor is ported and tested; GPU 3D target attachments are deferred. |
| `src/renderers/WebGLArrayRenderTarget.tests.js` | src/renderers / WebGLArrayRenderTarget | — | planned | Array render target descriptor and GPU attachments are not ported. |
| `src/renderers/WebGLCubeRenderTarget.tests.js` | src/renderers / WebGLCubeRenderTarget | — | planned | Cube render target descriptor and GPU attachments are not ported. |
| `src/renderers/WebGLRenderTarget.tests.js` | src/renderers / WebGLRenderTarget | `ThreeCoreTests/RenderTargetTests.swift`<br/>`ThreeRenderMetalTests/RenderTargetTests.swift` | migrated | RenderTarget descriptor tests and MetalRenderTarget GPU target tests replace WebGLRenderTarget tests. |
| `src/renderers/common/ClippingContext.tests.js` | src/renderers/common / ClippingContext | `ThreeObjectsTests/ClippingGroupTests.swift` | partially migrated | ClippingGroup API is tested; renderer ClippingContext union/intersection plane evaluation is not ported. |
| `src/renderers/shaders/ShaderChunk.tests.js` | src/renderers/shaders / ShaderChunk | `ThreeRenderMetalTests/BuiltinShaderLibraryTests.swift` | native-only equivalent | Native MSL ShaderChunks registry replaces GLSL ShaderChunk; registry presence is tested natively. |
| `src/renderers/shaders/ShaderLib.tests.js` | src/renderers/shaders / ShaderLib | `ThreeRenderMetalTests/BuiltinShaderLibraryTests.swift` | native-only equivalent | BuiltinShader/MeshBasicShader replace GLSL ShaderLib; names, chunk assembly, and Metal compilation are tested. |
| `src/renderers/shaders/UniformsLib.tests.js` | src/renderers/shaders / UniformsLib | `ThreeRenderMetalTests/LightingUniformsTests.swift` | native-only equivalent | Typed MSL uniform layout mirrors replace GLSL UniformsLib; lighting uniform layout is tested. |
| `src/renderers/shaders/UniformsUtils.tests.js` | src/renderers/shaders / UniformsUtils | `ThreeMaterialsTests/ShaderMaterialTests.swift` | native-only equivalent | UniformsUtils clone/merge helpers are private to ShaderMaterial; uniform clone behavior is covered by material copy and JSON tests. |
| `src/renderers/webgl/WebGLExtensions.tests.js` | src/renderers/webgl / WebGLExtensions | — | planned | WebGL extension probes have no Metal equivalent; not ported. |
| `src/renderers/webgl/WebGLRenderLists.tests.js` | src/renderers/webgl / WebGLRenderLists | `ThreeRenderMetalTests/SceneRenderTests.swift` | native-only equivalent | Internal WebGL render lists are replaced by MetalRenderer opaque/transparent sorting; transparentSorting covers the behavior. |
| `src/scenes/Fog.tests.js` | src/scenes / Fog | `ThreeObjectsTests/FogTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/scenes/FogExp2.tests.js` | src/scenes / FogExp2 | `ThreeObjectsTests/FogExp2Tests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/scenes/Scene.tests.js` | src/scenes / Scene | `ThreeObjectsTests/SceneTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/CanvasTexture.tests.js` | src/textures / CanvasTexture | `ThreeTexturesTests/CanvasTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/CompressedArrayTexture.tests.js` | src/textures / CompressedArrayTexture | `ThreeTexturesTests/CompressedArrayTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/CompressedTexture.tests.js` | src/textures / CompressedTexture | `ThreeTexturesTests/CompressedTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/CubeTexture.tests.js` | src/textures / CubeTexture | `ThreeTexturesTests/CubeTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/Data3DTexture.tests.js` | src/textures / Data3DTexture | `ThreeTexturesTests/Data3DTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/DataArrayTexture.tests.js` | src/textures / DataArrayTexture | `ThreeTexturesTests/DataArrayTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/DataTexture.tests.js` | src/textures / DataTexture | `ThreeTexturesTests/DataTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/DepthTexture.tests.js` | src/textures / DepthTexture | `ThreeTexturesTests/DepthTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/FramebufferTexture.tests.js` | src/textures / FramebufferTexture | `ThreeTexturesTests/FramebufferTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/Texture.tests.js` | src/textures / Texture | `ThreeTexturesTests/TextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/TextureSource.tests.js` | src/textures / TextureSource | `ThreeTexturesTests/TextureSourceTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/textures/VideoTexture.tests.js` | src/textures / VideoTexture | `ThreeTexturesTests/VideoTextureTests.swift` | migrated | Direct Swift Testing suite covers this upstream test file. |
| `src/utils.tests.js` | src / utils | `ThreeCoreTests/UtilsTests.swift` | partially migrated | arrayMin, arrayMax, and getTypedArray for the eight modeled TypedArrayKind constructors covered; Float64Array is not modeled by TypedArrayKind. |
| `tsl/TSL.tests.js` | tsl / TSL | — | planned | TSL node system is not ported. |

## Native-only test coverage

Native-only suites have no single upstream test file in r187: `ThreeControlsTests`, `ThreeRenderMetalTests`, `ThreePostprocessingTests`, `ThreeDSLTests`, `ThreeCodecsTests`, `ThreeShaderTranspilerTests`, `ThreeSnapshotTestingTests`, `ThreeSwiftTests`, `ThreeMacrosTests`, `ThreeExportersTests` (GLTF, KTX2, OBJ, PLY, STL, with OBJExporter also matching an upstream file), and the additional `ThreeMathTests`, `ThreeCoreTests`, `ThreeGeometriesTests`, `ThreeObjectsTests`, `ThreeTexturesTests`, and `ThreeCurvesTests` files for types that upstream does not test directly. See `Docs/coverage/README.md` for the coverage approach.