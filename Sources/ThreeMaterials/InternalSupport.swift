import Foundation
import ThreeTextures

enum DefaultShaderSources {
    static let vertex = "\nvoid main() {\n\tgl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );\n}\n"
    static let fragment = "\nvoid main() {\n\tgl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );\n}\n"
}

@MainActor
enum MaterialIDCounter {
    private static var nextID = 0

    static func next() -> Int {
        defer { nextID += 1 }
        return nextID
    }
}

@MainActor
enum MaterialSerialization {
    static func textureUUID(_ texture: Texture, meta: inout [String: Any]) -> String {
        var cache = meta["textures"] as? [String: Any] ?? [:]
        let uuid = texture.uuid
        if cache[uuid] == nil {
            cache[uuid] = [
                "uuid": uuid,
                "name": texture.name,
            ]
        }
        meta["textures"] = cache
        return uuid
    }

    static func cachedObjects(_ key: String, meta: inout [String: Any]) -> [[String: Any]] {
        guard let cache = meta[key] as? [String: Any] else { return [] }
        return cache.keys.sorted().compactMap { key -> [String: Any]? in
            guard var value = cache[key] as? [String: Any] else { return nil }
            value.removeValue(forKey: "metadata")
            return value
        }
    }
}

func materialJSONFloat(_ value: Any?) -> Float? {
    switch value {
    case let value as Float:
        return value
    case let value as Double:
        return Float(value)
    case let value as Int:
        return Float(value)
    case let value as NSNumber:
        return value.floatValue
    default:
        return nil
    }
}

func materialJSONInt(_ value: Any?) -> Int? {
    switch value {
    case let value as Int:
        return value
    case let value as NSNumber:
        return value.intValue
    case let value as Float:
        return Int(value)
    case let value as Double:
        return Int(value)
    default:
        return nil
    }
}

func materialJSONBool(_ value: Any?) -> Bool? {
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

func materialJSONString(_ value: Any?) -> String? {
    value as? String
}

func materialJSONFloats(_ value: Any?) -> [Float]? {
    guard let array = value as? [Any] else { return nil }
    var result: [Float] = []
    for item in array {
        guard let number = materialJSONFloat(item) else { return nil }
        result.append(number)
    }
    return result
}
