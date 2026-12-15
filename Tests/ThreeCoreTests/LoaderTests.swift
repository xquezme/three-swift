import Testing

@_spi(ThreeSwiftInternal) @testable import ThreeCore

@MainActor
@Suite("Loader")
struct LoaderTests {
    @Test("request settings")
    func requestSettings() {
        let loader = Loader()
        #expect(loader.priority == .auto)
        #expect(loader.cache == .default)
        #expect(loader.setPriority(.high) === loader)
        #expect(loader.setCache(.noStore) === loader)
        #expect(loader.priority == .high)
        #expect(loader.cache == .noStore)
    }

    @Test("Instancing")
    func instancing() {
        let object = Loader()
        #expect(object.crossOrigin == .anonymous)
        #expect(object.withCredentials == false)
        #expect(object.path == "")
        #expect(object.resourcePath == "")
        #expect(object.requestHeader.isEmpty)
        #expect(Loader.DEFAULT_MATERIAL_NAME == "__DEFAULT")
    }

    @Test("manager")
    func manager() {
        let object = Loader().manager
        #expect(type(of: object) == LoadingManager.self)
        #expect(object === LoadingManager.default)
    }

    @Test("crossOrigin")
    func crossOrigin() {
        let actual = Loader().crossOrigin
        let expected: LoaderCrossOrigin = .anonymous
        #expect(actual == expected)
        #expect(actual.rawValue == "anonymous")
    }

    @Test("withCredentials")
    func withCredentials() {
        let actual = Loader().withCredentials
        let expected = false
        #expect(actual == expected)
    }

    @Test("path")
    func path() {
        let actual = Loader().path
        let expected = ""
        #expect(actual == expected)
    }

    @Test("resourcePath")
    func resourcePath() {
        let actual = Loader().resourcePath
        let expected = ""
        #expect(actual == expected)
    }

    @Test("requestHeader")
    func requestHeader() {
        let actual = Loader().requestHeader
        let expected: [String: String] = [:]
        #expect(actual == expected)
    }

    @Test("setters chain")
    func settersChain() {
        let loader = Loader()
        let result =
            loader
            .setCrossOrigin(.useCredentials)
            .setWithCredentials(true)
            .setPath("assets/")
            .setResourcePath("assets/res/")
            .setRequestHeader(["Authorization": "Bearer token"])
            .setPriority(.low)
            .setCache(.noCache)

        #expect(result === loader)
        #expect(loader.crossOrigin == .useCredentials)
        #expect(loader.withCredentials)
        #expect(loader.path == "assets/")
        #expect(loader.resourcePath == "assets/res/")
        #expect(loader.requestHeader == ["Authorization": "Bearer token"])
        #expect(loader.priority == .low)
        #expect(loader.cache == .noCache)
    }

    @Test("custom manager")
    func customManager() {
        let manager = LoadingManager()
        let loader = Loader(manager)
        #expect(loader.manager === manager)
    }

    @Test("abort returns self")
    func abort() {
        let loader = Loader()
        #expect(loader.abort() === loader)
    }
}
