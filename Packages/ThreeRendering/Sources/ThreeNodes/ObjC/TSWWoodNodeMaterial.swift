#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWWoodPreset)
    public final class TSWWoodPreset: NSObject {
        let preset: WoodPreset
        @objc(initWithGenus:finish:) public init(genus: String, finish: String) {
            self.preset = WoodPreset(genus, finish)
            super.init()
        }
        @objc public var genus: String { preset.genus }
        @objc public var finish: String { preset.finish }
        @objc public var centerSize: Float { preset.centerSize }
        @objc public var ringThickness: Float { preset.ringThickness }
        @objc public var clearcoat: Float { preset.clearcoat }
        @objc public var clearcoatRoughness: Float { preset.clearcoatRoughness }
        @objc public var clearcoatDarken: Float { preset.clearcoatDarken }
    }

    @objc(TSWWoodNodeMaterial)
    public final class TSWWoodNodeMaterial: TSWMaterial {
        private var wood: WoodNodeMaterial { material as! WoodNodeMaterial }
        public override init() { super.init(material: WoodNodeMaterial()) }
        @objc(initWithGenus:finish:) public init(genus: String, finish: String) {
            super.init(material: WoodNodeMaterial(genus: genus, finish: finish))
        }
        @objc(initWithPreset:) public init(preset: TSWWoodPreset) {
            super.init(material: WoodNodeMaterial(preset: preset.preset))
        }
        @objc(fromPresetGenus:finish:) public static func fromPreset(
            genus: String,
            finish: String,
        ) -> TSWWoodNodeMaterial {
            TSWWoodNodeMaterial(genus: genus, finish: finish)
        }
        @objc public var isWoodNodeMaterial: Bool { wood.isWoodNodeMaterial }
        @objc public var genus: String { wood.genus }
        @objc public var finish: String { wood.finish }
        @objc public var clearcoat: Float { wood.clearcoat }
        @objc public var clearcoatRoughness: Float { wood.clearcoatRoughness }
    }
#endif
