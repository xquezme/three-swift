import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// The building palette used by generated skyscrapers.
public let buildingPalette: [Int] = [
    0xA8553C, 0x9C4A34,
    0x8A6A52, 0x7D6450,
    0xC4A370, 0xB89A6F, 0xC2B183,
    0xC6C0B2, 0xC6C0B2, 0xBDB7A8, 0xD1CCBE, 0xB4AFA1,
    0x9A988F, 0x8B8983, 0xA5A39A,
    0xDBD6CB,
    0x7C868D,
]

extension Float {
    /// Picks a building color from the palette using a seed.
    public func pickBuildingColor() -> Int {
        let h = Swift.abs(Foundation.sin(self * 12.9898) * 43758.5453)
        let fractional = h - Foundation.floor(h)
        return buildingPalette[Int(Foundation.floor(fractional * Float(buildingPalette.count)))]
    }
}
extension MeshStandardMaterial {
    /// Creates the standard masonry material for generated skyscrapers.
    public static func createSkyscraperMaterial(
        buildingBase: Color = Color(0xC6C0B2),
        interiors: Bool = true,
        weathering: Bool = true,
        relief: Bool = true,
    ) -> MeshStandardMaterial {
        let material = MeshStandardMaterial()
        material.color.copy(buildingBase)
        material.roughness = 0.86
        material.metalness = 0.02
        return material
    }
}

/// A procedural masonry skyscraper generator.
///
/// ```js
/// const tower = new SkyscraperGenerator( { seed: 35 } ).build();
/// ```
///
/// ```swift
/// let tower = SkyscraperGenerator(parameters: options).build()
/// ```
public final class SkyscraperGenerator {
    /// Generator defaults matching the Three.js parameter set.
    public struct Options: Sendable {
        public var seed: Float = 35
        public var totalHeight: Float = 140
        public var floorHeight: Float = 4
        public var bayWidth: Float = 2.6
        public var stringCourseEvery: Int = 6
        public var chamferWidth: Float = 4
        public var chamferCornerX: Float = 1
        public var chamferCornerZ: Float = 1
        public var setbackDepth: Float = 1.5
        public var acChance: Float = 0.12
        public var width: Float = 24
        public var depth: Float = 24

        public init() {}
    }

    public static let defaults = Options()
    public var parameters: Options
    public var material: Material?
    public var mesh: Mesh?

    public init(parameters: Options = Options(), material: Material? = nil) {
        self.parameters = parameters
        self.material = material
    }

    @discardableResult
    public func setParameters(_ update: (inout Options) -> Void) -> SkyscraperGenerator {
        update(&parameters)
        return self
    }

    /// Builds a tower mesh from the current parameters.
    public func build() -> Mesh {
        dispose()
        let p = parameters
        let floors = Swift.max(3, Int((p.totalHeight / p.floorHeight).rounded()))
        let height = Float(floors) * p.floorHeight
        let width = Swift.max(p.bayWidth * 2, p.width)
        let depth = Swift.max(p.bayWidth * 2, p.depth)
        let baseFloors = Swift.max(1, Int((Float(floors) * 0.2).rounded()))
        let crownFloors = Swift.max(1, Int((Float(floors) * 0.15).rounded()))
        let shaftFloors = Swift.max(1, floors - baseFloors - crownFloors)
        let baseHeight = Float(baseFloors) * p.floorHeight
        let shaftHeight = Float(shaftFloors) * p.floorHeight
        let crownHeight = Float(crownFloors) * p.floorHeight
        let inset = Swift.max(0.3, p.setbackDepth * p.bayWidth)
        let crownWidth = Swift.max(p.bayWidth * 2, width - inset * 2)
        let crownDepth = Swift.max(p.bayWidth * 2, depth - inset * 2)

        var parts: [BufferGeometry] = []
        let base = BoxGeometry(width, baseHeight, depth)
        base.translate(0, baseHeight / 2, 0)
        parts.append(base)
        let shaft = BoxGeometry(width, shaftHeight, depth)
        shaft.translate(0, baseHeight + shaftHeight / 2, 0)
        parts.append(shaft)
        let crown = BoxGeometry(crownWidth, crownHeight, crownDepth)
        crown.translate(0, baseHeight + shaftHeight + crownHeight / 2, 0)
        parts.append(crown)
        let capHeight = Swift.max(0.25, p.floorHeight * 0.2)
        let cap = BoxGeometry(crownWidth * 1.05, capHeight, crownDepth * 1.05)
        cap.translate(0, height + capHeight / 2, 0)
        parts.append(cap)
        let merged = BufferGeometryUtils.mergeGeometries(parts) ?? shaft
        let positionCount = merged.attributes[.position]?.count ?? 0
        merged.setAttribute(.partId, Float32BufferAttribute([Float](repeating: 0, count: positionCount), 1))
        merged.computeBoundingBox()
        merged.computeBoundingSphere()
        let buildingColor = Color((p.seed).pickBuildingColor())
        let towerMaterial = material ?? MeshStandardMaterial.createSkyscraperMaterial(buildingBase: buildingColor)
        if material == nil, let standard = towerMaterial as? MeshStandardMaterial {
            standard.color.copy(buildingColor)
        }
        let result = Mesh(merged, towerMaterial)
        result.name = "Skyscraper"
        result.castShadow = true
        result.receiveShadow = true
        mesh = result
        return result
    }

    /// Rebuilds the tower mesh.
    public func rebuild() -> Mesh { build() }

    /// Releases generated geometry and mesh resources.
    public func dispose() {
        mesh?.geometry.dispose()
        if material == nil { mesh?.material.dispose() }
        mesh = nil
    }
}
