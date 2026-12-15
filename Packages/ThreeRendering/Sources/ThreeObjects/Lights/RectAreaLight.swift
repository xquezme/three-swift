import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath

/// A light emitted uniformly across a rectangular plane.
///
/// ```js
/// const rectLight = new THREE.RectAreaLight( 0xffffff, 1, 10, 10 );
/// rectLight.position.set( 5, 5, 0 );
/// rectLight.lookAt( 0, 0, 0 );
/// scene.add( rectLight );
/// ```
///
/// ```swift
/// let rectLight = RectAreaLight(0xffffff, 1, 10, 10)
/// rectLight.position.set(5, 5, 0)
/// rectLight.lookAt(0, 0, 0)
/// scene.add(rectLight)
/// ```
@ThreeFlag("isRectAreaLight")
open class RectAreaLight: Light {
    /// The width of the light.
    public var width: Float = 10

    /// The height of the light.
    public var height: Float = 10

    public required init() {
        super.init()
        type = .rectAreaLight
    }

    /// Creates a rectangular area light with color, intensity, width, and height.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ intensity: Float = 1,
        _ width: Float = 10,
        _ height: Float = 10,
    ) {
        self.init()
        self.color = color.materialColor
        self.intensity = intensity
        self.width = width
        self.height = height
    }

    /// The light's luminous power in lumens.
    public var power: Float {
        get { intensity * width * height * Float.pi }
        set { intensity = newValue / (width * height * Float.pi) }
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? RectAreaLight {
            width = source.width
            height = source.height
        }
        return self
    }

    open override func toJSON() -> [String: Any] {
        var meta: [String: Any] = [:]
        return (toJSON(&meta)).addingObjectJSONMetadata()
    }

    open override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        if var object = data["object"] as? [String: Any] {
            object["width"] = width
            object["height"] = height
            data["object"] = object
        }
        return data
    }
}
