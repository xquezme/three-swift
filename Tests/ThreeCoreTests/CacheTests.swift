import Testing

@_spi(ThreeSwiftInternal) @testable import ThreeCore

@MainActor
@Suite("Cache")
struct CacheTests {
    @Test("enabled")
    func enabled() {
        let previousEnabled = Cache.enabled
        defer { Cache.enabled = previousEnabled }
        Cache.enabled = false
        #expect(Cache.enabled == false)
        Cache.enabled = true
        #expect(Cache.enabled == true)
    }

    @Test("files")
    func files() {
        Cache.clear()
        #expect(Cache.count == 0)
        #expect(Cache.keys.isEmpty)
    }

    @Test("add/get/remove/clear")
    func operations() {
        let previousEnabled = Cache.enabled
        Cache.clear()
        Cache.enabled = false
        defer {
            Cache.enabled = previousEnabled
            Cache.clear()
        }

        Cache.add("key", "value")
        #expect(Cache.get("key", as: String.self) == nil)

        Cache.enabled = true
        Cache.add("key", "value")
        #expect(Cache.get("key", as: String.self) == "value")

        Cache.add("key", "replacement")
        #expect(Cache.get("key", as: String.self) == "replacement")

        Cache.remove("key")
        #expect(Cache.get("key", as: String.self) == nil)

        Cache.add("value", 42)
        let anyValue: Any? = Cache.get("value", as: Any.self)
        #expect(anyValue as? Int == 42)

        Cache.add("a", 1)
        Cache.add("b", 2)
        #expect(Cache.count == 3)
        Cache.clear()
        #expect(Cache.count == 0)
    }
}
