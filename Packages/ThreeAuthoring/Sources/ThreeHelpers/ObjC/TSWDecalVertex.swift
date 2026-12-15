#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeHelpers
    import ThreeAnimation
    import ThreeAudio
    import ThreeControls
    import ThreeCurves
    import ThreeNodes
    import ThreeRenderMetal
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWDecalVertex)
    public final class TSWDecalVertex: NSObject {
        var value: DecalVertex

        public override init() {
            value = DecalVertex(Vector3())
            super.init()
        }

        init(value: DecalVertex) {
            self.value = value
            super.init()
        }

        @objc(initWithPosition:normal:)
        public init(position: TSWVector3, normal: TSWVector3?) {
            value = DecalVertex(position.value, normal?.value)
            super.init()
        }

        @objc public var position: TSWVector3 {
            get { TSWVector3(value: value.position) }
            set { value.position = newValue.value }
        }

        @objc public var normal: TSWVector3? {
            get { value.normal.map { TSWVector3(value: $0) } }
            set { value.normal = newValue?.value }
        }

        @objc public func clone() -> TSWDecalVertex {
            TSWDecalVertex(value: value.clone())
        }
    }
#endif
