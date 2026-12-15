import Foundation
import Synchronization
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeTextures
extension Node {
    /// Creates barrel-distorted UV coordinates for CRT display effects.
    public func barrelUV(_ curvature: Node? = nil) -> Node {
        let curvatureNode = curvature ?? ConstNode(float: 0.1)
        let centered = self.sub(ConstNode(float: 0.5)).mul(ConstNode(float: 2.0))
        let r2 = centered.dot(centered)
        let distortion = ConstNode(float: 1.0).sub(r2.mul(curvatureNode))
        let cornerDistortion = ConstNode(float: 1.0).sub(curvatureNode.mul(ConstNode(float: 2.0)))
        return centered.div(distortion).mul(cornerDistortion).mul(ConstNode(float: 0.5)).add(ConstNode(float: 0.5))
    }
}
extension Node {
    /// Returns 1 inside the 0...1 UV range and 0 outside it.
    public func barrelMask() -> Node {
        let outOfBounds = self.x.lessThan(0.0)
            .or(self.x.greaterThan(1.0))
            .or(self.y.lessThan(0.0))
            .or(self.y.greaterThan(1.0))
        return outOfBounds.select(ConstNode(float: 0.0), ConstNode(float: 1.0))
    }
}
extension Int {
    fileprivate func bayerMatrixValue(_ y: Int, _ size: Int) -> Int {
        if size <= 1 { return 0 }
        let half = size / 2
        let quadrant = (self >= half ? 1 : 0) + (y >= half ? 2 : 0)
        let additions = [0, 2, 3, 1]
        return 4 * (self % half).bayerMatrixValue(y % half, half) + additions[quadrant]
    }
}
extension Node {
    /// Samples a generated 16x16 Bayer matrix texture at the supplied UV.
    public func bayer16() -> Node {
        TextureNode(CRTNodesPrivateSupport.bayer16DataTexture(), uvNode: self)
    }
}
extension Node {
    /// Applies a 4x4 Bayer dither offset to a color node.
    public func bayerDither(_ steps: Node? = nil, screenPos: Node? = nil, screenSize: Node? = nil) -> Node {
        let stepsNode = steps ?? ConstNode(float: 32)
        let sizeNode = screenSize ?? Vector2Node(1, 1)
        let screen = (screenPos ?? UVNode()).mul(sizeNode)
        let x = screen.x.floor().mod(4)
        let y = screen.y.floor().mod(4)
        let bayer = x.add(1).floor().mul(y.add(1).floor()).mul(17).mod(16).div(16).sub(0.5)
        let offset = bayer.div(stepsNode)
        return self.x.add(offset).vec3(self.y.add(offset), self.z.add(offset))
    }
}

private enum CRTNodesPrivateSupport: Sendable {
    private static let textureLock = Mutex(())
    nonisolated(unsafe) private static var textureStorage: DataTexture?

    fileprivate static func bayer16DataTexture() -> DataTexture {
        nonisolated(unsafe) var existing: DataTexture?
        textureLock.withLock { _ in
            existing = textureStorage
        }
        if let existing {
            return existing
        }
        var bytes = [UInt8](repeating: 0, count: 16 * 16 * 4)
        for y in 0..<16 {
            for x in 0..<16 {
                let value = UInt8((x).bayerMatrixValue(y, 16))
                let offset = (y * 16 + x) * 4
                bytes[offset] = value
                bytes[offset + 1] = value
                bytes[offset + 2] = value
                bytes[offset + 3] = 255
            }
        }
        let texture = DataTexture(TypedArray.uint8(bytes), 16, 16)
        texture.wrapS = RepeatWrapping
        texture.wrapT = RepeatWrapping
        texture.minFilter = NearestFilter
        texture.magFilter = NearestFilter
        texture.needsUpdate = true
        textureLock.withLock { _ in
            if let textureStorage {
                existing = textureStorage
            } else {
                textureStorage = texture
                existing = texture
            }
        }
        return existing ?? texture
    }
}
