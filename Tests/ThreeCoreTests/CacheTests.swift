import Testing
@testable import ThreeCore

@MainActor
@Suite("Cache")
struct CacheTests {
    @Test("enabled")
    func enabled() {
        let actual = Cache.enabled
        let expected = false
        #expect(actual == expected)
    }

    @Test("files")
    func files() {
        let actual = Cache.files.isEmpty
        let expected = true
        #expect(actual == expected)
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
        #expect(Cache.get("key") == nil)

        Cache.enabled = true
        Cache.add("key", "value")
        #expect(Cache.get("key") as? String == "value")

        Cache.add("key", "replacement")
        #expect(Cache.get("key") as? String == "replacement")

        Cache.remove("key")
        #expect(Cache.get("key") == nil)

        Cache.add("a", 1)
        Cache.add("b", 2)
        Cache.clear()
        #expect(Cache.files.isEmpty)
    }
}
