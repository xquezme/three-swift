#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCore
    import ThreeMath

    @objc(TSWMatrix2)
    public final class TSWMatrix2: NSObject {
        var value: Matrix2
        public override init() {
            value = Matrix2()
            super.init()
        }
        @objc(initWithElements:) public init(elements: [Float]) {
            if elements.count == 4 {
                value = Matrix2(elements[0], elements[1], elements[2], elements[3])
            } else {
                value = Matrix2()
            }
            super.init()
        }
        @objc public var elements: [NSNumber] { value.elements.map { NSNumber(value: $0) } }
    }

    @objc(TSWCylindrical)
    public final class TSWCylindrical: NSObject {
        var value: Cylindrical
        public override init() {
            value = Cylindrical()
            super.init()
        }
        @objc(initWithRadius:theta:y:) public init(radius: Float, theta: Float, y: Float) {
            value = Cylindrical(radius, theta, y)
            super.init()
        }
        init(value: Cylindrical) {
            self.value = value
            super.init()
        }
        @objc public var radius: Float {
            get { value.radius }
            set { value.radius = newValue }
        }
        @objc public var theta: Float {
            get { value.theta }
            set { value.theta = newValue }
        }
        @objc public var y: Float {
            get { value.y }
            set { value.y = newValue }
        }
        @objc public func clone() -> TSWCylindrical { TSWCylindrical(value: value.clone()) }
    }

    @objc(TSWSpherical)
    public final class TSWSpherical: NSObject {
        var value: Spherical
        public override init() {
            value = Spherical()
            super.init()
        }
        @objc(initWithRadius:phi:theta:) public init(radius: Float, phi: Float, theta: Float) {
            value = Spherical(radius, phi, theta)
            super.init()
        }
        init(value: Spherical) {
            self.value = value
            super.init()
        }
        @objc public var radius: Float {
            get { value.radius }
            set { value.radius = newValue }
        }
        @objc public var phi: Float {
            get { value.phi }
            set { value.phi = newValue }
        }
        @objc public var theta: Float {
            get { value.theta }
            set { value.theta = newValue }
        }
        @objc public func clone() -> TSWSpherical { TSWSpherical(value: value.clone()) }
    }

    @objc(TSWTriangle)
    public final class TSWTriangle: NSObject {
        var value: Triangle
        public override init() {
            value = Triangle()
            super.init()
        }
        @objc(initWithA:b:c:) public init(a: TSWVector3, b: TSWVector3, c: TSWVector3) {
            value = Triangle(a.value, b.value, c.value)
            super.init()
        }
        @objc public var a: TSWVector3 {
            get { TSWVector3(value: value.a) }
            set { value.a = newValue.value }
        }
        @objc public var b: TSWVector3 {
            get { TSWVector3(value: value.b) }
            set { value.b = newValue.value }
        }
        @objc public var c: TSWVector3 {
            get { TSWVector3(value: value.c) }
            set { value.c = newValue.value }
        }
        @objc public func clone() -> TSWTriangle {
            let t = TSWTriangle()
            t.value = value.clone()
            return t
        }
        @objc public func getArea() -> Float { value.getArea() }
        @objc(midpoint:) public func getMidpoint(_ target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.getMidpoint(&out)
            target.value = out
            return target
        }
        @objc(normal:) public func getNormal(_ target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.getNormal(&out)
            target.value = out
            return target
        }
        @objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool {
            value.containsPoint(point.value)
        }
        @objc(isFrontFacing:) public func isFrontFacing(_ direction: TSWVector3) -> Bool {
            value.isFrontFacing(direction.value)
        }
        @objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool { value.intersectsBox(box.value) }
        @objc(equals:) public func equals(_ triangle: TSWTriangle) -> Bool { value.equals(triangle.value) }
    }

    @objc(TSWCapsule)
    public final class TSWCapsule: NSObject {
        var value: Capsule
        public override init() {
            value = Capsule()
            super.init()
        }
        @objc(initWithStart:end:radius:) public init(start: TSWVector3, end: TSWVector3, radius: Float) {
            value = Capsule(start.value, end.value, radius)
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
        @objc public var radius: Float {
            get { value.radius }
            set { value.radius = newValue }
        }
        @objc public func clone() -> TSWCapsule {
            let c = TSWCapsule()
            c.value = value.clone()
            return c
        }
        @objc(center:) public func getCenter(_ target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.getCenter(&out)
            target.value = out
            return target
        }
        @objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool { value.intersectsBox(box.value) }
    }

    @objc(TSWLut)
    public final class TSWLut: NSObject {
        var value: Lut
        public override init() {
            value = Lut()
            super.init()
        }
        @objc(initWithColorMap:count:) public init(colorMap: String, count: Int) {
            value = Lut(colorMap, count)
            super.init()
        }
        @objc public var n: Int { value.n }
        @objc public var minV: Float { value.minV }
        @objc public var maxV: Float { value.maxV }
        @objc public var mapCount: Int { value.map.count }
        @objc(colorForAlpha:) public func getColor(_ alpha: Float) -> TSWColor {
            TSWColor(value: value.getColor(alpha))
        }
    }

    @objc(TSWSphericalHarmonics3)
    public final class TSWSphericalHarmonics3: NSObject {
        var value: SphericalHarmonics3
        public override init() {
            value = SphericalHarmonics3()
            super.init()
        }
        @objc public var coefficients: [TSWVector3] { value.coefficients.map { TSWVector3(value: $0) } }
        @objc(setCoefficients:) public func setCoefficients(_ coefficients: [TSWVector3]) {
            value.coefficients = coefficients.map(\.value)
        }
        @objc(getAt:target:) public func getAt(_ normal: TSWVector3, target: TSWVector3) -> TSWVector3 {
            var out = Vector3()
            value.getAt(normal.value, &out)
            target.value = out
            return target
        }
        @objc(getIrradianceAt:target:) public func getIrradianceAt(
            _ normal: TSWVector3,
            target: TSWVector3,
        ) -> TSWVector3 {
            var out = Vector3()
            value.getIrradianceAt(normal.value, &out)
            target.value = out
            return target
        }
        @objc(equals:) public func equals(_ sh: TSWSphericalHarmonics3) -> Bool { value.equals(sh.value) }
        @objc public func clone() -> TSWSphericalHarmonics3 {
            let s = TSWSphericalHarmonics3()
            s.value = value.clone()
            return s
        }
        @objc public func toArray() -> [NSNumber] { value.toArray().map { NSNumber(value: $0) } }
    }

    @objc(TSWImprovedNoise)
    public final class TSWImprovedNoise: NSObject {
        var value = ImprovedNoise()
        public override init() { super.init() }
        @objc(noiseX:y:z:) public func noise(_ x: Float, _ y: Float, _ z: Float) -> Float {
            value.noise(x, y, z)
        }
    }
#endif
