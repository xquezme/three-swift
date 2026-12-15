import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeLoaders
import ThreeTextures

@MainActor
@Suite("TextureLoader")
struct TextureLoaderTests {
    @Test("Extending")
    func extending() {
        let object = TextureLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = TextureLoader()
        #expect(object.priority == .auto)
        #expect(object.cache == .default)
    }

    @Test("load")
    func load() async throws {
        let directory = try TestSupportSupport.makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try TestSupportSupport.writeTestPNG(name: "texture.png", in: directory)

        let loader = TextureLoader()
        let texture = loader.load(url.path)
        #expect(texture.image == nil)

        let loaded: Texture = try await loader.loadAsync(url.path)
        #expect(loaded.width == 2)
        #expect(loaded.height == 2)
        #expect((loaded.source.version ?? 0) > 0)
    }

    @Test("load callback")
    func loadCallback() async throws {
        let directory = try TestSupportSupport.makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try TestSupportSupport.writeTestPNG(name: "callback.png", in: directory, width: 5, height: 3)

        let loader = TextureLoader()
        let texture = try await TestSupportSupport.awaitLoaderCallback {
            (onLoad: @escaping (Texture) -> Void, onError: @escaping (Error) -> Void) in
            loader.load(url.path, onLoad, nil, onError)
        }
        #expect(texture.width == 5)
        #expect(texture.height == 3)
    }
}
