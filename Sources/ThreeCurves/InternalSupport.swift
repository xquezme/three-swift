import Foundation
import ThreeMath

enum CurveJSON {
    static func dictionary(_ value: Any?) -> [String: Any]? {
        value as? [String: Any]
    }

    static func array(_ value: Any?) -> [Any]? {
        value as? [Any]
    }

    static func string(_ value: Any?) -> String? {
        value as? String
    }

    static func bool(_ value: Any?) -> Bool? {
        value as? Bool
    }

    static func float(_ value: Any?) -> Float? {
        if let value = value as? Float { return value }
        if let value = value as? Double { return Float(value) }
        if let value = value as? Int { return Float(value) }
        if let value = value as? NSNumber { return value.floatValue }
        return nil
    }

    static func int(_ value: Any?) -> Int? {
        if let value = value as? Int { return value }
        if let value = value as? NSNumber { return value.intValue }
        if let value = value as? String { return Int(value) }
        return nil
    }

    static func floatArray(_ value: Any?) -> [Float]? {
        if let value = value as? [Float] { return value }
        if let value = value as? [Double] { return value.map(Float.init) }
        if let value = value as? [Int] { return value.map(Float.init) }
        guard let items = value as? [Any] else { return nil }
        var result: [Float] = []
        result.reserveCapacity(items.count)
        for item in items {
            guard let number = float(item) else { return nil }
            result.append(number)
        }
        return result
    }

    static func vector2(_ value: Any?) -> Vector2? {
        guard let values = floatArray(value), values.count >= 2 else { return nil }
        return Vector2(values[0], values[1])
    }

    static func vector3(_ value: Any?) -> Vector3? {
        guard let values = floatArray(value), values.count >= 3 else { return nil }
        return Vector3(values[0], values[1], values[2])
    }

    static func vectors2(_ value: Any?) -> [Vector2]? {
        guard let items = array(value) else { return nil }
        var result: [Vector2] = []
        result.reserveCapacity(items.count)
        for item in items {
            guard let point = vector2(item) else { return nil }
            result.append(point)
        }
        return result
    }

    static func vectors3(_ value: Any?) -> [Vector3]? {
        guard let items = array(value) else { return nil }
        var result: [Vector3] = []
        result.reserveCapacity(items.count)
        for item in items {
            guard let point = vector3(item) else { return nil }
            result.append(point)
        }
        return result
    }
}
