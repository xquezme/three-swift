import CoreGraphics
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

extension Object3D {
    /// Creates an ambient light with the given color and intensity.
    ///
    /// Layer: `ThreeDSL`.
    public static func ambientLight(
        color: any MaterialColorConvertible = Color(0xffffff),
        intensity: Float = 1,
    ) -> AmbientLight {
        AmbientLight(color, intensity)
    }

    /// Creates a hemisphere light with the given sky color, ground color, and intensity.
    ///
    /// Layer: `ThreeDSL`.
    public static func hemisphereLight(
        skyColor: any MaterialColorConvertible,
        groundColor: any MaterialColorConvertible = Color(0xffffff),
        intensity: Float = 1,
    ) -> HemisphereLight {
        HemisphereLight(skyColor, groundColor, intensity)
    }

    /// Creates a directional light with the given color and intensity.
    ///
    /// Layer: `ThreeDSL`.
    public static func directionalLight(
        color: any MaterialColorConvertible = Color(0xffffff),
        intensity: Float = 1,
    ) -> DirectionalLight {
        DirectionalLight(color, intensity)
    }

    /// Creates a point light with the given color, intensity, distance, and decay.
    ///
    /// Layer: `ThreeDSL`.
    public static func pointLight(
        color: any MaterialColorConvertible = Color(0xffffff),
        intensity: Float = 1,
        distance: Float = 0,
        decay: Float = 2,
    ) -> PointLight {
        PointLight(color, intensity, distance, decay)
    }

    /// Creates a spot light with the given color, cone, attenuation, and map values.
    ///
    /// Layer: `ThreeDSL`.
    public static func spotLight(
        color: any MaterialColorConvertible = Color(0xffffff),
        intensity: Float = 1,
        distance: Float = 0,
        angle: Float = .pi / 3,
        penumbra: Float = 0,
        decay: Float = 2,
        map: Texture? = nil,
    ) -> SpotLight {
        let light = SpotLight(color, intensity, distance, angle, penumbra, decay)
        light.map = map
        return light
    }
}
