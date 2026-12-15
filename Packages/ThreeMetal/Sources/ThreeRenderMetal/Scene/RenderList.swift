import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeObjects

/// One drawable object collected for a scene render, with the keys used by Three.js render-list sorting.
struct SceneRenderItem {
    /// The drawable family selected for this render item.
    enum Kind: Sendable {
        case mesh
        case line
        case lineSegments
        case lineLoop
        case points
        case sprite
    }

    let object: Object3D
    let kind: Kind
    let geometry: BufferGeometry?
    let material: Material
    let groupOrder: Int
    let renderOrder: Int
    let z: Float
    let id: Int
}

/// Opaque and transparent draw lists sorted with the Three.js painter sort rules.
struct SceneRenderList {
    var opaque: [SceneRenderItem] = []
    var transparent: [SceneRenderItem] = []

    mutating func removeAll() {
        opaque.removeAll(keepingCapacity: true)
        transparent.removeAll(keepingCapacity: true)
    }

    mutating func append(_ item: SceneRenderItem) {
        let isTransmissive = ((item.material as? MeshPhysicalMaterial)?.transmission ?? 0) > 0
        if item.material.transparent || isTransmissive {
            transparent.append(item)
        } else {
            opaque.append(item)
        }
    }

    mutating func sort() {
        opaque.sort { a, b in
            if a.groupOrder != b.groupOrder { return a.groupOrder < b.groupOrder }
            if a.renderOrder != b.renderOrder { return a.renderOrder < b.renderOrder }
            if a.material.id != b.material.id { return a.material.id < b.material.id }
            if a.z != b.z { return a.z < b.z }
            return a.id < b.id
        }
        transparent.sort { a, b in
            if a.groupOrder != b.groupOrder { return a.groupOrder < b.groupOrder }
            if a.renderOrder != b.renderOrder { return a.renderOrder < b.renderOrder }
            if a.z != b.z { return a.z > b.z }
            return a.id < b.id
        }
    }
}
