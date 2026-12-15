import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// Generates a city block grid with towers, sidewalks, roads, and street furniture.
///
/// ```js
/// const city = new CityGenerator( { blocksX: 2, blocksZ: 2 } ).build();
/// ```
///
/// ```swift
/// let city = CityGenerator(parameters: options).build()
/// ```
public final class CityGenerator {
    /// Generator defaults matching the Three.js parameter set.
    public struct Options: Sendable {
        public var seed: Float = 1
        public var street: Float = 22
        public var lot: Float = 30
        public var lotsX: Int = 3
        public var lotsZ: Int = 2
        public var blocksX: Int = 2
        public var blocksZ: Int = 2
        public var curbHeight: Float = 0.15
        public var curbRadius: Float = 5
        public var sidewalkWidth: Float = 5

        public init() {}
    }

    /// Derived block and city dimensions.
    public struct Layout: Sendable {
        public let street: Float
        public let lot: Float
        public let lotsX: Int
        public let lotsZ: Int
        public let blocksX: Int
        public let blocksZ: Int
        public let blockW: Float
        public let blockD: Float
        public let sidewalkWidth: Float
        public let innerLotX: Float
        public let innerLotZ: Float
        public let cityW: Float
        public let cityD: Float
    }

    /// A tower box recorded during build for proxy generation.
    public struct Tower: Sendable {
        public var x: Float
        public var y: Float
        public var z: Float
        public var w: Float
        public var h: Float
        public var d: Float
    }

    public static let defaults = Options()
    public var parameters: Options
    public private(set) var layout: Layout
    public var generators: [SkyscraperGenerator] = []
    public var towers: [Tower] = []
    public var group: Group?

    public init(parameters: Options = Options()) {
        self.parameters = parameters
        layout = CityGenerator.makeLayout(parameters)
    }

    /// Builds the city group and returns it.
    public func build(materials: [String: Material] = [:]) -> Group {
        dispose()
        let group = Group()
        group.name = "City"
        let layout = self.layout
        let curb = parameters.curbHeight
        let sw = parameters.sidewalkWidth
        let random = CityGenerator.makeRandom(UInt32(bitPattern: Int32(parameters.seed)))
        let roadMaterial = materials["road"] ?? (layout).createRoadMaterial()
        let buildingMaterial = materials["building"] ?? (layout).createBuildingMaterial(seed: parameters.seed)
        if layout.cityW > 0 && layout.cityD > 0 {
            let road = BoxGeometry(layout.cityW, Swift.max(0.05, curb * 0.25), layout.cityD)
            road.translate(0, -curb / 2, 0)
            let roadMesh = Mesh(road, roadMaterial)
            roadMesh.name = "Road"
            roadMesh.receiveShadow = true
            group.add(roadMesh)
        }
        for bx in 0..<layout.blocksX {
            for bz in 0..<layout.blocksZ {
                let blockX = -layout.cityW / 2 + Float(bx) * (layout.blockW + layout.street)
                let blockZ = -layout.cityD / 2 + Float(bz) * (layout.blockD + layout.street)
                if curb > 0 {
                    let slab = BoxGeometry(layout.blockW, curb, layout.blockD)
                    slab.translate(blockX + layout.blockW / 2, curb / 2, blockZ + layout.blockD / 2)
                    let sidewalk = Mesh(slab, buildingMaterial)
                    sidewalk.name = "Sidewalk"
                    sidewalk.receiveShadow = true
                    group.add(sidewalk)
                }
                for lx in 0..<layout.lotsX {
                    for lz in 0..<layout.lotsZ {
                        let farm = Swift.max(layout.innerLotX, 1)
                        let depthLot = Swift.max(layout.innerLotZ, 1)
                        let cx = blockX + sw + (Float(lx) + 0.5) * farm
                        let cz = blockZ + sw + (Float(lz) + 0.5) * depthLot
                        var options = SkyscraperGenerator.Options()
                        options.seed = parameters.seed + Float(bx * 97 + bz * 53 + lx * 17 + lz * 7)
                        options.totalHeight = 28 + random() * 42
                        options.floorHeight = 3.6
                        options.bayWidth = 2.6
                        options.width = Swift.max(4, farm * 0.72)
                        options.depth = Swift.max(4, depthLot * 0.72)
                        let generator = SkyscraperGenerator(parameters: options)
                        let mesh = generator.build()
                        mesh.position.x = cx
                        mesh.position.y = curb
                        mesh.position.z = cz
                        group.add(mesh)
                        generators.append(generator)
                        let height = mesh.geometry.boundingBox?.max.y ?? options.totalHeight
                        towers.append(
                            Tower(
                                x: cx,
                                y: curb + height / 2,
                                z: cz,
                                w: options.width,
                                h: height,
                                d: options.depth,
                            )
                        )
                    }
                }
            }
        }
        self.group = group
        return group
    }

    /// Builds a simple instanced box proxy for the generated towers.
    public func buildProxy() -> InstancedMesh {
        let material = MeshStandardMaterial()
        material.roughness = 0.4
        material.metalness = 0.4
        material.color = Color(0x817b73)
        let mesh = InstancedMesh(BoxGeometry(1, 1, 1), material, Swift.max(towers.count, 1))
        mesh.name = "CityProxy"
        for (index, tower) in towers.enumerated() {
            var matrix = Matrix4()
            matrix.makeScale(tower.w, tower.h, tower.d)
            matrix.setPosition(tower.x, tower.y, tower.z)
            mesh.setMatrixAt(index, matrix)
        }
        mesh.count = towers.count
        mesh.castShadow = true
        mesh.receiveShadow = true
        mesh.computeBoundingSphere()
        return mesh
    }

    /// Releases generated geometry and groups.
    public func dispose() {
        for generator in generators {
            generator.dispose()
        }
        generators.removeAll()
        group?.traverse { object in
            (object as? Mesh)?.dispose()
        }
        group = nil
        towers.removeAll()
    }

    private static func makeLayout(_ p: Options) -> Layout {
        let blockW = Float(p.lotsX) * p.lot
        let blockD = Float(p.lotsZ) * p.lot
        let innerLotX = (blockW - 2 * p.sidewalkWidth) / Float(Swift.max(p.lotsX, 1))
        let innerLotZ = (blockD - 2 * p.sidewalkWidth) / Float(Swift.max(p.lotsZ, 1))
        let cityW = Float(p.blocksX) * blockW + Float(Swift.max(p.blocksX - 1, 0)) * p.street
        let cityD = Float(p.blocksZ) * blockD + Float(Swift.max(p.blocksZ - 1, 0)) * p.street
        return Layout(
            street: p.street,
            lot: p.lot,
            lotsX: p.lotsX,
            lotsZ: p.lotsZ,
            blocksX: p.blocksX,
            blocksZ: p.blocksZ,
            blockW: blockW,
            blockD: blockD,
            sidewalkWidth: p.sidewalkWidth,
            innerLotX: innerLotX,
            innerLotZ: innerLotZ,
            cityW: cityW,
            cityD: cityD,
        )
    }

    private static func makeRandom(_ seed: UInt32) -> () -> Float {
        var s = seed == 0 ? UInt32(1) : seed
        return {
            s = s &+ 0x6D2B_79F5
            var t = (s ^ (s >> 15)) &* (s | 1)
            t = (t &+ ((t ^ (t >> 7)) &* (t | 61))) ^ t
            return Float((t ^ (t >> 14)) >> 0) / 4_294_967_296
        }
    }
}
extension CityGenerator.Layout {
    /// Creates a standard building material for city blocks.
    public func createBuildingMaterial(seed: Float = 0) -> MeshStandardMaterial {
        let colorValue = (seed).pickBuildingColor()
        let material = MeshStandardMaterial()
        material.color = Color(colorValue)
        material.roughness = 0.75
        material.metalness = 0.05
        material.name = "CityBuildingMaterial"
        return material
    }
}
extension CityGenerator.Layout {
    /// Creates a standard road surface material for city blocks.
    public func createRoadMaterial() -> MeshStandardMaterial {
        let material = MeshStandardMaterial()
        material.color = Color(0x303236)
        material.roughness = 0.92
        material.metalness = 0
        material.name = "CityRoadMaterial"
        return material
    }
}
