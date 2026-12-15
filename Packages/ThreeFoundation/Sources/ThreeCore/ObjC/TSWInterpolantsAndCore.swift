#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCore
    import ThreeMath

    @objc(TSWCache)
    public final class TSWCache: NSObject {
        @objc public static var enabled: Bool {
            get { Cache.enabled }
            set { Cache.enabled = newValue }
        }
        @objc public static var fileCount: Int { Cache.count }
        @objc public static var keys: [String] { Cache.keys }
        @objc(addKey:file:) public static func add(_ key: String, file: Any) { Cache.add(key, file) }
        @objc(get:) public static func get(_ key: String) -> Any? { Cache.get(key, as: Any.self) }
        @objc(remove:) public static func remove(_ key: String) { Cache.remove(key) }
        @objc public static func clear() { Cache.clear() }
    }

    @objc(TSWInterpolantSettings)
    public final class TSWInterpolantSettings: NSObject {
        var value: InterpolantSettings
        public override init() {
            value = InterpolantSettings()
            super.init()
        }
        @objc(initWithEndingStart:endingEnd:) public init(endingStart: Int, endingEnd: Int) {
            value = InterpolantSettings(
                endingStart: InterpolantEnding(rawValue: endingStart) ?? .zeroCurvature,
                endingEnd: InterpolantEnding(rawValue: endingEnd) ?? .zeroCurvature,
            )
            super.init()
        }
        @objc public var endingStart: Int {
            get { value.endingStart.rawValue }
            set { value.endingStart = InterpolantEnding(rawValue: newValue) ?? .zeroCurvature }
        }
        @objc public var endingEnd: Int {
            get { value.endingEnd.rawValue }
            set { value.endingEnd = InterpolantEnding(rawValue: newValue) ?? .zeroCurvature }
        }
    }

    @objc(TSWLinearInterpolant)
    public final class TSWLinearInterpolant: NSObject {
        var value: LinearInterpolant
        @objc(initWithParameterPositions:sampleValues:sampleSize:) public init(
            parameterPositions: [Float],
            sampleValues: [Float],
            sampleSize: Int,
        ) {
            value = LinearInterpolant(parameterPositions, sampleValues, sampleSize)
            super.init()
        }
        @objc public var parameterPositions: [Float] {
            get { value.parameterPositions }
            set { value.parameterPositions = newValue }
        }
        @objc public var sampleValues: [Float] {
            get { value.sampleValues }
            set { value.sampleValues = newValue }
        }
        @objc public var valueSize: Int {
            get { value.valueSize }
            set { value.valueSize = newValue }
        }
        @objc public var resultBuffer: [Float] {
            get { value.resultBuffer }
            set { value.resultBuffer = newValue }
        }
        @objc(evaluate:) public func evaluate(_ t: Float) -> [NSNumber] {
            value.evaluate(t).map { NSNumber(value: $0) }
        }
    }

    @objc(TSWCubicInterpolant)
    public final class TSWCubicInterpolant: NSObject {
        var value: CubicInterpolant
        @objc(initWithParameterPositions:sampleValues:sampleSize:) public init(
            parameterPositions: [Float],
            sampleValues: [Float],
            sampleSize: Int,
        ) {
            value = CubicInterpolant(parameterPositions, sampleValues, sampleSize)
            super.init()
        }
        @objc public var parameterPositions: [Float] {
            get { value.parameterPositions }
            set { value.parameterPositions = newValue }
        }
        @objc public var sampleValues: [Float] {
            get { value.sampleValues }
            set { value.sampleValues = newValue }
        }
        @objc public var valueSize: Int {
            get { value.valueSize }
            set { value.valueSize = newValue }
        }
        @objc public var settings: TSWInterpolantSettings? {
            get {
                value.settings.map {
                    let s = TSWInterpolantSettings()
                    s.value = $0
                    return s
                }
            }
            set { value.settings = newValue?.value }
        }
        @objc(evaluate:) public func evaluate(_ t: Float) -> [NSNumber] {
            value.evaluate(t).map { NSNumber(value: $0) }
        }
    }

    @objc(TSWDiscreteInterpolant)
    public final class TSWDiscreteInterpolant: NSObject {
        var value: DiscreteInterpolant
        @objc(initWithParameterPositions:sampleValues:sampleSize:) public init(
            parameterPositions: [Float],
            sampleValues: [Float],
            sampleSize: Int,
        ) {
            value = DiscreteInterpolant(parameterPositions, sampleValues, sampleSize)
            super.init()
        }
        @objc public var parameterPositions: [Float] {
            get { value.parameterPositions }
            set { value.parameterPositions = newValue }
        }
        @objc public var sampleValues: [Float] {
            get { value.sampleValues }
            set { value.sampleValues = newValue }
        }
        @objc public var valueSize: Int {
            get { value.valueSize }
            set { value.valueSize = newValue }
        }
        @objc(evaluate:) public func evaluate(_ t: Float) -> [NSNumber] {
            value.evaluate(t).map { NSNumber(value: $0) }
        }
    }

    @objc(TSWQuaternionLinearInterpolant)
    public final class TSWQuaternionLinearInterpolant: NSObject {
        var value: QuaternionLinearInterpolant
        @objc(initWithParameterPositions:sampleValues:sampleSize:) public init(
            parameterPositions: [Float],
            sampleValues: [Float],
            sampleSize: Int,
        ) {
            value = QuaternionLinearInterpolant(parameterPositions, sampleValues, sampleSize)
            super.init()
        }
        @objc public var parameterPositions: [Float] {
            get { value.parameterPositions }
            set { value.parameterPositions = newValue }
        }
        @objc public var sampleValues: [Float] {
            get { value.sampleValues }
            set { value.sampleValues = newValue }
        }
        @objc public var valueSize: Int {
            get { value.valueSize }
            set { value.valueSize = newValue }
        }
        @objc(evaluate:) public func evaluate(_ t: Float) -> [NSNumber] {
            value.evaluate(t).map { NSNumber(value: $0) }
        }
    }

    @objc(TSWFrustum)
    public final class TSWFrustum: NSObject {
        var value: Frustum
        public override init() {
            value = Frustum()
            super.init()
        }
        @objc(initWithPlanes:) public init(planes: [TSWPlane]) {
            value = Frustum(
                planes.count > 0 ? planes[0].value : Plane(),
                planes.count > 1 ? planes[1].value : Plane(),
                planes.count > 2 ? planes[2].value : Plane(),
                planes.count > 3 ? planes[3].value : Plane(),
                planes.count > 4 ? planes[4].value : Plane(),
                planes.count > 5 ? planes[5].value : Plane(),
            )
            super.init()
        }
        @objc public var planeCount: Int { value.planes.count }
        @objc(planeAt:) public func plane(at index: Int) -> TSWPlane? {
            guard index >= 0 && index < value.planes.count else { return nil }
            return TSWPlane(value: value.planes[index])
        }
        @objc(intersectsSphere:) public func intersectsSphere(_ sphere: TSWSphere) -> Bool {
            value.intersectsSphere(sphere.value)
        }
        @objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool { value.intersectsBox(box.value) }
        @objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool {
            value.containsPoint(point.value)
        }
        @objc public func clone() -> TSWFrustum {
            let f = TSWFrustum()
            f.value = value.clone()
            return f
        }
    }

    @objc(TSWLine3)
    public final class TSWLine3: NSObject {
        var value: Line3
        public override init() {
            value = Line3()
            super.init()
        }
        @objc(initWithStart:end:) public init(start: TSWVector3, end: TSWVector3) {
            value = Line3(start.value, end.value)
            super.init()
        }
        init(value: Line3) {
            self.value = value
            super.init()
        }
        @objc public var start: TSWVector3 {
            get { TSWVector3(value: value.start) }
            set { value.start = newValue.value }
        }
        @objc public var end: TSWVector3 {
            get { TSWVector3(value: value.end) }
            set { value.end = newValue.value }
        }
        @objc(centerTarget:) public func center(target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.getCenter(&out)
            target.value = out
            return target
        }
        @objc(deltaTarget:) public func delta(target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.delta(&out)
            target.value = out
            return target
        }
        @objc public func distanceSq() -> Float { value.distanceSq() }
        @objc public func distance() -> Float { value.distance() }
        @objc(at:target:) public func at(_ t: Float, target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.at(t, &out)
            target.value = out
            return target
        }
        @objc(closestPointToPointParameter:clampToLine:) public func closestPointToPointParameter(
            _ point: TSWVector3,
            clampToLine: Bool,
        ) -> Float {
            value.closestPointToPointParameter(point.value, clampToLine)
        }
        @objc(closestPointToPoint:clampToLine:target:) public func closestPointToPoint(
            _ point: TSWVector3,
            clampToLine: Bool,
            target: TSWVector3,
        ) -> TSWVector3 {
            var out = Vector3()
            value.closestPointToPoint(point.value, clampToLine, &out)
            target.value = out
            return target
        }
        @objc(distanceSqToLine3:) public func distanceSqToLine3(_ line: TSWLine3) -> Float {
            value.distanceSqToLine3(line.value)
        }
        @objc(equals:) public func equals(_ line: TSWLine3) -> Bool { value.equals(line.value) }
        @objc public func clone() -> TSWLine3 { TSWLine3(value: value.clone()) }
    }

    @objc(TSWLoadingManager)
    public final class TSWLoadingManager: NSObject {
        var value: LoadingManager
        public override init() {
            value = LoadingManager()
            super.init()
        }
        init(value: LoadingManager) {
            self.value = value
            super.init()
        }
        @objc public var onStart: ((String, Int, Int) -> Void)? {
            get { value.onStart }
            set { value.onStart = newValue }
        }
        @objc public var onLoad: (() -> Void)? {
            get { value.onLoad }
            set { value.onLoad = newValue }
        }
        @objc public var onProgress: ((String, Int, Int) -> Void)? {
            get { value.onProgress }
            set { value.onProgress = newValue }
        }
        @objc public var onError: ((String) -> Void)? {
            get { value.onError }
            set { value.onError = newValue }
        }
        @objc(itemStart:) public func itemStart(_ url: String) { value.itemStart(url) }
        @objc(itemEnd:) public func itemEnd(_ url: String) { value.itemEnd(url) }
        @objc(itemError:) public func itemError(_ url: String) { value.itemError(url) }
        @objc(resolveURL:) public func resolveURL(_ url: String) -> String { value.resolveURL(url) }
        @objc(setURLModifier:) @discardableResult public func setURLModifier(
            _ transform: @escaping (String) -> String
        ) -> TSWLoadingManager {
            value.setURLModifier(transform)
            return self
        }
        @objc(abortRequest) public func abortRequest() { value.abort() }
    }
#endif
