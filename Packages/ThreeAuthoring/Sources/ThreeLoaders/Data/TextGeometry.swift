import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeCurves
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMacros

/// Generates text geometry from a typeface.
///
/// ```js
/// const geometry = new TextGeometry( 'Hello three.js!', { font, size: 80, depth: 5, curveSegments: 12 } );
/// ```
///
/// ```swift
/// let geometry = TextGeometry("Hello three.js!", options: .init(font: font, size: 80, depth: 5, curveSegments: 12))
/// ```
public final class TextGeometry: ExtrudeGeometry {
    @ThreeMemberwiseInit
    public struct Options {
        @ThreeInit(default: nil)
        public var font: Font?
        @ThreeInit(default: 100)
        public var size: Float
        @ThreeInit(default: 50)
        public var depth: Float
        @ThreeInit(default: 12)
        public var curveSegments: Float
        @ThreeInit(default: 1)
        public var steps: Float
        @ThreeInit(default: false)
        public var bevelEnabled: Bool
        @ThreeInit(default: 10)
        public var bevelThickness: Float
        @ThreeInit(default: 8)
        public var bevelSize: Float
        @ThreeInit(default: 0)
        public var bevelOffset: Float
        @ThreeInit(default: 3)
        public var bevelSegments: Float
        @ThreeInit(default: TextDirection.ltr)
        public var direction: TextDirection
    }

    public init(_ text: String, options: Options = Options()) {
        if let font = options.font {
            let shapes = font.generateShapes(text, size: options.size, direction: options.direction)
            super.init(
                shapes,
                ExtrudeGeometry.Options(
                    curveSegments: options.curveSegments,
                    steps: options.steps,
                    depth: options.depth,
                    bevelEnabled: options.bevelEnabled,
                    bevelThickness: options.bevelThickness,
                    bevelSize: options.bevelSize,
                    bevelOffset: options.bevelOffset,
                    bevelSegments: options.bevelSegments,
                ),
            )
        } else {
            super.init(nil, ExtrudeGeometry.Options())
        }
        type = "TextGeometry"
    }
}
