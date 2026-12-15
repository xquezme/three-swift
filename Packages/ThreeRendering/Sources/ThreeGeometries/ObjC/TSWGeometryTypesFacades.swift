#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeGeometries
    import ThreeCurves
    import ThreeCore
    import ThreeMath

    @objc(TSWGeometryGroup)
    public final class TSWGeometryGroup: NSObject {
        var value: GeometryGroup
        @objc(initWithStart:count:materialIndex:) public init(start: Int, count: Int, materialIndex: Int) {
            value = GeometryGroup(start: start, count: count, materialIndex: materialIndex)
            super.init()
        }
        public override init() {
            value = GeometryGroup(start: 0, count: 0, materialIndex: 0)
            super.init()
        }
        @objc public var start: Int {
            get { value.start }
            set { value.start = newValue }
        }
        @objc public var count: Int {
            get { value.count }
            set { value.count = newValue }
        }
        @objc public var materialIndex: Int {
            get { value.materialIndex }
            set { value.materialIndex = newValue }
        }
    }

    @objc(TSWDrawRange)
    public final class TSWDrawRange: NSObject {
        var value: DrawRange
        public override init() {
            value = DrawRange()
            super.init()
        }
        @objc(initWithStart:count:) public init(start: Int, count: Float) {
            value = DrawRange(start: start, count: count)
            super.init()
        }
        @objc public var start: Int {
            get { value.start }
            set { value.start = newValue }
        }
        @objc public var count: Float {
            get { value.count }
            set { value.count = newValue }
        }
    }
#endif
