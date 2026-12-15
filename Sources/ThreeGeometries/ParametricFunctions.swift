import Foundation
import ThreeMath

/// Parametric surface functions for `ParametricGeometry`.
///
/// ```js
/// const geometry = new ParametricGeometry( ParametricFunctions.klein, 10, 10 );
/// ```
///
/// ```swift
/// let geometry = ParametricGeometry(ParametricFunctions.klein, 10, 10)
/// ```
public enum ParametricFunctions {
    /// Returns a point on a Klein bottle.
    public static func klein(_ u: Float, _ v: Float) -> Vector3 {
        var uu = u * Float.pi
        var vv = v * 2 * Float.pi
        uu *= 2
        let x: Float
        let z: Float
        if uu < Float.pi {
            x = 3 * cos(uu) * (1 + sin(uu)) + (2 * (1 - cos(uu) / 2)) * cos(uu) * cos(vv)
            z = -8 * sin(uu) - 2 * (1 - cos(uu) / 2) * sin(uu) * cos(vv)
        } else {
            x = 3 * cos(uu) * (1 + sin(uu)) + (2 * (1 - cos(uu) / 2)) * cos(vv + Float.pi)
            z = -8 * sin(uu)
        }
        let y = -2 * (1 - cos(uu) / 2) * sin(vv)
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
        let x = cos(v) * (a + uu * cos(v / 2))
        let y = sin(v) * (a + uu * cos(v / 2))
        let z = uu * sin(v / 2)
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
        var x = a * cos(tt) * cos(phi) - b * sin(tt) * sin(phi)
        let z = a * cos(tt) * sin(phi) + b * sin(tt) * cos(phi)
        let y = (major + x) * sin(uu)
        x = (major + x) * cos(uu)
        return Vector3(x, y, z)
    }
}
