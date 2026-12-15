@_exported import ThreeMath
@_exported import ThreeCore
@_exported import ThreeTextures
@_exported import ThreeMaterials
@_exported import ThreeNodes
@_exported import ThreeCurves
@_exported import ThreeGeometries
@_exported import ThreeObjects
@_exported import ThreeAnimation
@_exported import ThreeAudio
@_exported import ThreeHelpers
@_exported import ThreeRenderMetal
@_exported import ThreePostprocessing
@_exported import ThreeControls
@_exported import ThreeDSL
@_exported import ThreeLoaders
@_exported import ThreeExporters
@_exported import ThreeMacros

/// Migration alias for the three.js `WebGLRenderer` type.
///
/// ThreeSwift renders only with Metal, so `WebGLRenderer` maps to `MetalRenderer`.
/// Use this alias when translating code that names the three.js renderer directly.
public typealias WebGLRenderer = ThreeRenderMetal.MetalRenderer
