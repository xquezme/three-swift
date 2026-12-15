#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWColladaParserUtils)
    public final class TSWColladaParserUtils: NSObject {
        @objc(parseStrings:) public static func parseStrings(_ text: String) -> [String] {
            text.parseStrings()
        }
        @objc(parseId:) public static func parseId(_ text: String) -> String {
            text.parseId()
        }
        @objc(parseFloats:) public static func parseFloats(_ text: String) -> [Float] {
            text.parseFloats()
        }
        @objc(parseInts:) public static func parseInts(_ text: String) -> [Int] {
            text.parseInts()
        }
        @objc(getElementsByTagName:name:) public static func getElementsByTagName(
            _ xml: TSWXMLNode,
            _ name: String,
        ) -> [TSWXMLNode] {
            xml.node.getElementsByTagName(name).map { TSWXMLNode(node: $0) }
        }
    }
#endif
