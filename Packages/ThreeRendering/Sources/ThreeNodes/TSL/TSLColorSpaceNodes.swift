import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

extension Float {
    /// Returns a componentwise step mask that is `1` where `x >= edge`.
    ///
    /// `MathNode` emits `step` operands in reverse order. Passing the value first keeps the
    /// generated MSL call in the standard `step(edge, x)` order.
    func tslComponentStep(_ x: Node) -> Node {
        MathNode(MathNode.step, ConstNode(float: self), x)
    }
}
extension Node {
    /// Converts an sRGB color to linear-sRGB.
    ///
    /// ```js
    /// const linear = sRGBTransferEOTF( vec3( 0.5 ) );
    /// ```
    ///
    /// ```swift
    /// let linear = sRGBTransferEOTF(vec3(0.5, 0.5, 0.5))
    /// ```
    public func sRGBTransferEOTF() -> Node {
        let c = self.vec3()
        let a = c.mul(0.9478672986).add(0.0521327014).pow(2.4)
        let b = c.mul(0.0773993808)
        let factor = Float(0.04045).tslComponentStep(c).oneMinus()
        return a.mix(b, factor)
    }
}
extension Node {
    /// Converts a linear-sRGB color to sRGB.
    ///
    /// ```js
    /// const encoded = sRGBTransferOETF( vec3( 0.21404114 ) );
    /// ```
    ///
    /// ```swift
    /// let encoded = sRGBTransferOETF(vec3(0.21404114, 0.21404114, 0.21404114))
    /// ```
    public func sRGBTransferOETF() -> Node {
        let c = self.vec3()
        let a = c.pow(0.41666).mul(1.055).sub(0.055)
        let b = c.mul(12.92)
        let factor = Float(0.0031308).tslComponentStep(c).oneMinus()
        return a.mix(b, factor)
    }
}
extension Node {
    /// Converts a color node from one color space to another.
    ///
    /// ```js
    /// const linear = convertColorSpace( colorNode, SRGBColorSpace, LinearSRGBColorSpace );
    /// ```
    ///
    /// ```swift
    /// let linear = convertColorSpace(colorNode, SRGBColorSpace, LinearSRGBColorSpace)
    /// ```
    public func convertColorSpace(
        _ sourceColorSpace: ColorSpace,
        _ targetColorSpace: ColorSpace,
    ) -> Node {
        (self).colorSpaceNode(sourceColorSpace, targetColorSpace)
    }
}
extension Node {
    /// Converts a color node from the working color space to a target color space.
    ///
    /// ```js
    /// const output = workingToColorSpace( colorNode, SRGBColorSpace );
    /// ```
    ///
    /// ```swift
    /// let output = workingToColorSpace(colorNode, SRGBColorSpace)
    /// ```
    public func workingToColorSpace(_ targetColorSpace: ColorSpace) -> Node {
        (self).colorSpaceNode(ColorManagement.workingColorSpace, targetColorSpace)
    }
}
extension Node {
    /// Converts a color node from a source color space to the working color space.
    ///
    /// ```js
    /// const working = colorSpaceToWorking( colorNode, SRGBColorSpace );
    /// ```
    ///
    /// ```swift
    /// let working = colorSpaceToWorking(colorNode, SRGBColorSpace)
    /// ```
    public func colorSpaceToWorking(_ sourceColorSpace: ColorSpace) -> Node {
        (self).colorSpaceNode(sourceColorSpace, ColorManagement.workingColorSpace)
    }
}

extension Node {
    fileprivate func colorSpaceNode(_ source: ColorSpace, _ target: ColorSpace) -> Node {
        if !ColorManagement.enabled
            || source == target
            || source == NoColorSpace
            || target == NoColorSpace
        {
            return self
        }

        var outputNode = self

        if ColorManagement.getTransfer(source) == SRGBTransfer {
            outputNode = outputNode.rgb.sRGBTransferEOTF().vec4(outputNode.a)
        }

        if ColorManagement.getPrimaries(source) != ColorManagement.getPrimaries(target) {
            var matrix = Matrix3()
            ColorManagement._getMatrix(&matrix, source, target)
            outputNode = Matrix3Node(matrix).mul(outputNode.rgb).vec4(outputNode.a)
        }

        if ColorManagement.getTransfer(target) == SRGBTransfer {
            outputNode = outputNode.rgb.sRGBTransferOETF().vec4(outputNode.a)
        }

        return outputNode
    }
}
