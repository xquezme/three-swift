import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// Shared JSON value helpers for internal parsers.
@_spi(ThreeSwiftInternal) public enum JSONSupport: Sendable {
    @_spi(ThreeSwiftInternal) public static func dictionary(_ value: Any?) -> [String: Any]? {
        value as? [String: Any]
    }

    @_spi(ThreeSwiftInternal) public static func array(_ value: Any?) -> [Any]? {
        guard let value else { return nil }
        if let values = value as? [Any] { return values }
        if let values = value as? [Float] { return values.map { $0 } }
        if let values = value as? [Double] { return values.map { $0 } }
        if let values = value as? [Int] { return values.map { $0 } }
        return nil
    }

    @_spi(ThreeSwiftInternal) public static func string(_ value: Any?) -> String? {
        value as? String
    }

    @_spi(ThreeSwiftInternal) public static func bool(_ value: Any?) -> Bool? {
        switch value {
        case let value as Bool:
            return value
        case let value as Int:
            return value != 0
        case let value as NSNumber:
            return value.boolValue
        default:
            return nil
        }
    }

    @_spi(ThreeSwiftInternal) public static func float(_ value: Any?) -> Float? {
        switch value {
        case let value as Float:
            return value
        case let value as Double:
            return Float(value)
        case let value as Float:
            return Float(value)
        case let value as Int:
            return Float(value)
        case let value as NSNumber:
            return Float(value.doubleValue)
        default:
            return nil
        }
    }

    @_spi(ThreeSwiftInternal) public static func double(_ value: Any?) -> Double? {
        switch value {
        case let value as Double:
            return value
        case let value as Float:
            return Double(value)
        case let value as Int:
            return Double(value)
        case let value as NSNumber:
            return value.doubleValue
        default:
            return nil
        }
    }

    @_spi(ThreeSwiftInternal) public static func int(_ value: Any?) -> Int? {
        switch value {
        case let value as Int:
            return value
        case let value as NSNumber:
            return value.intValue
        case let value as Float:
            return Int(value)
        case let value as Float:
            return Int(value)
        case let value as Double:
            return Int(value)
        default:
            return nil
        }
    }

    @_spi(ThreeSwiftInternal) public static func floats(_ value: Any?) -> [Float]? {
        guard let array = array(value) else { return nil }
        var result: [Float] = []
        result.reserveCapacity(array.count)
        for item in array {
            guard let number = float(item) else { return nil }
            result.append(number)
        }
        return result
    }

    @_spi(ThreeSwiftInternal) public static func ints(_ value: Any?) -> [Int]? {
        guard let array = array(value) else { return nil }
        var result: [Int] = []
        result.reserveCapacity(array.count)
        for item in array {
            guard let number = int(item) else { return nil }
            result.append(number)
        }
        return result
    }

    @_spi(ThreeSwiftInternal) public static func euler(_ value: Any?) -> Euler? {
        guard let array = array(value), array.count >= 3,
            let x = float(array[0]),
            let y = float(array[1]),
            let z = float(array[2])
        else {
            return nil
        }
        var order = EulerOrder.xyz
        if array.count > 3 {
            if let raw = array[3] as? EulerOrder {
                order = raw
            } else if let raw = array[3] as? String, let parsed = EulerOrder(rawValue: raw) {
                order = parsed
            }
        }
        return Euler(x, y, z, order)
    }

    @_spi(ThreeSwiftInternal) public static func eulerArray(_ value: Euler) -> [Any] {
        [value.x, value.y, value.z, value.order.rawValue]
    }
}
