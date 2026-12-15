import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

extension ColorSpace {
    fileprivate func defaultLuminanceCoefficients() -> Node {
        var target = Vector3()
        ColorManagement.getLuminanceCoefficients(&target, self)
        return Vector3Node(target)
    }
}
extension Node {
    /// Computes the luminance of an RGB color.
    ///
    /// ```js
    /// const value = luminance( vec3( 1, 0, 0 ), vec3( 0.2126, 0.7152, 0.0722 ) );
    /// ```
    ///
    /// ```swift
    /// let value = luminance(vec3(1, 0, 0), vec3(0.2126, 0.7152, 0.0722))
    /// ```
    public func luminance(_ luminanceCoefficients: Node? = nil) -> Node {
        let coefficients = luminanceCoefficients ?? ColorManagement.workingColorSpace.defaultLuminanceCoefficients()
        return self.dot(coefficients)
    }
}
extension Node {
    /// Computes the grayscale luminance of an RGB color.
    ///
    /// ```js
    /// const gray = grayscale( vec3( 1, 0, 0 ) );
    /// ```
    ///
    /// ```swift
    /// let gray = grayscale(vec3(1, 0, 0))
    /// ```
    public func grayscale(_ luminanceCoefficients: Node? = nil) -> Node {
        let c = self.vec3()
        let coefficients = luminanceCoefficients ?? ColorManagement.workingColorSpace.defaultLuminanceCoefficients()
        return c.rgb.luminance(coefficients)
    }
}
extension Node {
    /// Super-saturates or desaturates an RGB color.
    ///
    /// ```js
    /// const result = saturation( colorNode, float( 0 ) );
    /// ```
    ///
    /// ```swift
    /// let result = saturation(colorNode, float(0))
    /// ```
    public func saturation(
        _ adjustment: Node? = nil,
        _ luminanceCoefficients: Node? = nil,
    ) -> Node {
        let c = self.vec3()
        let adj = adjustment ?? ConstNode(float: 1)
        let coefficients = luminanceCoefficients ?? ColorManagement.workingColorSpace.defaultLuminanceCoefficients()
        return c.rgb.luminance(coefficients).mix(c.rgb, adj).max(0.0)
    }
}
extension Node {
    /// Selectively enhances the intensity of less saturated RGB colors.
    ///
    /// ```js
    /// const result = vibrance( vec3( 0.2, 0.5, 0.8 ), float( 0.5 ) );
    /// ```
    ///
    /// ```swift
    /// let result = vibrance(vec3(0.2, 0.5, 0.8), float(0.5))
    /// ```
    public func vibrance(_ adjustment: Node? = nil) -> Node {
        let c = self.vec3()
        let adj = adjustment ?? ConstNode(float: 0)
        let average = c.r.add(c.g).add(c.b).div(3.0)
        let mx = c.r.max(c.g.max(c.b))
        let amt = mx.sub(average).mul(adj).mul(-3.0)
        return c.rgb.mix(mx, amt).max(0.0)
    }
}
extension Node {
    /// Rotates the hue of an RGB color by an angle in radians.
    ///
    /// ```js
    /// const rotated = hue( colorNode, float( Math.PI ) );
    /// ```
    ///
    /// ```swift
    /// let rotated = hue(colorNode, float(Float.pi))
    /// ```
    public func hue(_ adjustment: Node? = nil) -> Node {
        let c = self.vec3()
        let adj = adjustment ?? ConstNode(float: 1)
        let k = Vector3Node(0.57735, 0.57735, 0.57735)
        let cosAngle = adj.cos()
        let sinAngle = adj.sin()
        let rotated = c.rgb.mul(cosAngle).add(
            k.cross(c.rgb).mul(sinAngle).add(
                k.mul(k.dot(c.rgb).mul(cosAngle.oneMinus()))
            )
        )
        return rotated.max(0.0)
    }
}
extension Node {
    /// Applies a Color Decision List (CDL) grade to an RGBA color.
    ///
    /// ```js
    /// const graded = cdl( colorNode, vec3( 1 ), vec3( 0 ), vec3( 1 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let graded = cdl(colorNode, vec3(1, 1, 1), vec3(0, 0, 0), vec3(1, 1, 1), float(1))
    /// ```
    public func cdl(
        _ slope: Node? = nil,
        _ offset: Node? = nil,
        _ power: Node? = nil,
        _ saturation: Node? = nil,
        _ luminanceCoefficients: Node? = nil,
    ) -> Node {
        let c = self.vec4()
        let slopeNode = slope ?? Vector3Node(1, 1, 1).vec3()
        let offsetNode = offset ?? Vector3Node(0, 0, 0).vec3()
        let powerNode = power ?? Vector3Node(1, 1, 1).vec3()
        let saturationNode = saturation ?? ConstNode(float: 1)
        let coefficients = luminanceCoefficients ?? (LinearSRGBColorSpace).defaultLuminanceCoefficients().vec3()

        let luma = c.rgb.dot(coefficients)
        let v = c.rgb.mul(slopeNode).add(offsetNode).max(0.0)
        let pv = v.pow(powerNode)
        let vr = v.x.greaterThan(0.0).select(pv.x, v.x)
        let vg = v.y.greaterThan(0.0).select(pv.y, v.y)
        let vb = v.z.greaterThan(0.0).select(pv.z, v.z)
        let graded = vr.vec3(vg, vb)
        let saturated = luma.add(graded.sub(luma).mul(saturationNode)).max(0.0)

        return saturated.vec4(c.a)
    }
}
extension Node {
    /// Posterizes a value into a smaller number of steps.
    ///
    /// ```js
    /// const result = posterize( float( 0.37 ), float( 4 ) );
    /// ```
    ///
    /// ```swift
    /// let result = posterize(float(0.37), float(4))
    /// ```
    public func posterize(_ steps: Node) -> Node {
        self.mul(steps).floor().div(steps)
    }
}
extension Node {
    /// Remaps a value from one range into another range.
    ///
    /// ```js
    /// const result = remap( float( 0.4 ), float( 0.3 ), float( 0.5 ) );
    /// ```
    ///
    /// ```swift
    /// let result = remap(float(0.4), float(0.3), float(0.5))
    /// ```
    public func remap(
        _ inLowNode: Node,
        _ inHighNode: Node,
        _ outLowNode: Node? = nil,
        _ outHighNode: Node? = nil,
    ) -> Node {
        let outLow = outLowNode ?? ConstNode(float: 0)
        let outHigh = outHighNode ?? ConstNode(float: 1)
        let t = self.sub(inLowNode).div(inHighNode.sub(inLowNode))
        return t.mul(outHigh.sub(outLow)).add(outLow)
    }
}
extension Node {
    /// Remaps a value from one range into another range and clamps the result.
    ///
    /// ```js
    /// const result = remapClamp( float( 20 ), float( 0 ), float( 10 ), float( 0 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let result = remapClamp(float(20), float(0), float(10), float(0), float(1))
    /// ```
    public func remapClamp(
        _ inLowNode: Node,
        _ inHighNode: Node,
        _ outLowNode: Node? = nil,
        _ outHighNode: Node? = nil,
    ) -> Node {
        let outLow = outLowNode ?? ConstNode(float: 0)
        let outHigh = outHighNode ?? ConstNode(float: 1)
        let t = self.sub(inLowNode).div(inHighNode.sub(inLowNode)).clamp(0.0, 1.0)
        return t.mul(outHigh.sub(outLow)).add(outLow)
    }
}
extension Node {
    /// Remaps the unit interval with a gain shape controlled by `k`.
    ///
    /// ```js
    /// const result = gain( float( 0.2 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let result = gain(float(0.2), float(1))
    /// ```
    public func gain(_ k: Node) -> Node {
        let lower = self.mul(2.0).pow(k).mul(0.5)
        let upper = self.oneMinus().mul(2.0).pow(k).mul(0.5).oneMinus()
        return self.lessThan(0.5).select(lower, upper)
    }
}
extension Node {
    /// Remaps the unit interval with independent control of each side of the curve.
    ///
    /// ```js
    /// const result = pcurve( float( 0.3 ), float( 2 ), float( 3 ) );
    /// ```
    ///
    /// ```swift
    /// let result = pcurve(float(0.3), float(2), float(3))
    /// ```
    public func pcurve(_ a: Node, _ b: Node) -> Node {
        let xa = self.pow(a)
        let denominator = xa.add(self.oneMinus().pow(b))
        return xa.div(denominator).pow(ConstNode(float: 1).div(a))
    }
}
