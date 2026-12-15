import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// Parametric surface functions for `ParametricGeometry`.
///
/// ```js
/// const geometry = new ParametricGeometry( ParametricFunctions.klein, 10, 10 );
/// ```
///
/// ```swift
/// let geometry = ParametricGeometry(ParametricFunctions.klein, 10, 10)
/// ```
public enum ParametricFunctions: Sendable {
    /// Returns a point on a Klein bottle.
    public static func klein(_ u: Float, _ v: Float) -> Vector3 {
        var uu = u * Float.pi
        let vv = v * 2 * Float.pi
        uu *= 2
        let x: Float
        let z: Float
        if uu < Float.pi {
            x =
                3 * Foundation.cos(uu) * (1 + Foundation.sin(uu)) + (2 * (1 - Foundation.cos(uu) / 2))
                * Foundation.cos(uu) * Foundation.cos(vv)
            z = -8 * Foundation.sin(uu) - 2 * (1 - Foundation.cos(uu) / 2) * Foundation.sin(uu) * Foundation.cos(vv)
        } else {
            x =
                3 * Foundation.cos(uu) * (1 + Foundation.sin(uu)) + (2 * (1 - Foundation.cos(uu) / 2))
                * Foundation.cos(vv + Float.pi)
            z = -8 * Foundation.sin(uu)
        }
        let y = -2 * (1 - Foundation.cos(uu) / 2) * Foundation.sin(vv)
        return Vector3(x, y, z)
    }

    /// Returns a point on a flat plane.
    public static func plane(_ u: Float, _ v: Float) -> Vector3 {
        Vector3(u, 0, v)
    }

    /// Returns a point on a flat Möbius strip.
    public static func mobius(_ u: Float, _ t: Float) -> Vector3 {
        let uu = u - 0.5
        let v = 2 * Float.pi * t
        let a: Float = 2
        let x = Foundation.cos(v) * (a + uu * Foundation.cos(v / 2))
        let y = Foundation.sin(v) * (a + uu * Foundation.cos(v / 2))
        let z = uu * Foundation.sin(v / 2)
        return Vector3(x, y, z)
    }

    /// Returns a point on a volumetric Möbius strip.
    public static func mobius3d(_ u: Float, _ t: Float) -> Vector3 {
        let uu = u * Float.pi * 2
        let tt = t * 2 * Float.pi
        let phi = uu / 2
        let major: Float = 2.25
        let a: Float = 0.125
        let b: Float = 0.65
        var x = a * Foundation.cos(tt) * Foundation.cos(phi) - b * Foundation.sin(tt) * Foundation.sin(phi)
        let z = a * Foundation.cos(tt) * Foundation.sin(phi) + b * Foundation.sin(tt) * Foundation.cos(phi)
        let y = (major + x) * Foundation.sin(uu)
        x = (major + x) * Foundation.cos(uu)
        return Vector3(x, y, z)
    }
}
