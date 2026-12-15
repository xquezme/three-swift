/// A renderer passed to object and material render hooks.
public protocol RenderHookRenderer: AnyObject {}

/// A scene passed to object and material render hooks.
public protocol RenderHookScene: AnyObject {}

/// A camera passed to object and material render hooks.
public protocol RenderHookCamera: AnyObject {}

/// A geometry passed to object and material render hooks.
public protocol RenderHookGeometry: AnyObject {}

/// A material passed to object and material render hooks.
public protocol RenderHookMaterial: AnyObject {}

/// A scene-graph object passed to object and material render hooks.
public protocol RenderHookObject: AnyObject {}

/// A callback invoked before or after an object is rendered.
public typealias Object3DRenderHook =
    (
        _ renderer: (any RenderHookRenderer)?,
        _ scene: (any RenderHookScene)?,
        _ camera: (any RenderHookCamera)?,
        _ geometry: (any RenderHookGeometry)?,
        _ material: (any RenderHookMaterial)?,
        _ group: (any RenderHookObject)?
    ) -> Void

/// A callback invoked before a material is rendered.
public typealias MaterialRenderHook =
    (
        _ renderer: (any RenderHookRenderer)?,
        _ scene: (any RenderHookScene)?,
        _ camera: (any RenderHookCamera)?,
        _ geometry: (any RenderHookGeometry)?,
        _ object: (any RenderHookObject)?,
        _ group: (any RenderHookObject)?
    ) -> Void

/// A callback invoked before or after an object is rendered to a shadow map.
public typealias ShadowRenderHook =
    (
        _ renderer: (any RenderHookRenderer)?,
        _ object: Object3D,
        _ camera: (any RenderHookCamera)?,
        _ shadowCamera: (any RenderHookCamera)?,
        _ geometry: (any RenderHookGeometry)?,
        _ depthMaterial: (any RenderHookMaterial)?,
        _ group: (any RenderHookObject)?
    ) -> Void
