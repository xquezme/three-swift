import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath

/// A light emitted from a single point in all directions.
///
/// ```js
/// const light = new THREE.PointLight( 0xff0000, 1, 100 );
/// light.position.set( 50, 50, 50 );
/// scene.add( light );
/// ```
///
/// ```swift
/// let light = PointLight(0xff0000, 1, 100)
/// light.position.set(50, 50, 50)
/// scene.add(light)
/// ```
@ThreeFlag("isPointLight")
open class PointLight: Light {
    /// The maximum range of the light, where `0` means no limit.
    public var distance: Float = 0

    /// How much the light dims along its distance.
    public var decay: Float = 2

    /// The light's shadow configuration.
    public var shadow: PointLightShadow = PointLightShadow()

    public required init() {
        super.init()
        type = .pointLight
    }

    /// Creates a point light with color, intensity, distance, and decay.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ intensity: Float = 1,
        _ distance: Float = 0,
        _ decay: Float = 2,
    ) {
        self.init()
        self.color = color.materialColor
        self.intensity = intensity
        self.distance = distance
        self.decay = decay
    }

    /// The light's luminous power in lumens.
    public var power: Float {
        get { intensity * 4 * Float.pi }
        set { intensity = newValue / (4 * Float.pi) }
    }

    open override func dispose() {
        super.dispose()
        shadow.dispose()
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? PointLight {
            distance = source.distance
            decay = source.decay
            shadow = source.shadow.clone()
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
            object["distance"] = distance
            object["decay"] = decay
            object["shadow"] = shadow.toJSON()
            data["object"] = object
        }
        return data
    }
}
