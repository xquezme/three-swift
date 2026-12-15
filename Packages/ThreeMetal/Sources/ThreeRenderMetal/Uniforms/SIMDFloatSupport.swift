import simd

extension SIMD2 where Scalar == Float {
    @inline(__always)
    init<T: BinaryFloatingPoint>(_ x: T, _ y: T) {
        self.init(Float(x), Float(y))
    }
}

extension SIMD3 where Scalar == Float {
    @inline(__always)
    init<T: BinaryFloatingPoint>(_ x: T, _ y: T, _ z: T) {
        self.init(Float(x), Float(y), Float(z))
    }

    @inline(__always)
    init(_ value: SIMD3<Double>) {
        self.init(Float(value.x), Float(value.y), Float(value.z))
    }
}

extension SIMD4 where Scalar == Float {
    @inline(__always)
    init<T: BinaryFloatingPoint>(_ x: T, _ y: T, _ z: T, _ w: T) {
        self.init(Float(x), Float(y), Float(z), Float(w))
    }

    @inline(__always)
    init<T: BinaryFloatingPoint>(_ xyz: SIMD3<Float>, _ w: T) {
        self.init(xyz, Float(w))
    }

    @inline(__always)
    init<T: BinaryFloatingPoint>(_ xyz: SIMD3<Double>, _ w: T) {
        self.init(SIMD3<Float>(xyz), Float(w))
    }
}
