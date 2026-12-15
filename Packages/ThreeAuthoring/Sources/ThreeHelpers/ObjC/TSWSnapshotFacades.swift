#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCore
    import ThreeGeometries
    import ThreeMath

    @objc(TSWBufferAttributeSnapshot)
    public final class TSWBufferAttributeSnapshot: NSObject {
        let value: BufferAttributeSnapshot

        init(value: BufferAttributeSnapshot) {
            self.value = value
            super.init()
        }

        @objc(initWithAttribute:)
        public convenience init(attribute: TSWBufferAttribute) {
            self.init(value: attribute.attribute.snapshot())
        }

        @objc(initWithName:array:itemSize:count:normalized:isPacked:packingMethod:bytes:usage:gpuType:version:)
        public init(
            name: String,
            array: TSWTypedArray,
            itemSize: Int,
            count: Int,
            normalized: Bool,
            isPacked: Bool,
            packingMethod: TSWAttributePackingMethod?,
            bytes: NSNumber?,
            usage: TSWUsage,
            gpuType: TSWTextureDataType,
            version: Int,
        ) {
            self.value = BufferAttributeSnapshot(
                name: name,
                array: array.value,
                itemSize: itemSize,
                count: count,
                normalized: normalized,
                isPacked: isPacked,
                packingMethod: packingMethod?.value,
                bytes: bytes?.intValue,
                usage: usage.value,
                gpuType: gpuType.value,
                version: version,
            )
            super.init()
        }

        @objc public var name: String { value.name }
        @objc public var array: TSWTypedArray { TSWTypedArray(value: value.array) }
        @objc public var itemSize: Int { value.itemSize }
        @objc public var count: Int { value.count }
        @objc public var normalized: Bool { value.normalized }
        @objc public var isPacked: Bool { value.isPacked }
        @objc public var packingMethod: TSWAttributePackingMethod? {
            value.packingMethod.map { TSWAttributePackingMethod(value: $0) }
        }

        @objc public var bytes: Int { value.bytes ?? 0 }
        @objc public var hasBytes: Bool { value.bytes != nil }
        @objc public var usage: TSWUsage { TSWUsage(value: value.usage) }
        @objc public var gpuType: TSWTextureDataType { TSWTextureDataType(value: value.gpuType) }
        @objc public var version: Int { value.version }

        @objc(copySnapshot) public func copy() -> TSWBufferAttributeSnapshot {
            TSWBufferAttributeSnapshot(value: value.copy())
        }
    }

    @objc(TSWTransformSnapshot)
    public final class TSWTransformSnapshot: NSObject {
        let value: TransformSnapshot

        init(value: TransformSnapshot) {
            self.value = value
            super.init()
        }

        @objc(initWithObject:)
        public convenience init(object: TSWObject3D) {
            self.init(value: object.object.transformSnapshot())
        }

        @objc public var id: Int { value.id }
        @objc public var name: String { value.name }
        @objc public var type: TSWObject3DType { TSWObject3DType(value: value.type) }
        @objc public var parentID: Int { value.parentID ?? 0 }
        @objc public var hasParentID: Bool { value.parentID != nil }
        @objc public var childrenIDs: [Int] { value.childrenIDs }
        @objc public var position: TSWVector3 { TSWVector3(value: value.position) }
        @objc public var rotation: TSWEuler { TSWEuler(value: value.rotation) }
        @objc public var quaternion: TSWQuaternion { TSWQuaternion(value: value.quaternion) }
        @objc public var scale: TSWVector3 { TSWVector3(value: value.scale) }
        @objc public var matrix: TSWMatrix4 { TSWMatrix4(value: value.matrix) }
        @objc public var matrixWorld: TSWMatrix4 { TSWMatrix4(value: value.matrixWorld) }
        @objc public var modelViewMatrix: TSWMatrix4 { TSWMatrix4(value: value.modelViewMatrix) }
        @objc public var normalMatrix: TSWMatrix3 { TSWMatrix3(value: value.normalMatrix) }
        @objc public var matrixAutoUpdate: Bool { value.matrixAutoUpdate }
        @objc public var matrixWorldAutoUpdate: Bool { value.matrixWorldAutoUpdate }
        @objc public var matrixWorldNeedsUpdate: Bool { value.matrixWorldNeedsUpdate }
        @objc public var visible: Bool { value.visible }
        @objc public var castShadow: Bool { value.castShadow }
        @objc public var receiveShadow: Bool { value.receiveShadow }
        @objc public var frustumCulled: Bool { value.frustumCulled }
        @objc public var renderOrder: Int { value.renderOrder }
        @objc public var layers: TSWLayers { TSWLayers(value: value.layers) }
    }

    @objc(TSWBufferGeometrySnapshot)
    public final class TSWBufferGeometrySnapshot: NSObject {
        let value: BufferGeometrySnapshot

        init(value: BufferGeometrySnapshot) {
            self.value = value
            super.init()
        }

        @objc(initWithGeometry:)
        public convenience init(geometry: TSWGeometry) {
            self.init(value: geometry.geometry.snapshot())
        }

        @objc public var id: Int { value.id }
        @objc public var name: String { value.name }
        @objc public var type: TSWGeometryType { TSWGeometryType(value: value.type) }
        @objc public var attributes: [String: TSWBufferAttributeSnapshot] {
            Dictionary(
                uniqueKeysWithValues: value.attributes.map { key, attribute in
                    (key.rawValue, TSWBufferAttributeSnapshot(value: attribute))
                }
            )
        }

        @objc public var morphAttributes: [String: [TSWBufferAttributeSnapshot]] {
            Dictionary(
                uniqueKeysWithValues: value.morphAttributes.map { key, attributes in
                    (key.rawValue, attributes.map { TSWBufferAttributeSnapshot(value: $0) })
                }
            )
        }

        @objc public var boundingBox: TSWBox3? {
            value.boundingBox.map { TSWBox3(value: $0) }
        }

        @objc public var boundingSphere: TSWSphere? {
            value.boundingSphere.map { TSWSphere(value: $0) }
        }

        @objc public var index: TSWBufferAttributeSnapshot? {
            value.index.map { TSWBufferAttributeSnapshot(value: $0) }
        }

        @objc public var groups: [TSWGeometryGroup] {
            value.groups.map { TSWGeometryGroup(start: $0.start, count: $0.count, materialIndex: $0.materialIndex) }
        }

        @objc public var drawRange: TSWDrawRange {
            TSWDrawRange(start: value.drawRange.start, count: value.drawRange.count)
        }

        @objc public var morphTargetsRelative: Bool { value.morphTargetsRelative }
    }

    extension TSWBufferAttribute {
        @objc public func snapshot() -> TSWBufferAttributeSnapshot {
            TSWBufferAttributeSnapshot(attribute: self)
        }
    }

    extension TSWObject3D {
        @objc public func transformSnapshot() -> TSWTransformSnapshot {
            TSWTransformSnapshot(object: self)
        }
    }

    extension TSWGeometry {
        @objc public func snapshot() -> TSWBufferGeometrySnapshot {
            TSWBufferGeometrySnapshot(geometry: self)
        }
    }
#endif
