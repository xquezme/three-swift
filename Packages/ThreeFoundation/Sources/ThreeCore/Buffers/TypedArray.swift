import CoreGraphics
import Foundation
import Synchronization
@_spi(ThreeSwiftInternal) import ThreeMath

extension MathUtils.TypedArrayKind {
    var elementSize: Int {
        switch self {
        case .float64: 8
        case .float32, .uint32, .int32: 4
        case .uint16, .int16: 2
        case .uint8, .uint8Clamped, .int8: 1
        }
    }

    var constructorName: String {
        switch self {
        case .float32: "Float32Array"
        case .float64: "Float64Array"
        case .uint32: "Uint32Array"
        case .uint16: "Uint16Array"
        case .uint8: "Uint8Array"
        case .uint8Clamped: "Uint8ClampedArray"
        case .int32: "Int32Array"
        case .int16: "Int16Array"
        case .int8: "Int8Array"
        }
    }
}

extension Float {
    fileprivate func integerValue() -> Double {
        guard self.isFinite else { return 0 }
        return Double(self).rounded(.towardZero)
    }
}

extension Double {
    fileprivate func unsignedWrapped(bits: Int) -> UInt64 {
        let modulus = Double(UInt64(1) << UInt64(bits))
        var remainder = self.truncatingRemainder(dividingBy: modulus)
        if remainder < 0 { remainder += modulus }
        return UInt64(remainder)
    }
}

extension Float {
    fileprivate func clampedByte() -> UInt8 {
        let double = Double(self)
        if double.isNaN || double <= 0 { return 0 }
        if double >= 255 { return 255 }
        return UInt8(double.rounded(.toNearestOrEven))
    }
}

extension UInt64 {
    fileprivate func storeUnsigned(bits: Int, into bytes: inout [UInt8], at offset: Int) {
        for index in 0..<bits {
            bytes[offset + index] = UInt8(truncatingIfNeeded: self >> UInt64(index * 8))
        }
    }
}

extension Int {
    fileprivate func loadUnsigned(from bytes: [UInt8], at offset: Int) -> UInt64 {
        var value: UInt64 = 0
        for index in 0..<self {
            value |= UInt64(bytes[offset + index]) << UInt64(index * 8)
        }
        return value
    }
}

extension Float {
    fileprivate func writeElementBytes(kind: MathUtils.TypedArrayKind, into bytes: inout [UInt8], at offset: Int) {
        switch kind {
        case .float32:
            (UInt64(Float(self).bitPattern)).storeUnsigned(bits: 4, into: &bytes, at: offset)
        case .float64:
            (Double(self).bitPattern).storeUnsigned(bits: 8, into: &bytes, at: offset)
        case .uint8:
            bytes[offset] = UInt8(truncatingIfNeeded: ((self).integerValue()).unsignedWrapped(bits: 8))
        case .uint8Clamped:
            bytes[offset] = (self).clampedByte()
        case .int8:
            bytes[offset] = UInt8(truncatingIfNeeded: ((self).integerValue()).unsignedWrapped(bits: 8))
        case .uint16:
            (((self).integerValue()).unsignedWrapped(bits: 16)).storeUnsigned(bits: 2, into: &bytes, at: offset)
        case .int16:
            (((self).integerValue()).unsignedWrapped(bits: 16)).storeUnsigned(bits: 2, into: &bytes, at: offset)
        case .uint32:
            (((self).integerValue()).unsignedWrapped(bits: 32)).storeUnsigned(bits: 4, into: &bytes, at: offset)
        case .int32:
            (((self).integerValue()).unsignedWrapped(bits: 32)).storeUnsigned(bits: 4, into: &bytes, at: offset)
        }
    }
}

extension MathUtils.TypedArrayKind {
    fileprivate func readElementBytes(from bytes: [UInt8], at offset: Int) -> Float {
        switch self {
        case .float32:
            let raw = UInt32(truncatingIfNeeded: (4).loadUnsigned(from: bytes, at: offset))
            return Float(Float(bitPattern: UInt32(raw)))
        case .float64:
            let raw = (8).loadUnsigned(from: bytes, at: offset)
            return Float(Double(bitPattern: raw))
        case .uint8, .uint8Clamped:
            return Float(bytes[offset])
        case .int8:
            return Float(Int8(bitPattern: bytes[offset]))
        case .uint16:
            return Float(UInt16(truncatingIfNeeded: (2).loadUnsigned(from: bytes, at: offset)))
        case .int16:
            return Float(Int16(bitPattern: UInt16(truncatingIfNeeded: (2).loadUnsigned(from: bytes, at: offset))))
        case .uint32:
            return Float(UInt32(truncatingIfNeeded: (4).loadUnsigned(from: bytes, at: offset)))
        case .int32:
            return Float(Int32(bitPattern: UInt32(truncatingIfNeeded: (4).loadUnsigned(from: bytes, at: offset))))
        }
    }
}

extension Int {
    fileprivate func loadUnsigned(from bytes: UnsafeRawBufferPointer, at offset: Int) -> UInt64 {
        var value: UInt64 = 0
        guard let base = bytes.baseAddress else { return 0 }
        withUnsafeMutableBytes(of: &value) { destination in
            destination.copyBytes(from: UnsafeRawBufferPointer(start: base.advanced(by: offset), count: self))
        }
        return value
    }
}

extension MathUtils.TypedArrayKind {
    fileprivate func decodeElement(from bytes: UnsafeRawBufferPointer, at offset: Int) -> Float {
        switch self {
        case .float32:
            return Float(Float(bitPattern: UInt32((4).loadUnsigned(from: bytes, at: offset))))
        case .float64:
            return Float(Double(bitPattern: (8).loadUnsigned(from: bytes, at: offset)))
        case .uint8, .uint8Clamped:
            return Float(bytes[offset])
        case .int8:
            return Float(Int8(bitPattern: bytes[offset]))
        case .uint16:
            return Float(UInt16(truncatingIfNeeded: (2).loadUnsigned(from: bytes, at: offset)))
        case .int16:
            return Float(Int16(bitPattern: UInt16(truncatingIfNeeded: (2).loadUnsigned(from: bytes, at: offset))))
        case .uint32:
            return Float(UInt32(truncatingIfNeeded: (4).loadUnsigned(from: bytes, at: offset)))
        case .int32:
            return Float(Int32(bitPattern: UInt32(truncatingIfNeeded: (4).loadUnsigned(from: bytes, at: offset))))
        }
    }
}

extension MathUtils.TypedArrayKind {
    fileprivate func decodeFloat32(from bytes: UnsafeRawBufferPointer, at offset: Int) -> Float {
        switch self {
        case .float32:
            return Float(bitPattern: UInt32((4).loadUnsigned(from: bytes, at: offset)))
        case .float64:
            return Float(Double(bitPattern: (8).loadUnsigned(from: bytes, at: offset)))
        case .uint8, .uint8Clamped:
            return Float(bytes[offset])
        case .int8:
            return Float(Int8(bitPattern: bytes[offset]))
        case .uint16:
            return Float(UInt16(truncatingIfNeeded: (2).loadUnsigned(from: bytes, at: offset)))
        case .int16:
            return Float(Int16(bitPattern: UInt16(truncatingIfNeeded: (2).loadUnsigned(from: bytes, at: offset))))
        case .uint32:
            return Float(UInt32(truncatingIfNeeded: (4).loadUnsigned(from: bytes, at: offset)))
        case .int32:
            return Float(Int32(bitPattern: UInt32(truncatingIfNeeded: (4).loadUnsigned(from: bytes, at: offset))))
        }
    }
}

private final class TypedArrayStorage: Sendable {
    private let storage: Mutex<[UInt8]>

    init(bytes: [UInt8]) {
        storage = Mutex(bytes)
    }

    func readElement(kind: MathUtils.TypedArrayKind, at offset: Int) -> Float {
        storage.withLock { bytes in
            (kind).readElementBytes(from: bytes, at: offset)
        }
    }

    func writeElement(_ value: Float, kind: MathUtils.TypedArrayKind, at offset: Int) {
        storage.withLock { bytes in
            (value).writeElementBytes(kind: kind, into: &bytes, at: offset)
        }
    }

    func bytes(offset: Int, length: Int) -> [UInt8] {
        storage.withLock { bytes in
            Array(bytes[offset..<(offset + length)])
        }
    }

    func copyBytes(to destination: UnsafeMutableRawPointer, offset: Int, length: Int) {
        storage.withLock { bytes in
            guard offset >= 0, length > 0, offset + length <= bytes.count else { return }
            bytes.withUnsafeBytes { raw in
                guard let base = raw.baseAddress else { return }
                destination.copyMemory(from: base.advanced(by: offset), byteCount: length)
            }
        }
    }

    func withBytes(offset: Int, length: Int, _ body: (UnsafeRawBufferPointer) -> Void) {
        storage.withLock { bytes in
            guard offset >= 0, length >= 0, offset + length <= bytes.count else {
                body(UnsafeRawBufferPointer(start: nil, count: 0))
                return
            }
            bytes.withUnsafeBytes { raw in
                body(UnsafeRawBufferPointer(start: raw.baseAddress?.advanced(by: offset), count: length))
            }
        }
    }

    func readCGFloat(offset: Int, length: Int, kind: MathUtils.TypedArrayKind) -> [Float] {
        storage.withLock { bytes in
            bytes.withUnsafeBytes { raw in
                let source = UnsafeRawBufferPointer(
                    start: raw.baseAddress?.advanced(by: offset),
                    count: length * kind.elementSize,
                )
                var values = [Float](repeating: 0, count: length)
                for index in 0..<length {
                    values[index] = (kind).decodeElement(from: source, at: index * kind.elementSize)
                }
                return values
            }
        }
    }

    func copyFloat32(
        to destination: UnsafeMutablePointer<Float>,
        offset: Int,
        stride: Int,
        itemSize: Int,
        count: Int,
        destinationStride: Int? = nil,
        kind: MathUtils.TypedArrayKind,
    ) {
        let destStride = destinationStride ?? itemSize
        storage.withLock { bytes in
            bytes.withUnsafeBytes { raw in
                guard let base = raw.baseAddress, count > 0, itemSize > 0 else { return }
                let total = count * itemSize
                let byteCount = ((count - 1) * stride + itemSize) * kind.elementSize
                let source = UnsafeRawBufferPointer(start: base.advanced(by: offset), count: byteCount)
                if kind == .float32, stride == itemSize, destStride == itemSize, total > 0 {
                    guard let sourceBase = source.baseAddress else { return }
                    UnsafeMutableRawPointer(destination).copyMemory(
                        from: sourceBase,
                        byteCount: total * kind.elementSize,
                    )
                    return
                }
                for item in 0..<count {
                    let sourceBase = item * stride
                    let destinationBase = item * destStride
                    for component in 0..<itemSize {
                        destination[destinationBase + component] = (kind).decodeFloat32(
                            from: source,
                            at: (sourceBase + component) * kind.elementSize,
                        )
                    }
                }
            }
        }
    }
}

/// Shared byte storage backing one or more `TypedArray` views.
///
/// ```js
/// const buffer = new ArrayBuffer( 16 );
/// const view = new Float32Array( buffer, 0, 4 );
/// ```
///
/// ```swift
/// let buffer = TypedArrayBuffer([1, 2, 3, 4], kind: .float32)
/// let view = TypedArray(buffer: buffer, kind: .float32)
/// ```
public struct TypedArrayBuffer: Sendable, Equatable {
    private let storage: TypedArrayStorage

    /// The total length of the buffer in bytes.
    public let byteLength: Int

    /// An identity token shared by views of the same buffer.
    public var identifier: ObjectIdentifier {
        ObjectIdentifier(storage)
    }

    public init(_ values: [Float], kind: MathUtils.TypedArrayKind = .float32) {
        var bytes = [UInt8](repeating: 0, count: values.count * kind.elementSize)
        for (index, value) in values.enumerated() {
            (value).writeElementBytes(kind: kind, into: &bytes, at: index * kind.elementSize)
        }
        byteLength = bytes.count
        storage = TypedArrayStorage(bytes: bytes)
    }

    public init<S: Sequence>(integerValues: S, kind: MathUtils.TypedArrayKind) where S.Element: BinaryInteger {
        let elementSize = kind.elementSize
        var bytes: [UInt8] = []
        bytes.reserveCapacity(integerValues.underestimatedCount * elementSize)
        for value in integerValues {
            let raw = UInt64(truncatingIfNeeded: value)
            for index in 0..<elementSize {
                bytes.append(UInt8(truncatingIfNeeded: raw >> UInt64(index * 8)))
            }
        }
        byteLength = bytes.count
        storage = TypedArrayStorage(bytes: bytes)
    }

    public init(kind: MathUtils.TypedArrayKind, count: Int) {
        byteLength = count * kind.elementSize
        storage = TypedArrayStorage(bytes: [UInt8](repeating: 0, count: byteLength))
    }

    init(bytes: [UInt8]) {
        byteLength = bytes.count
        storage = TypedArrayStorage(bytes: bytes)
    }

    func readElement(kind: MathUtils.TypedArrayKind, at offset: Int) -> Float {
        storage.readElement(kind: kind, at: offset)
    }

    func writeElement(_ value: Float, kind: MathUtils.TypedArrayKind, at offset: Int) {
        storage.writeElement(value, kind: kind, at: offset)
    }

    func bytes(offset: Int = 0, length: Int? = nil) -> [UInt8] {
        let count = length ?? (byteLength - offset)
        return storage.bytes(offset: offset, length: count)
    }

    func copyBytes(to destination: UnsafeMutableRawPointer, offset: Int, length: Int) {
        storage.copyBytes(to: destination, offset: offset, length: length)
    }

    func withBytes(offset: Int, length: Int, _ body: (UnsafeRawBufferPointer) -> Void) {
        storage.withBytes(offset: offset, length: length, body)
    }

    func readCGFloat(offset: Int, length: Int, kind: MathUtils.TypedArrayKind) -> [Float] {
        storage.readCGFloat(offset: offset, length: length, kind: kind)
    }

    func copyFloat32(
        to destination: UnsafeMutablePointer<Float>,
        offset: Int,
        stride: Int,
        itemSize: Int,
        count: Int,
        destinationStride: Int? = nil,
        kind: MathUtils.TypedArrayKind,
    ) {
        storage.copyFloat32(
            to: destination,
            offset: offset,
            stride: stride,
            itemSize: itemSize,
            count: count,
            destinationStride: destinationStride,
            kind: kind,
        )
    }

    func copyRange(offset: Int, length: Int) -> TypedArrayBuffer {
        TypedArrayBuffer(bytes: bytes(offset: offset, length: length))
    }

    public static func == (lhs: TypedArrayBuffer, rhs: TypedArrayBuffer) -> Bool {
        lhs.storage === rhs.storage && lhs.byteLength == rhs.byteLength
    }
}

/// A typed numeric array used by buffer attributes and interleaved buffers.
///
/// ```js
/// const array = new Float32Array( [ 1, 2, 3, 4 ] );
/// ```
///
/// ```swift
/// let array = TypedArray([1, 2, 3, 4], kind: .float32)
/// ```
/// A JavaScript typed-array constructor name.
public enum TypedArrayName: String, Sendable, CaseIterable {
    case int8 = "Int8Array"
    case uint8 = "Uint8Array"
    case uint8Clamped = "Uint8ClampedArray"
    case int16 = "Int16Array"
    case uint16 = "Uint16Array"
    case int32 = "Int32Array"
    case uint32 = "Uint32Array"
    case float32 = "Float32Array"
    case float64 = "Float64Array"

    /// The matching typed-array component kind.
    public var kind: MathUtils.TypedArrayKind {
        switch self {
        case .int8: .int8
        case .uint8: .uint8
        case .uint8Clamped: .uint8Clamped
        case .int16: .int16
        case .uint16: .uint16
        case .int32: .int32
        case .uint32: .uint32
        case .float32: .float32
        case .float64: .float64
        }
    }

    /// Creates a typed-array name from a component kind.
    public init(kind: MathUtils.TypedArrayKind) {
        switch kind {
        case .int8: self = .int8
        case .uint8: self = .uint8
        case .uint8Clamped: self = .uint8Clamped
        case .int16: self = .int16
        case .uint16: self = .uint16
        case .int32: self = .int32
        case .uint32: self = .uint32
        case .float32: self = .float32
        case .float64: self = .float64
        }
    }
}

public struct TypedArray: Sendable, Equatable {
    /// The component kind of this typed array.
    public let kind: MathUtils.TypedArrayKind

    /// The shared byte buffer backing this view.
    public let buffer: TypedArrayBuffer

    /// The byte offset of this view into its buffer.
    public let byteOffset: Int

    /// The number of elements in this view.
    public let length: Int

    /// The number of bytes in this view.
    public var byteLength: Int {
        length * kind.elementSize
    }

    public init() {
        self.init([Float](), kind: .float32)
    }

    public init(_ values: [Float], kind: MathUtils.TypedArrayKind = .float32) {
        buffer = TypedArrayBuffer(values, kind: kind)
        self.kind = kind
        byteOffset = 0
        length = values.count
    }

    /// Creates a typed-array view sized from a byte buffer.
    public init?(name: TypedArrayName, buffer: Data = Data()) {
        let kind = name.kind
        self.init(kind: kind, length: buffer.count / kind.elementSize)
    }

    public init(kind: MathUtils.TypedArrayKind, length: Int) {
        buffer = TypedArrayBuffer(kind: kind, count: length)
        self.kind = kind
        byteOffset = 0
        self.length = length
    }

    public init(
        buffer: TypedArrayBuffer,
        kind: MathUtils.TypedArrayKind,
        byteOffset: Int = 0,
        length: Int? = nil,
    ) {
        let elementSize = kind.elementSize
        let resolvedLength = length ?? (buffer.byteLength - byteOffset) / elementSize
        self.kind = kind
        self.buffer = buffer
        self.byteOffset = byteOffset
        self.length = resolvedLength
    }

    public static func float32(_ values: [Float]) -> TypedArray {
        TypedArray(values, kind: .float32)
    }

    public static func uint8(_ values: [UInt8]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint8)
        return TypedArray(buffer: buffer, kind: .uint8, byteOffset: 0, length: values.count)
    }

    public static func uint8Clamped(_ values: [UInt8]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint8Clamped)
        return TypedArray(buffer: buffer, kind: .uint8Clamped, byteOffset: 0, length: values.count)
    }

    public static func int8(_ values: [Int8]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .int8)
        return TypedArray(buffer: buffer, kind: .int8, byteOffset: 0, length: values.count)
    }

    public static func uint16(_ values: [UInt16]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint16)
        return TypedArray(buffer: buffer, kind: .uint16, byteOffset: 0, length: values.count)
    }

    public static func int16(_ values: [Int16]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .int16)
        return TypedArray(buffer: buffer, kind: .int16, byteOffset: 0, length: values.count)
    }

    public static func uint32(_ values: [UInt32]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint32)
        return TypedArray(buffer: buffer, kind: .uint32, byteOffset: 0, length: values.count)
    }

    public static func int32(_ values: [Int32]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .int32)
        return TypedArray(buffer: buffer, kind: .int32, byteOffset: 0, length: values.count)
    }

    public subscript(index: Int) -> Float {
        get {
            precondition(index >= 0 && index < length, "TypedArray index out of range")
            return buffer.readElement(kind: kind, at: byteOffset + index * kind.elementSize)
        }
        nonmutating set {
            precondition(index >= 0 && index < length, "TypedArray index out of range")
            buffer.writeElement(newValue, kind: kind, at: byteOffset + index * kind.elementSize)
        }
    }

    /// Sets one element without going through subscript writeback.
    public func setElement(at index: Int, _ value: Float) {
        self[index] = value
    }

    /// Places the given values at the given offset.
    public func set(_ values: [Float], offset: Int = 0) {
        for (index, value) in values.enumerated() {
            self[offset + index] = value
        }
    }

    /// Copies values from another typed array, converting to this array's kind.
    public func set(_ values: TypedArray, offset: Int = 0) {
        for index in 0..<values.length {
            self[offset + index] = values[index]
        }
    }

    /// Returns all elements as an array of `Float` values.
    public func toArray() -> [Float] {
        buffer.readCGFloat(offset: byteOffset, length: length, kind: kind)
    }

    @_spi(ThreeSwiftInternal) public func float32Array(
        stride: Int? = nil,
        offset: Int = 0,
        itemSize: Int = 1,
        count: Int? = nil,
    ) -> [Float] {
        let resolvedCount = count ?? (length / itemSize)
        var values = [Float](repeating: 0, count: resolvedCount * itemSize)
        guard resolvedCount > 0, itemSize > 0 else { return values }
        values.withUnsafeMutableBufferPointer { destination in
            guard let base = destination.baseAddress else { return }
            copyFloat32(
                to: base,
                stride: stride ?? itemSize,
                offset: offset,
                itemSize: itemSize,
                count: resolvedCount,
            )
        }
        return values
    }

    @_spi(ThreeSwiftInternal) public func copyFloat32(
        to destination: UnsafeMutablePointer<Float>,
        stride: Int? = nil,
        offset: Int = 0,
        itemSize: Int = 1,
        count: Int? = nil,
        destinationStride: Int? = nil,
    ) {
        let resolvedCount = count ?? (length / itemSize)
        guard resolvedCount > 0, itemSize > 0 else { return }
        buffer.copyFloat32(
            to: destination,
            offset: byteOffset + offset * kind.elementSize,
            stride: stride ?? itemSize,
            itemSize: itemSize,
            count: resolvedCount,
            destinationStride: destinationStride,
            kind: kind,
        )
    }

    @_spi(ThreeSwiftInternal) public func rawBytes() -> [UInt8] {
        buffer.bytes(offset: byteOffset, length: byteLength)
    }

    /// Accesses the raw storage bytes of this view without creating a temporary array.
    @_spi(ThreeSwiftInternal) public func withRawBytes(_ body: (UnsafeRawBufferPointer) -> Void) {
        buffer.withBytes(offset: byteOffset, length: byteLength, body)
    }

    /// Copies raw storage bytes into a destination without a temporary array.
    @_spi(ThreeSwiftInternal) public func copyRawBytes(to destination: UnsafeMutableRawPointer, byteCount: Int? = nil) {
        let available = length * kind.elementSize
        let count = Swift.min(Swift.max(0, byteCount ?? available), available)
        guard count > 0 else { return }
        buffer.copyBytes(to: destination, offset: byteOffset, length: count)
    }

    /// Returns all elements as an array of `Float` values.
    public var elements: [Float] {
        toArray()
    }

    /// Returns a deep copy of the bytes visible in this view.
    public func copy() -> TypedArray {
        let copiedBuffer = buffer.copyRange(offset: byteOffset, length: byteLength)
        return TypedArray(buffer: copiedBuffer, kind: kind, byteOffset: 0, length: length)
    }

    public static func == (lhs: TypedArray, rhs: TypedArray) -> Bool {
        guard lhs.kind == rhs.kind, lhs.length == rhs.length else { return false }
        return lhs.buffer.bytes(offset: lhs.byteOffset, length: lhs.byteLength)
            == rhs.buffer.bytes(offset: rhs.byteOffset, length: rhs.byteLength)
    }
}
