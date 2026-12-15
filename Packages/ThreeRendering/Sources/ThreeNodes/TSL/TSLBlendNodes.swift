import Foundation
extension Node {
    /// Darkens a base color using a blend color with a color-burn blend mode.
    ///
    /// ```js
    /// const result = blendBurn( baseColor, blendColor );
    /// ```
    ///
    /// ```swift
    /// let result = blendBurn(baseColor, blendColor)
    /// ```
    public func blendBurn(_ blend: Node) -> Node {
        let b = self.vec3()
        let e = blend.vec3()
        return b.oneMinus().div(e).min(1.0).oneMinus()
    }
}
extension Node {
    /// Lightens a base color using a blend color with a color-dodge blend mode.
    ///
    /// ```js
    /// const result = blendDodge( baseColor, blendColor );
    /// ```
    ///
    /// ```swift
    /// let result = blendDodge(baseColor, blendColor)
    /// ```
    public func blendDodge(_ blend: Node) -> Node {
        let b = self.vec3()
        let e = blend.vec3()
        return b.div(e.oneMinus()).min(1.0)
    }
}
extension Node {
    /// Lightens a base color using a blend color with a screen blend mode.
    ///
    /// ```js
    /// const result = blendScreen( baseColor, blendColor );
    /// ```
    ///
    /// ```swift
    /// let result = blendScreen(baseColor, blendColor)
    /// ```
    public func blendScreen(_ blend: Node) -> Node {
        let b = self.vec3()
        let e = blend.vec3()
        return b.oneMinus().mul(e.oneMinus()).oneMinus()
    }
}
extension Node {
    /// Increases contrast using a blend color with an overlay blend mode.
    ///
    /// ```js
    /// const result = blendOverlay( baseColor, blendColor );
    /// ```
    ///
    /// ```swift
    /// let result = blendOverlay(baseColor, blendColor)
    /// ```
    public func blendOverlay(_ blend: Node) -> Node {
        let b = self.vec3()
        let e = blend.vec3()
        let multiply = b.mul(2.0).mul(e)
        let screen = b.oneMinus().mul(2.0).mul(e.oneMinus()).oneMinus()
        return multiply.mix(screen, Float(0.5).tslComponentStep(b))
    }
}
extension Node {
    /// Composites two RGBA colors with normal alpha blending.
    ///
    /// ```js
    /// const result = blendColor( baseColor, blendColor );
    /// ```
    ///
    /// ```swift
    /// let result = blendColor(baseColor, blendColor)
    /// ```
    public func blendColor(_ blend: Node) -> Node {
        let b = self.vec4()
        let e = blend.vec4()
        let outAlpha = e.a.add(b.a.mul(e.a.oneMinus()))
        let rgb = e.rgb.mul(e.a).add(b.rgb.mul(b.a).mul(e.a.oneMinus())).div(outAlpha)
        return rgb.vec4(outAlpha)
    }
}
