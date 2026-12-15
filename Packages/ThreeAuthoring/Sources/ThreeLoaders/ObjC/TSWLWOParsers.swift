#if THREE_SWIFT_OBJC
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

    @objc(TSWIFFParser)
    public final class TSWIFFParser: NSObject {
        private let value: IFFParser
        var parser: IFFParser { value }
        public override init() {
            self.value = IFFParser()
            super.init()
        }
        @objc(parseData:) public func parse(_ data: Data) -> [String: Any] {
            value.parse(data)
        }
    }

    @objc(TSWLWO2Parser)
    public final class TSWLWO2Parser: NSObject {
        private let value: LWO2Parser
        @objc(initWithParser:) public init(_ parser: TSWIFFParser) {
            self.value = LWO2Parser(parser.parser)
            super.init()
        }
        @objc public func parseBlock() { value.parseBlock() }
    }

    @objc(TSWLWO3Parser)
    public final class TSWLWO3Parser: NSObject {
        private let value: LWO3Parser
        @objc(initWithParser:) public init(_ parser: TSWIFFParser) {
            self.value = LWO3Parser(parser.parser)
            super.init()
        }
        @objc public func parseBlock() { value.parseBlock() }
    }
#endif
