import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

/// A uniform volumetric grid of light probes.
///
/// ```js
/// const grid = new LightProbeGrid( 4, 4, 4 );
/// ```
///
/// ```swift
/// let grid = LightProbeGrid(width: 4, height: 4, depth: 4)
/// ```
public class LightProbeGrid: Light {
    public let isLightProbeGrid = true
    public var width: Float
    public var height: Float
    public var depth: Float
    public var resolution: Vector3
    public var boundingBox = Box3()
    public var priority: Int = 0
    public var texture: Texture?

    public required init() {
        width = 1
        height = 1
        depth = 1
        resolution = Vector3(1, 1, 1)
        super.init()
        type = "LightProbeGrid"
        color = Color(0xffffff)
        intensity = 1
        updateBoundingBox()
    }

    public init(
        width: Float = 1,
        height: Float = 1,
        depth: Float = 1,
        widthProbes: Int? = nil,
        heightProbes: Int? = nil,
        depthProbes: Int? = nil,
    ) {
        self.width = width
        self.height = height
        self.depth = depth
        resolution = Vector3(
            Float(widthProbes ?? Swift.max(1, Int(width.rounded()))),
            Float(heightProbes ?? Swift.max(1, Int(height.rounded()))),
            Float(depthProbes ?? Swift.max(1, Int(depth.rounded()))),
        )
        super.init()
        type = "LightProbeGrid"
        color = Color(0xffffff)
        updateBoundingBox()
    }

    /// Returns the world-space center of a probe cell.
    public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int) -> Vector3 {
        let w = width
        let h = height
        let d = depth
        let rx = Swift.max(resolution.x, 1)
        let ry = Swift.max(resolution.y, 1)
        let rz = Swift.max(resolution.z, 1)
        return Vector3(
            position.x - w / 2 + (Float(ix) + 0.5) * w / rx,
            position.y - h / 2 + (Float(iy) + 0.5) * h / ry,
            position.z - d / 2 + (Float(iz) + 0.5) * d / rz,
        )
    }

    public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int, target: inout Vector3) {
        target.copy(getProbePosition(ix, iy, iz))
    }

    /// Recomputes the probe grid bounding box.
    public func updateBoundingBox() {
        boundingBox.setFromCenterAndSize(position, Vector3(width, height, depth))
    }

    /// Releases generated probe textures.
    public override func dispose() {
        texture?.dispose()
        texture = nil
    }
}
