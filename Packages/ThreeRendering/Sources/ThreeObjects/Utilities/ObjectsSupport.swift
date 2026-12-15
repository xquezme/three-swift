@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath

extension BufferGeometry {
    func readableGeometryAttribute(_ name: GeometryAttributeName) -> (any BufferAttributeReadable)? {
        self.attributes[name] as? any BufferAttributeReadable
    }
}

extension Dictionary where Key == String, Value == Any {
    func addingObjectJSONMetadata() -> [String: Any] {
        var result = self
        result["metadata"] =
            [
                "version": 4.7,
                "type": "Object",
                "generator": "Object3D.toJSON",
            ] as [String: Any]
        return result
    }
}
