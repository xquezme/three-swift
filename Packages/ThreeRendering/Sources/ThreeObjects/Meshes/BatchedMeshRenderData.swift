@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeTextures

extension BatchedMesh {
    /// Raw per-instance matrix and color arrays backing the batched draw path.
    @_spi(ThreeSwiftInternal) public struct RenderData: Sendable {
        @_spi(ThreeSwiftInternal) public let matrices: TypedArray?
        @_spi(ThreeSwiftInternal) public let matricesVersion: Int
        @_spi(ThreeSwiftInternal) public let colors: TypedArray?
        @_spi(ThreeSwiftInternal) public let colorsVersion: Int
        @_spi(ThreeSwiftInternal) public let hasColors: Bool
        @_spi(ThreeSwiftInternal) public let instanceSlotCount: Int
    }

    /// Captures the pooled per-instance matrix and color arrays with their upload versions.
    @_spi(ThreeSwiftInternal) public var renderData: RenderData {
        RenderData(
            matrices: renderTextureArray(_matricesTexture),
            matricesVersion: _matricesTexture?.version ?? 0,
            colors: renderTextureArray(_colorsTexture),
            colorsVersion: _colorsTexture?.version ?? 0,
            hasColors: _colorsTexture != nil,
            instanceSlotCount: _instanceInfo.count,
        )
    }

    private func renderTextureArray(_ texture: DataTexture?) -> TypedArray? {
        guard let texture, case .typedArray(let data?, _, _, _) = texture.image else { return nil }
        return data
    }
}
