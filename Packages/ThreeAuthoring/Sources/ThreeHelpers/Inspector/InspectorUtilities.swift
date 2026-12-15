import Foundation

private let inspectorStorageKey = "threejs-inspector"
private let inspectorRevision = "187"
extension String {
    /// Returns the stored inspector state for an identifier.
    public func getItem() -> [String: Any] {
        guard let defaults = UserDefaults.standard.data(forKey: inspectorStorageKey),
            let data = try? JSONSerialization.jsonObject(with: defaults) as? [String: Any]
        else {
            return [:]
        }
        if data["version"] as? String != inspectorRevision {
            UserDefaults.standard.removeObject(forKey: inspectorStorageKey)
            return [:]
        }
        return data[self] as? [String: Any] ?? [:]
    }
}
extension String {
    /// Stores or removes inspector state for an identifier.
    public func setItem(_ state: [String: Any]?) {
        var data: [String: Any] = [:]
        if let stored = UserDefaults.standard.data(forKey: inspectorStorageKey),
            let decoded = try? JSONSerialization.jsonObject(with: stored) as? [String: Any]
        {
            data = decoded
        }
        if let state {
            data[self] = state
        } else {
            data.removeValue(forKey: self)
        }
        var settings = data["settings"] as? [String: Any] ?? [:]
        settings["storage"] = settings["storage"] ?? "native"
        data["settings"] = settings
        data["version"] = inspectorRevision
        if let encoded = try? JSONSerialization.data(withJSONObject: data) {
            UserDefaults.standard.set(encoded, forKey: inspectorStorageKey)
        }
    }
}

extension Double {
    /// Formats a byte count using binary size units.
    public func formatBytes(decimals: Int = 2) -> String {
        if self == 0 { return "0 Bytes" }
        let units = ["Bytes", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"]
        let index = Swift.min(Int(Foundation.floor(Foundation.log(self) / Foundation.log(1024.0))), units.count - 1)
        let dm = Swift.max(decimals, 0)
        let value = (self / Foundation.pow(1024.0, Double(index)))
        let rounded = (value * Foundation.pow(10.0, Double(dm))).rounded() / Foundation.pow(10.0, Double(dm))
        return "\(rounded) \(units[index])"
    }
}

extension String {
    /// Inserts spaces before capital letters that follow lowercase letters or digits.
    public func splitCamelCase() -> String {
        var result = ""
        var previous: Character?
        for character in self {
            if let previous, previous.isLowercase || previous.isNumber, character.isUppercase {
                result.append(" ")
            }
            result.append(character)
            previous = character
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// A native equivalent of an inspector value span holding display text.
public final class InspectorValueSpan {
    /// The span text content.
    public var text: String?

    /// Creates an empty value span.
    public init() {}
}
extension InspectorValueSpan {
    /// Returns the text content of an inspector element.
    public func getText() -> String? {
        self.text
    }
}
extension InspectorValueSpan {
    /// Sets the text content of an inspector element when it changes.
    public func setText(_ text: String?) {
        if self.text != text {
            self.text = text
        }
    }
}

extension String {
    /// Splits a slash-separated path into a trimmed directory path and name.
    public func splitPath() -> (path: String, name: String) {
        guard let slash = self.lastIndex(of: "/") else {
            return (path: "", name: self.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        let pathPart = String(self[..<slash]).trimmingCharacters(in: .whitespacesAndNewlines)
        let namePart = String(self[self.index(after: slash)...]).trimmingCharacters(in: .whitespacesAndNewlines)
        return (path: pathPart, name: namePart)
    }
}
