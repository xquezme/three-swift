#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCore
    import ThreeMath

    @objc(TSWMatrix3)
    public final class TSWMatrix3: NSObject {
        var value: Matrix3
        public override init() {
            value = Matrix3()
            super.init()
        }
        init(value: Matrix3) {
            self.value = value
            super.init()
        }
        @objc public var elements: [NSNumber] { value.elements.map { NSNumber(value: $0) } }
        @objc(identity) public func identity() -> TSWMatrix3 {
            value.identity()
            return self
        }
        @objc(setElements:) public func setElements(_ elements: [Float]) {
            if elements.count == 9 { value.elements = elements }
        }
        @objc public func determinant() -> Float { value.determinant() }
        @objc public func clone() -> TSWMatrix3 { TSWMatrix3(value: value.clone()) }
        @objc(equals:) public func equals(_ other: TSWMatrix3) -> Bool { value.equals(other.value) }
        @objc public func toArray() -> [NSNumber] { value.toArray().map { NSNumber(value: $0) } }
    }

    @objc(TSWBox2)
    public final class TSWBox2: NSObject {
        var value: Box2
        public override init() {
            value = Box2()
            super.init()
        }
        @objc(initWithMin:max:) public init(min: TSWVector2, max: TSWVector2) {
            value = Box2(min.value, max.value)
            super.init()
        }
        init(value: Box2) {
            self.value = value
            super.init()
        }
        @objc public var min: TSWVector2 {
            get { TSWVector2(value: value.min) }
            set { value.min = newValue.value }
        }
        @objc public var max: TSWVector2 {
            get { TSWVector2(value: value.max) }
            set { value.max = newValue.value }
        }
        @objc public var isEmpty: Bool { value.isEmpty() }
        @objc public func clone() -> TSWBox2 { TSWBox2(value: value.clone()) }
        @objc(center) public func center() -> TSWVector2 {
            var out = Vector2()
            value.getCenter(&out)
            return TSWVector2(value: out)
        }
        @objc(size) public func size() -> TSWVector2 {
            var out = Vector2()
            value.getSize(&out)
            return TSWVector2(value: out)
        }
        @objc(containsPoint:) public func containsPoint(_ point: TSWVector2) -> Bool {
            value.containsPoint(point.value)
        }
        @objc(containsBox:) public func containsBox(_ box: TSWBox2) -> Bool { value.containsBox(box.value) }
        @objc(getParameter:target:) public func getParameter(_ point: TSWVector2, target: TSWVector2) -> TSWVector2 {
            var out = Vector2()
            value.getParameter(point.value, &out)
            target.value = out
            return target
        }
        @objc(intersectsBox:) public func intersectsBox(_ box: TSWBox2) -> Bool { value.intersectsBox(box.value) }
        @objc(clampPoint:target:) public func clampPoint(_ point: TSWVector2, target: TSWVector2) -> TSWVector2 {
            var out = Vector2()
            value.clampPoint(point.value, &out)
            target.value = out
            return target
        }
        @objc(distanceToPoint:) public func distanceToPoint(_ point: TSWVector2) -> Float {
            value.distanceToPoint(point.value)
        }
        @objc(equals:) public func equals(_ box: TSWBox2) -> Bool { value.equals(box.value) }
    }

    @objc(TSWOBB)
    public final class TSWOBB: NSObject {
        var value: OBB
        public override init() {
            value = OBB(center: Vector3(), halfSize: Vector3(1, 1, 1), rotation: Matrix3())
            super.init()
        }
        init(value: OBB) {
            self.value = value
            super.init()
        }
        @objc(initWithCenter:halfSize:rotation:) public init(
            center: TSWVector3,
            halfSize: TSWVector3,
            rotation: TSWMatrix3,
        ) {
            value = OBB(center: center.value, halfSize: halfSize.value, rotation: rotation.value)
            super.init()
        }
        @objc public var center: TSWVector3 {
            get { TSWVector3(value: value.center) }
            set { value.center = newValue.value }
        }
        @objc public var halfSize: TSWVector3 {
            get { TSWVector3(value: value.halfSize) }
            set { value.halfSize = newValue.value }
        }
        @objc public var rotation: TSWMatrix3 {
            get { TSWMatrix3(value: value.rotation) }
            set { value.rotation = newValue.value }
        }
        @objc(setCenter:halfSize:rotation:) public func set(
            center: TSWVector3,
            halfSize: TSWVector3,
            rotation: TSWMatrix3,
        ) {
            value.set(center: center.value, halfSize: halfSize.value, rotation: rotation.value)
        }
        @objc(copy:) @discardableResult public func copy(_ obb: TSWOBB) -> TSWOBB {
            value.copy(obb.value)
            return self
        }
        @objc public func clone() -> TSWOBB { TSWOBB(value: value.clone()) }
        @objc public func size() -> TSWVector3 {
            var out = Vector3()
            value.getSize(&out)
            return TSWVector3(value: out)
        }
        @objc(clampPoint:target:) public func clampPoint(_ point: TSWVector3, target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.clampPoint(point.value, &out)
            target.value = out
            return target
        }
        @objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool {
            value.containsPoint(point.value)
        }
        @objc(intersectsBox3:) public func intersectsBox3(_ box3: TSWBox3) -> Bool { value.intersectsBox3(box3.value) }
        @objc(intersectsSphere:) public func intersectsSphere(_ sphere: TSWSphere) -> Bool {
            value.intersectsSphere(sphere.value)
        }
        @objc(intersectsOBB:) public func intersectsOBB(_ obb: TSWOBB) -> Bool { value.intersectsOBB(obb.value) }
        @objc(fromBox3:) @discardableResult public func fromBox3(_ box3: TSWBox3) -> TSWOBB {
            value.fromBox3(box3.value)
            return self
        }
        @objc(applyMatrix4:) @discardableResult public func applyMatrix4(_ matrix: TSWMatrix4) -> TSWOBB {
            value.applyMatrix4(matrix.value)
            return self
        }
        @objc(equals:) public func equals(_ obb: TSWOBB) -> Bool { value.equals(obb.value) }
    }

    extension EventValue {
        static func tswFrom(_ value: Any) -> EventValue {
            if let string = value as? String { return .string(string) }
            if let bool = value as? Bool { return .bool(bool) }
            if let int = value as? Int { return .int(int) }
            if let double = value as? Double { return .double(double) }
            if let float = value as? Float { return .float(float) }
            return .object(value as AnyObject)
        }
    }

    @objc(TSWEvent)
    public final class TSWEvent: NSObject {
        let value: Event
        @objc(initWithType:) public init(type: String) {
            value = Event(type)
            super.init()
        }
        init(value: Event) {
            self.value = value
            super.init()
        }
        @objc public var type: String { value.type }
        @objc public var detailCount: Int { value.details.count }
        @objc(setDetailKey:value:) public func setDetail(key: String, value detail: Any) {
            value.details[key] = EventValue.tswFrom(detail)
        }
        @objc(detailForKey:) public func detail(key: String) -> Any? {
            guard let detail = value.details[key] else { return nil }
            switch detail {
            case .string(let value): return value
            case .int(let value): return value
            case .double(let value): return value
            case .float(let value): return value
            case .bool(let value): return value
            case .object(let value): return value
            case .payload(let value): return value
            case .array(let value): return value.map(Self.anyValue)
            case .dictionary(let value): return value.mapValues(Self.anyValue)
            }
        }

        private static func anyValue(_ detail: EventValue) -> Any? {
            switch detail {
            case .string(let value): return value
            case .int(let value): return value
            case .double(let value): return value
            case .float(let value): return value
            case .bool(let value): return value
            case .object(let value): return value
            case .payload(let value): return value
            case .array(let value): return value.map { anyValue($0) as Any }
            case .dictionary(let value): return value.mapValues { anyValue($0) as Any }
            }
        }
    }

    @objc(TSWLayers)
    public final class TSWLayers: NSObject {
        var value: Layers
        public override init() {
            value = Layers()
            super.init()
        }
        init(value: Layers) {
            self.value = value
            super.init()
        }
        @objc public var mask: UInt32 {
            get { value.mask }
            set { value.mask = newValue }
        }
        @objc(setLayer:) public func setLayer(_ layer: Int) { value.set(layer) }
        @objc(enableLayer:) public func enableLayer(_ layer: Int) { value.enable(layer) }
        @objc(disableLayer:) public func disableLayer(_ layer: Int) { value.disable(layer) }
        @objc(toggleLayer:) public func toggleLayer(_ layer: Int) { value.toggle(layer) }
        @objc public func enableAll() { value.enableAll() }
        @objc public func disableAll() { value.disableAll() }
        @objc(test:) public func test(_ layers: TSWLayers) -> Bool { value.test(layers.value) }
        @objc(isEnabled:) public func isEnabled(_ layer: Int) -> Bool { value.isEnabled(layer) }
    }

    @objc(TSWDataUtils)
    public final class TSWDataUtils: NSObject {
        @objc(toHalfFloat:) public static func toHalfFloat(_ value: Float) -> UInt16 { DataUtils.toHalfFloat(value) }
        @objc(fromHalfFloat:) public static func fromHalfFloat(_ value: UInt16) -> Float {
            DataUtils.fromHalfFloat(value)
        }
    }

    @objc(TSWColorHSV)
    public final class TSWColorHSV: NSObject {
        var h: Float
        var s: Float
        var v: Float
        @objc(initWithH:s:v:) public init(h: Float, s: Float, v: Float) {
            self.h = h
            self.s = s
            self.v = v
            super.init()
        }
        @objc public var hue: Float {
            get { h }
            set { h = newValue }
        }
        @objc public var saturation: Float {
            get { s }
            set { s = newValue }
        }
        @objc public var valueComponent: Float {
            get { v }
            set { v = newValue }
        }
    }

    @objc(TSWColorConverter)
    public final class TSWColorConverter: NSObject {
        @objc(setHSV:color:h:s:v:) @discardableResult
        public static func setHSV(_ hsv: TSWColorHSV, color: TSWColor, h: Float, s: Float, v: Float) -> TSWColor {
            var c = color.value
            ColorConverter.setHSV(&c, h, s, v)
            color.value = c
            hsv.h = h
            hsv.s = s
            hsv.v = v
            return color
        }
        @objc(getHSV:target:) @discardableResult
        public static func getHSV(_ color: TSWColor, target: TSWColorHSV) -> TSWColorHSV {
            var hsv = ColorConverter.HSV()
            ColorConverter.getHSV(color.value, &hsv)
            target.h = hsv.h
            target.s = hsv.s
            target.v = hsv.v
            return target
        }
    }
#endif
