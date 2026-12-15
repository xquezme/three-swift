#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeCore

    @objc(TSWEventPayload)
    public final class TSWEventPayload: NSObject {
        public override init() { super.init() }
    }

    @objc(TSWEventValue)
    public final class TSWEventValue: NSObject {
        let value: EventValue

        public override init() {
            value = .string("")
            super.init()
        }

        init(value: EventValue) {
            self.value = value
            super.init()
        }

        @objc(initWithString:)
        public convenience init(string: String) {
            self.init(value: .string(string))
        }

        @objc(initWithInt:)
        public convenience init(int: Int) {
            self.init(value: .int(int))
        }

        @objc(initWithFloat:)
        public convenience init(float: Float) {
            self.init(value: .float(float))
        }

        @objc(initWithBool:)
        public convenience init(bool: Bool) {
            self.init(value: .bool(bool))
        }

        @objc public var stringValue: String? {
            if case .string(let value) = value { return value }
            return nil
        }
        @objc public var intValue: NSNumber? {
            if case .int(let value) = value { return NSNumber(value: value) }
            return nil
        }
        @objc public var floatValue: NSNumber? {
            if case .float(let value) = value { return NSNumber(value: value) }
            return nil
        }
        @objc public var boolValue: NSNumber? {
            if case .bool(let value) = value { return NSNumber(value: value) }
            return nil
        }
    }

    @objc(TSWLoaderResultTypeMismatchError)
    public final class TSWLoaderResultTypeMismatchError: NSObject {
        let value: LoaderResultTypeMismatchError?

        public override init() {
            value = nil
            super.init()
        }

        init(value: LoaderResultTypeMismatchError) {
            self.value = value
            super.init()
        }

        @objc(initWithURL:expected:)
        public init(url: String, expected: String) {
            value = LoaderResultTypeMismatchError(url: url, expected: expected)
            super.init()
        }

        @objc public var url: String { value?.url ?? "" }
        @objc public var expected: String { value?.expected ?? "" }
        @objc public var errorDescription: String { value?.errorDescription ?? "" }
        @objc public var nsError: NSError {
            NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: errorDescription])
        }
    }
#endif
