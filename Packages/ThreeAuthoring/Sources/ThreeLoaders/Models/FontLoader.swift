import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeCurves

/// Loads typeface JSON files and creates a `Font`.
///
/// ```js
/// const loader = new FontLoader();
/// const font = await loader.loadAsync( 'fonts/helvetiker_regular.typeface.json' );
/// ```
///
/// ```swift
/// let loader = FontLoader()
/// let font: Font = try await loader.loadAsync("fonts/helvetiker_regular.typeface.json")
/// ```
public final class FontLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    public override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let loader = FileLoader(manager)
        loader.setPath(path)
        loader.setRequestHeader(requestHeader)
        loader.setWithCredentials(withCredentials)
        loader.load(
            url,
            { text in
                let font = self.parse(text)
                onLoad?(font as Any)
            },
            onProgress,
            onError,
        )
    }

    public override func loadAsync(_ url: String, _ onProgress: ((Loader.Progress) -> Void)? = nil) async throws -> Any
    {
        let loader = FileLoader(manager)
        loader.setPath(path)
        loader.setRequestHeader(requestHeader)
        loader.setWithCredentials(withCredentials)
        let text: String = try await loader.loadAsync(url, onProgress)
        return try parseFont(text)
    }

    public override func parse(_ data: Any) -> Any? {
        do {
            return try parseFont(data)
        } catch {
            return nil
        }
    }

    public func parseFont(_ data: Any) throws -> Font {
        if let text = data as? String {
            let json = try JSONSerialization.jsonObject(with: Data(text.utf8))
            guard let dictionary = json as? [String: Any] else {
                throw FontError.invalidData
            }
            return Font(dictionary)
        }
        guard let dictionary = data as? [String: Any] else {
            throw FontError.invalidData
        }
        return Font(dictionary)
    }

    public enum FontError: Error, Sendable {
        case invalidData
    }
}

/// A typeface loaded from typeface JSON data.
///
/// ```js
/// const font = new Font( data );
/// const shapes = font.generateShapes( 'Hello', 100 );
/// ```
///
/// ```swift
/// let font = Font(data)
/// let shapes = font.generateShapes("Hello", size: 100)
/// ```
public final class Font {
    public static let directions = TextDirection.allCases.map(\.rawValue)

    public let isFont = true
    public let type = "Font"
    public var data: [String: Any]

    public init(_ data: [String: Any]) {
        self.data = data
    }

    public func generateShapes(_ text: String, size: Float = 100, direction: TextDirection = .ltr) -> [Shape] {
        let paths = createPaths(text, size, data, direction)
        var shapes: [Shape] = []
        for path in paths {
            shapes.append(contentsOf: path.toShapes())
        }
        return shapes
    }

    private func createPaths(
        _ text: String,
        _ size: Float,
        _ data: [String: Any],
        _ direction: TextDirection,
    ) -> [ShapePath] {
        let resolution = (data["resolution"] as? NSNumber)?.floatValue ?? 1000
        let boundingBox = data["boundingBox"] as? [String: Any] ?? [:]
        let yMax = (boundingBox["yMax"] as? NSNumber)?.floatValue ?? 0
        let yMin = (boundingBox["yMin"] as? NSNumber)?.floatValue ?? 0
        let underlineThickness = (data["underlineThickness"] as? NSNumber)?.floatValue ?? 0
        let ascender = (data["ascender"] as? NSNumber)?.floatValue ?? 0
        let scale = size / resolution
        let lineHeight = (yMax - yMin + underlineThickness) * scale
        var chars = Array(text)
        if direction == .rtl || direction == .tb { chars.reverse() }
        var paths: [ShapePath] = []
        var offsetX: Float = 0
        var offsetY: Float = 0
        for char in chars {
            if char == "\n" {
                offsetX = 0
                offsetY -= lineHeight
                continue
            }
            let glyphs = data["glyphs"] as? [String: Any] ?? [:]
            guard let glyph = (glyphs[String(char)] ?? glyphs["?"]) as? [String: Any] else {
                let family = data["familyName"] as? String ?? ""
                ("Font: character \"\(char)\" does not exist in font family \(family).").logError()
                continue
            }
            let path = ShapePath()
            if let outlineString = glyph["o"] as? String {
                let outline = outlineString.split(separator: " ").map(String.init)
                var index = 0
                func value() -> Float {
                    guard index < outline.count else { return 0 }
                    let result = Double(outline[index]).map { Float($0) } ?? 0
                    index += 1
                    return result
                }
                while index < outline.count {
                    let action = outline[index]
                    index += 1
                    switch action {
                    case "m":
                        let x = value() * scale + offsetX
                        let y = value() * scale + offsetY
                        path.moveTo(x, y)
                    case "l":
                        let x = value() * scale + offsetX
                        let y = value() * scale + offsetY
                        path.lineTo(x, y)
                    case "q":
                        let cpx = value() * scale + offsetX
                        let cpy = value() * scale + offsetY
                        let cpx1 = value() * scale + offsetX
                        let cpy1 = value() * scale + offsetY
                        path.quadraticCurveTo(cpx1, cpy1, cpx, cpy)
                    case "b":
                        let cpx = value() * scale + offsetX
                        let cpy = value() * scale + offsetY
                        let cpx1 = value() * scale + offsetX
                        let cpy1 = value() * scale + offsetY
                        let cpx2 = value() * scale + offsetX
                        let cpy2 = value() * scale + offsetY
                        path.bezierCurveTo(cpx1, cpy1, cpx2, cpy2, cpx, cpy)
                    default:
                        break
                    }
                }
            }
            let advance = (glyph["ha"] as? NSNumber)?.floatValue ?? 0
            if direction == .tb {
                offsetX = 0
                offsetY += ascender * scale
            } else {
                offsetX += advance * scale
            }
            paths.append(path)
        }
        return paths
    }
}

extension String {
    fileprivate func logError() {
        ConsoleOutput.error(self)
    }
}
