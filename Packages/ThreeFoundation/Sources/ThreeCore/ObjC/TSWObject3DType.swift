#if THREE_SWIFT_OBJC
    import Foundation

    @objc(TSWObject3DType)
    public final class TSWObject3DType: NSObject {
        let value: Object3DType

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            value = Object3DType(rawValue: rawValue) ?? .custom(rawValue)
            super.init()
        }

        init(value: Object3DType) {
            self.value = value
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }

        @objc(equals:)
        public func equals(_ other: TSWObject3DType) -> Bool {
            value == other.value
        }

        @objc public static var object3D: TSWObject3DType { TSWObject3DType(value: .object3D) }
        @objc public static var group: TSWObject3DType { TSWObject3DType(value: .group) }
        @objc public static var scene: TSWObject3DType { TSWObject3DType(value: .scene) }
        @objc public static var mesh: TSWObject3DType { TSWObject3DType(value: .mesh) }
        @objc public static var instancedMesh: TSWObject3DType { TSWObject3DType(value: .instancedMesh) }
        @objc public static var batchedMesh: TSWObject3DType { TSWObject3DType(value: .batchedMesh) }
        @objc public static var skinnedMesh: TSWObject3DType { TSWObject3DType(value: .skinnedMesh) }
        @objc public static var bone: TSWObject3DType { TSWObject3DType(value: .bone) }
        @objc public static var line: TSWObject3DType { TSWObject3DType(value: .line) }
        @objc public static var lineSegments: TSWObject3DType { TSWObject3DType(value: .lineSegments) }
        @objc public static var lineLoop: TSWObject3DType { TSWObject3DType(value: .lineLoop) }
        @objc public static var points: TSWObject3DType { TSWObject3DType(value: .points) }
        @objc public static var sprite: TSWObject3DType { TSWObject3DType(value: .sprite) }
        @objc public static var camera: TSWObject3DType { TSWObject3DType(value: .camera) }
        @objc public static var perspectiveCamera: TSWObject3DType { TSWObject3DType(value: .perspectiveCamera) }
        @objc public static var orthographicCamera: TSWObject3DType { TSWObject3DType(value: .orthographicCamera) }
        @objc public static var arrayCamera: TSWObject3DType { TSWObject3DType(value: .arrayCamera) }
        @objc public static var cubeCamera: TSWObject3DType { TSWObject3DType(value: .cubeCamera) }
        @objc public static var stereoCamera: TSWObject3DType { TSWObject3DType(value: .stereoCamera) }
        @objc public static var light: TSWObject3DType { TSWObject3DType(value: .light) }
        @objc public static var ambientLight: TSWObject3DType { TSWObject3DType(value: .ambientLight) }
        @objc public static var directionalLight: TSWObject3DType { TSWObject3DType(value: .directionalLight) }
        @objc public static var hemisphereLight: TSWObject3DType { TSWObject3DType(value: .hemisphereLight) }
        @objc public static var pointLight: TSWObject3DType { TSWObject3DType(value: .pointLight) }
        @objc public static var spotLight: TSWObject3DType { TSWObject3DType(value: .spotLight) }
        @objc public static var rectAreaLight: TSWObject3DType { TSWObject3DType(value: .rectAreaLight) }
        @objc public static var lightProbe: TSWObject3DType { TSWObject3DType(value: .lightProbe) }
        @objc public static var lod: TSWObject3DType { TSWObject3DType(value: .lod) }
        @objc public static var clippingGroup: TSWObject3DType { TSWObject3DType(value: .clippingGroup) }
        @objc public static var sky: TSWObject3DType { TSWObject3DType(value: .sky) }
        @objc public static var skyMesh: TSWObject3DType { TSWObject3DType(value: .skyMesh) }
        @objc public static var waterMesh: TSWObject3DType { TSWObject3DType(value: .waterMesh) }
        @objc public static var water2Mesh: TSWObject3DType { TSWObject3DType(value: .water2Mesh) }
        @objc public static var sunLight: TSWObject3DType { TSWObject3DType(value: .sunLight) }
        @objc public static var gaussianSplat: TSWObject3DType { TSWObject3DType(value: .gaussianSplat) }
    }
#endif
