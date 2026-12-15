#if THREE_SWIFT_OBJC
    import Foundation

    @objc(TSWMaterialType)
    public final class TSWMaterialType: NSObject {
        let value: MaterialType

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            value = MaterialType(rawValue: rawValue) ?? .custom(rawValue)
            super.init()
        }

        init(value: MaterialType) {
            self.value = value
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }

        @objc(equals:)
        public func equals(_ other: TSWMaterialType) -> Bool {
            value == other.value
        }

        @objc public static var material: TSWMaterialType { TSWMaterialType(value: .material) }
        @objc public static var meshBasicMaterial: TSWMaterialType { TSWMaterialType(value: .meshBasicMaterial) }
        @objc public static var meshDepthMaterial: TSWMaterialType { TSWMaterialType(value: .meshDepthMaterial) }
        @objc public static var meshDistanceMaterial: TSWMaterialType { TSWMaterialType(value: .meshDistanceMaterial) }
        @objc public static var meshLambertMaterial: TSWMaterialType { TSWMaterialType(value: .meshLambertMaterial) }
        @objc public static var meshMatcapMaterial: TSWMaterialType { TSWMaterialType(value: .meshMatcapMaterial) }
        @objc public static var meshNormalMaterial: TSWMaterialType { TSWMaterialType(value: .meshNormalMaterial) }
        @objc public static var meshPhongMaterial: TSWMaterialType { TSWMaterialType(value: .meshPhongMaterial) }
        @objc public static var meshStandardMaterial: TSWMaterialType { TSWMaterialType(value: .meshStandardMaterial) }
        @objc public static var meshPhysicalMaterial: TSWMaterialType { TSWMaterialType(value: .meshPhysicalMaterial) }
        @objc public static var meshToonMaterial: TSWMaterialType { TSWMaterialType(value: .meshToonMaterial) }
        @objc public static var pointsMaterial: TSWMaterialType { TSWMaterialType(value: .pointsMaterial) }
        @objc public static var lineBasicMaterial: TSWMaterialType { TSWMaterialType(value: .lineBasicMaterial) }
        @objc public static var lineDashedMaterial: TSWMaterialType { TSWMaterialType(value: .lineDashedMaterial) }
        @objc public static var spriteMaterial: TSWMaterialType { TSWMaterialType(value: .spriteMaterial) }
        @objc public static var shadowMaterial: TSWMaterialType { TSWMaterialType(value: .shadowMaterial) }
        @objc public static var shaderMaterial: TSWMaterialType { TSWMaterialType(value: .shaderMaterial) }
        @objc public static var rawShaderMaterial: TSWMaterialType { TSWMaterialType(value: .rawShaderMaterial) }
        @objc public static var ldrawConditionalLineMaterial: TSWMaterialType {
            TSWMaterialType(value: .ldrawConditionalLineMaterial)
        }
        @objc public static var nodeMaterial: TSWMaterialType { TSWMaterialType(value: .nodeMaterial) }
        @objc public static var meshBasicNodeMaterial: TSWMaterialType {
            TSWMaterialType(value: .meshBasicNodeMaterial)
        }
        @objc public static var nodeMaterialInstance: TSWMaterialType { TSWMaterialType(value: .nodeMaterialInstance) }
        @objc public static var woodNodeMaterial: TSWMaterialType { TSWMaterialType(value: .woodNodeMaterial) }
    }
#endif
