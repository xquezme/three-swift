#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeMath

    @objc(TSWVector2)
    public final class TSWVector2: NSObject {
        var value: Vector2
        public override init() {
            value = Vector2()
            super.init()
        }
        init(value: Vector2) {
            self.value = value
            super.init()
        }
        @objc public init(x: Float, y: Float) {
            value = Vector2(x, y)
            super.init()
        }
        @objc public var x: Float {
            get { value.x }
            set { value.x = newValue }
        }
        @objc public var y: Float {
            get { value.y }
            set { value.y = newValue }
        }
        @objc(setX:y:) public func set(_ x: Float, _ y: Float) { value.set(x, y) }
        @objc public func clone() -> TSWVector2 { TSWVector2(value: value.clone()) }
        @objc public func add(_ other: TSWVector2) -> TSWVector2 {
            value.add(other.value)
            return self
        }
        @objc public func sub(_ other: TSWVector2) -> TSWVector2 {
            value.sub(other.value)
            return self
        }
        @objc public func multiplyScalar(_ scalar: Float) -> TSWVector2 {
            value.multiplyScalar(scalar)
            return self
        }
        @objc public func length() -> Float { value.length() }
        @objc public func dot(_ other: TSWVector2) -> Float { value.dot(other.value) }
        @objc public func distanceTo(_ other: TSWVector2) -> Float { value.distanceTo(other.value) }
    }

    @objc(TSWVector3)
    public final class TSWVector3: NSObject {
        var value: Vector3
        public override init() {
            value = Vector3()
            super.init()
        }
        init(value: Vector3) {
            self.value = value
            super.init()
        }
        @objc public init(x: Float, y: Float, z: Float) {
            value = Vector3(x, y, z)
            super.init()
        }
        @objc public var x: Float {
            get { value.x }
            set { value.x = newValue }
        }
        @objc public var y: Float {
            get { value.y }
            set { value.y = newValue }
        }
        @objc public var z: Float {
            get { value.z }
            set { value.z = newValue }
        }
        @objc(setX:y:z:) public func set(_ x: Float, _ y: Float, _ z: Float) { value.set(x, y, z) }
        @objc public func clone() -> TSWVector3 { TSWVector3(value: value.clone()) }
        @objc public func copy(_ other: TSWVector3) -> TSWVector3 {
            value.copy(other.value)
            return self
        }
        @objc public func add(_ other: TSWVector3) -> TSWVector3 {
            value.add(other.value)
            return self
        }
        @objc public func sub(_ other: TSWVector3) -> TSWVector3 {
            value.sub(other.value)
            return self
        }
        @objc public func addScalar(_ scalar: Float) -> TSWVector3 {
            value.addScalar(scalar)
            return self
        }
        @objc public func subScalar(_ scalar: Float) -> TSWVector3 {
            value.subScalar(scalar)
            return self
        }
        @objc public func multiplyScalar(_ scalar: Float) -> TSWVector3 {
            value.multiplyScalar(scalar)
            return self
        }
        @objc public func divideScalar(_ scalar: Float) -> TSWVector3 {
            value.divideScalar(scalar)
            return self
        }
        @objc public func normalize() -> TSWVector3 {
            value.normalize()
            return self
        }
        @objc public func negate() -> TSWVector3 {
            value.negate()
            return self
        }
        @objc public func length() -> Float { value.length() }
        @objc public func lengthSq() -> Float { value.lengthSq() }
        @objc public func dot(_ other: TSWVector3) -> Float { value.dot(other.value) }
        @objc public func distanceTo(_ other: TSWVector3) -> Float { value.distanceTo(other.value) }
        @objc public func cross(_ other: TSWVector3) -> TSWVector3 {
            value.cross(other.value)
            return self
        }
        @objc(lerpVectors:v:t:) public func lerpVectors(_ a: TSWVector3, _ b: TSWVector3, _ t: Float) {
            value.lerpVectors(a.value, b.value, t)
        }
        @objc public func applyQuaternion(_ quaternion: TSWQuaternion) -> TSWVector3 {
            value.applyQuaternion(quaternion.value)
            return self
        }
        @objc public func applyMatrix4(_ matrix: TSWMatrix4) -> TSWVector3 {
            value.applyMatrix4(matrix.value)
            return self
        }
    }

    @objc(TSWVector4)
    public final class TSWVector4: NSObject {
        var value: Vector4
        public override init() {
            value = Vector4()
            super.init()
        }
        init(value: Vector4) {
            self.value = value
            super.init()
        }
        @objc public init(x: Float, y: Float, z: Float, w: Float) {
            value = Vector4(x, y, z, w)
            super.init()
        }
        @objc public var x: Float {
            get { value.x }
            set { value.x = newValue }
        }
        @objc public var y: Float {
            get { value.y }
            set { value.y = newValue }
        }
        @objc public var z: Float {
            get { value.z }
            set { value.z = newValue }
        }
        @objc public var w: Float {
            get { value.w }
            set { value.w = newValue }
        }
        @objc(setX:y:z:w:) public func set(_ x: Float, _ y: Float, _ z: Float, _ w: Float) {
            value.set(x, y, z, w)
        }
        @objc public func clone() -> TSWVector4 { TSWVector4(value: value.clone()) }
    }

    @objc(TSWColor)
    public final class TSWColor: NSObject {
        var value: Color
        public override init() {
            value = Color()
            super.init()
        }
        init(value: Color) {
            self.value = value
            super.init()
        }
        @objc public init(hex: Int) {
            value = Color(hex)
            super.init()
        }
        @objc public init(red: Float, green: Float, blue: Float) {
            value = Color(red, green, blue)
            super.init()
        }
        @objc public var r: Float {
            get { value.r }
            set { value.r = newValue }
        }
        @objc public var g: Float {
            get { value.g }
            set { value.g = newValue }
        }
        @objc public var b: Float {
            get { value.b }
            set { value.b = newValue }
        }
        @objc(setHex:) public func setHex(_ hex: Int) { value.setHex(hex) }
        @objc public func getHex() -> Int { value.getHex() }
        @objc public func getHexString() -> String { value.getHexString() }
        @objc public func clone() -> TSWColor { TSWColor(value: value.clone()) }
        @objc public func copy(_ other: TSWColor) -> TSWColor {
            value.copy(other.value)
            return self
        }
        @objc(setRGBRed:green:blue:) public func setRGB(_ r: Float, _ g: Float, _ b: Float) { value.setRGB(r, g, b) }
        @objc public func multiplyScalar(_ scalar: Float) -> TSWColor {
            value.multiplyScalar(scalar)
            return self
        }
        @objc(lerpColors:toColor:alpha:) public func lerpColors(_ a: TSWColor, _ b: TSWColor, _ alpha: Float) {
            value.lerpColors(a.value, b.value, alpha)
        }
    }

    @objc(TSWQuaternion)
    public final class TSWQuaternion: NSObject {
        var value: Quaternion
        public override init() {
            value = Quaternion()
            super.init()
        }
        init(value: Quaternion) {
            self.value = value
            super.init()
        }
        @objc public init(x: Float, y: Float, z: Float, w: Float) {
            value = Quaternion(x, y, z, w)
            super.init()
        }
        @objc public var x: Float {
            get { value.x }
            set { value.x = newValue }
        }
        @objc public var y: Float {
            get { value.y }
            set { value.y = newValue }
        }
        @objc public var z: Float {
            get { value.z }
            set { value.z = newValue }
        }
        @objc public var w: Float {
            get { value.w }
            set { value.w = newValue }
        }
        @objc(setX:y:z:w:) public func set(_ x: Float, _ y: Float, _ z: Float, _ w: Float) {
            value.set(x, y, z, w)
        }
        @objc public func clone() -> TSWQuaternion { TSWQuaternion(value: value.clone()) }
        @objc public func copy(_ other: TSWQuaternion) -> TSWQuaternion {
            value.copy(other.value)
            return self
        }
        @objc public func multiply(_ other: TSWQuaternion) -> TSWQuaternion {
            value.multiply(other.value)
            return self
        }
        @objc public func normalize() -> TSWQuaternion {
            value.normalize()
            return self
        }
        @objc(setFromAxisAngle:angle:) public func setFromAxisAngle(_ axis: TSWVector3, _ angle: Float) {
            value.setFromAxisAngle(axis.value, angle)
        }
        @objc(setFromEuler:) public func setFromEuler(_ euler: TSWEuler) { value.setFromEuler(euler.value) }
    }

    @objc(TSWEuler)
    public final class TSWEuler: NSObject {
        var value: Euler
        public override init() {
            value = Euler()
            super.init()
        }
        init(value: Euler) {
            self.value = value
            super.init()
        }
        @objc public init(x: Float, y: Float, z: Float) {
            value = Euler(x, y, z)
            super.init()
        }
        @objc public var x: Float {
            get { value.x }
            set { value.x = newValue }
        }
        @objc public var y: Float {
            get { value.y }
            set { value.y = newValue }
        }
        @objc public var z: Float {
            get { value.z }
            set { value.z = newValue }
        }
        @objc(setX:y:z:) public func set(_ x: Float, _ y: Float, _ z: Float) { value.set(x, y, z) }
        @objc public func clone() -> TSWEuler { TSWEuler(value: value.clone()) }
    }

    @objc(TSWMatrix4)
    public final class TSWMatrix4: NSObject {
        var value: Matrix4
        public override init() {
            value = Matrix4()
            super.init()
        }
        init(value: Matrix4) {
            self.value = value
            super.init()
        }
        @objc public var elements: [Float] { value.elements }
        @objc public func identity() -> TSWMatrix4 {
            value.identity()
            return self
        }
        @objc public func clone() -> TSWMatrix4 { TSWMatrix4(value: value.clone()) }
        @objc public func copy(_ other: TSWMatrix4) -> TSWMatrix4 {
            value.copy(other.value)
            return self
        }
        @objc public func multiply(_ other: TSWMatrix4) -> TSWMatrix4 {
            value.multiply(other.value)
            return self
        }
        @objc public func invert() -> TSWMatrix4 {
            value.invert()
            return self
        }
        @objc public func transpose() -> TSWMatrix4 {
            value.transpose()
            return self
        }
        @objc(makeTranslationX:y:z:) public func makeTranslation(_ x: Float, _ y: Float, _ z: Float) {
            value.makeTranslation(x, y, z)
        }
        @objc(makeScaleX:y:z:) public func makeScale(_ x: Float, _ y: Float, _ z: Float) { value.makeScale(x, y, z) }
        @objc(makeRotationX:) public func makeRotationX(_ theta: Float) { value.makeRotationX(theta) }
        @objc(makeRotationY:) public func makeRotationY(_ theta: Float) { value.makeRotationY(theta) }
        @objc(makeRotationZ:) public func makeRotationZ(_ theta: Float) { value.makeRotationZ(theta) }
        @objc public func determinant() -> Float { value.determinant() }
    }

    @objc(TSWPlane)
    public final class TSWPlane: NSObject {
        var value: Plane
        public override init() {
            value = Plane()
            super.init()
        }
        init(value: Plane) {
            self.value = value
            super.init()
        }
        @objc public init(normal: TSWVector3, constant: Float) {
            value = Plane(normal.value, constant)
            super.init()
        }
        @objc public var normal: TSWVector3 { TSWVector3(value: value.normal) }
        @objc public var constant: Float {
            get { value.constant }
            set { value.constant = newValue }
        }
        @objc public func distanceToPoint(_ point: TSWVector3) -> Float { value.distanceToPoint(point.value) }
    }

    @objc(TSWRay)
    public final class TSWRay: NSObject {
        var value: Ray
        public override init() {
            value = Ray()
            super.init()
        }
        init(value: Ray) {
            self.value = value
            super.init()
        }
        @objc public init(origin: TSWVector3, direction: TSWVector3) {
            value = Ray(origin.value, direction.value)
            super.init()
        }
        @objc public var origin: TSWVector3 {
            get { TSWVector3(value: value.origin) }
            set { value.origin.copy(newValue.value) }
        }
        @objc public var direction: TSWVector3 {
            get { TSWVector3(value: value.direction) }
            set { value.direction.copy(newValue.value) }
        }
        @objc(intersectSphere:) public func intersectSphere(_ sphere: TSWSphere) -> TSWVector3? {
            var target = Vector3()
            guard let result = value.intersectSphere(sphere.value, &target) else { return nil }
            return TSWVector3(value: result)
        }
        @objc(distanceToPoint:) public func distanceToPoint(_ point: TSWVector3) -> Float {
            value.distanceToPoint(point.value)
        }
    }

    @objc(TSWSphere)
    public final class TSWSphere: NSObject {
        var value: Sphere
        public override init() {
            value = Sphere()
            super.init()
        }
        init(value: Sphere) {
            self.value = value
            super.init()
        }
        @objc public init(center: TSWVector3, radius: Float) {
            value = Sphere(center.value, radius)
            super.init()
        }
        @objc public var center: TSWVector3 {
            get { TSWVector3(value: value.center) }
            set { value.center.copy(newValue.value) }
        }
        @objc public var radius: Float {
            get { value.radius }
            set { value.radius = newValue }
        }
        @objc public func containsPoint(_ point: TSWVector3) -> Bool { value.containsPoint(point.value) }
        @objc public func distanceToPoint(_ point: TSWVector3) -> Float { value.distanceToPoint(point.value) }
    }

    @objc(TSWBox3)
    public final class TSWBox3: NSObject {
        var value: Box3
        public override init() {
            value = Box3()
            super.init()
        }
        init(value: Box3) {
            self.value = value
            super.init()
        }
        @objc public init(min: TSWVector3, max: TSWVector3) {
            value = Box3(min.value, max.value)
            super.init()
        }
        @objc public var min: TSWVector3 {
            get { TSWVector3(value: value.min) }
            set { value.min.copy(newValue.value) }
        }
        @objc public var max: TSWVector3 {
            get { TSWVector3(value: value.max) }
            set { value.max.copy(newValue.value) }
        }
        @objc public func containsPoint(_ point: TSWVector3) -> Bool { value.containsPoint(point.value) }
        @objc public func getSize() -> TSWVector3 {
            var size = Vector3()
            value.getSize(&size)
            return TSWVector3(value: size)
        }
        @objc public func intersect(_ other: TSWBox3) -> TSWBox3 {
            var copy = value
            copy.intersect(other.value)
            return TSWBox3(value: copy)
        }
    }

    @objc(TSWSimplexNoise)
    public final class TSWSimplexNoise: NSObject {
        private let noiseValue: SimplexNoise

        public override init() {
            noiseValue = SimplexNoise()
            super.init()
        }

        @objc(noiseX:y:) public func noise(_ x: Float, _ y: Float) -> Float {
            noiseValue.noise(x, y)
        }

        @objc(noise3dX:y:z:) public func noise3d(_ x: Float, _ y: Float, _ z: Float) -> Float {
            noiseValue.noise3d(x, y, z)
        }

        @objc(noise4dX:y:z:w:) public func noise4d(_ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Float {
            noiseValue.noise4d(x, y, z, w)
        }
    }

    @objc(TSWRect2)
    public final class TSWRect2: NSObject {
        var value: Rect2

        public override init() {
            value = Rect2()
            super.init()
        }

        @objc(initWithX:y:width:height:)
        public init(x: Float, y: Float, width: Float, height: Float) {
            value = Rect2(x: x, y: y, width: width, height: height)
            super.init()
        }

        init(value: Rect2) {
            self.value = value
            super.init()
        }

        @objc public var x: Float {
            get { value.x }
            set { value.x = newValue }
        }
        @objc public var y: Float {
            get { value.y }
            set { value.y = newValue }
        }
        @objc public var width: Float {
            get { value.width }
            set { value.width = newValue }
        }
        @objc public var height: Float {
            get { value.height }
            set { value.height = newValue }
        }
        @objc public var left: Float {
            get { value.left }
            set { value.left = newValue }
        }
        @objc public var top: Float {
            get { value.top }
            set { value.top = newValue }
        }
        @objc public var right: Float {
            get { value.right }
            set { value.right = newValue }
        }
        @objc public var bottom: Float {
            get { value.bottom }
            set { value.bottom = newValue }
        }
        @objc public var minX: Float { value.minX }
        @objc public var minY: Float { value.minY }
        @objc public var maxX: Float { value.maxX }
        @objc public var maxY: Float { value.maxY }

        @objc(equals:)
        public func equals(_ other: TSWRect2) -> Bool {
            value == other.value
        }
    }
#endif
