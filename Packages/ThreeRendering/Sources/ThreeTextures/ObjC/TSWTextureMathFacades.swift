#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWTextureUtils)
    public final class TSWTextureUtils: NSObject {
        @objc(contain:aspect:) @discardableResult
        public static func contain(_ texture: TSWTexture, aspect: Float) -> TSWTexture {
            TSWTexture(texture: TextureUtils.contain(texture.texture, aspect: aspect))
        }
        @objc(cover:aspect:) @discardableResult
        public static func cover(_ texture: TSWTexture, aspect: Float) -> TSWTexture {
            TSWTexture(texture: TextureUtils.cover(texture.texture, aspect: aspect))
        }
        @objc(fill:) @discardableResult
        public static func fill(_ texture: TSWTexture) -> TSWTexture {
            TSWTexture(texture: TextureUtils.fill(texture.texture))
        }
    }

    @objc(TSWTextureMipmap)
    public final class TSWTextureMipmap: NSObject {
        var value = TextureMipmap()
        public override init() { super.init() }
        @objc(initWithWidth:height:depth:) public init(width: Int, height: Int, depth: Int) {
            value = TextureMipmap(data: nil, width: width, height: height, depth: depth)
            super.init()
        }
        @objc public var width: Int {
            get { value.width }
            set { value.width = newValue }
        }
        @objc public var height: Int {
            get { value.height }
            set { value.height = newValue }
        }
        @objc public var depth: Int {
            get { value.depth }
            set { value.depth = newValue }
        }
        @objc public var hasData: Bool { value.data != nil }
    }
#endif
