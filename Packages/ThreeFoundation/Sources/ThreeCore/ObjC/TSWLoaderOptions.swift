#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCore
    import ThreeMath

    @objc(TSWLoaderCrossOrigin)
    public final class TSWLoaderCrossOrigin: NSObject {
        let value: LoaderCrossOrigin
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = LoaderCrossOrigin(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .anonymous
                valid = false
            }
            super.init()
        }

        init(value: LoaderCrossOrigin) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWLoaderCrossOrigin) -> Bool {
            value == other.value
        }
        @objc public static var anonymous: TSWLoaderCrossOrigin { TSWLoaderCrossOrigin(value: .anonymous) }
        @objc public static var useCredentials: TSWLoaderCrossOrigin { TSWLoaderCrossOrigin(value: .useCredentials) }
    }

    @objc(TSWRequestPriority)
    public final class TSWRequestPriority: NSObject {
        let value: RequestPriority
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = RequestPriority(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .auto
                valid = false
            }
            super.init()
        }

        init(value: RequestPriority) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWRequestPriority) -> Bool {
            value == other.value
        }
        @objc public static var high: TSWRequestPriority { TSWRequestPriority(value: .high) }
        @objc public static var low: TSWRequestPriority { TSWRequestPriority(value: .low) }
        @objc public static var auto: TSWRequestPriority { TSWRequestPriority(value: .auto) }
    }

    @objc(TSWRequestCache)
    public final class TSWRequestCache: NSObject {
        let value: RequestCache
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = RequestCache(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .default
                valid = false
            }
            super.init()
        }

        init(value: RequestCache) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWRequestCache) -> Bool {
            value == other.value
        }
        @objc public static var `default`: TSWRequestCache { TSWRequestCache(value: .`default`) }
        @objc public static var noStore: TSWRequestCache { TSWRequestCache(value: .noStore) }
        @objc public static var reload: TSWRequestCache { TSWRequestCache(value: .reload) }
        @objc public static var noCache: TSWRequestCache { TSWRequestCache(value: .noCache) }
        @objc public static var forceCache: TSWRequestCache { TSWRequestCache(value: .forceCache) }
        @objc public static var onlyIfCached: TSWRequestCache { TSWRequestCache(value: .onlyIfCached) }
    }

    @objc(TSWAttributePackingMethod)
    public final class TSWAttributePackingMethod: NSObject {
        let value: AttributePackingMethod
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = AttributePackingMethod(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .default
                valid = false
            }
            super.init()
        }

        init(value: AttributePackingMethod) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWAttributePackingMethod) -> Bool {
            value == other.value
        }
        @objc public static var `default`: TSWAttributePackingMethod { TSWAttributePackingMethod(value: .`default`) }
        @objc public static var oct1Byte: TSWAttributePackingMethod { TSWAttributePackingMethod(value: .oct1Byte) }
        @objc public static var oct2Byte: TSWAttributePackingMethod { TSWAttributePackingMethod(value: .oct2Byte) }
        @objc public static var angles: TSWAttributePackingMethod { TSWAttributePackingMethod(value: .angles) }
    }
#endif
