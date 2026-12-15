import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders

@MainActor
@Suite("DRACOLoader")
struct DRACOLoaderTests {
    @Test("Instancing and configuration")
    func instancing() {
        let loader = DRACOLoader()
        #expect(loader.decoderPath == "")
        #expect(loader.workerLimit == 4)
        #expect(loader.decoderConfig.isEmpty)
        let base: Loader = loader
        #expect(base === loader)
        #expect(loader.setDecoderPath("/draco/") === loader)
        #expect(loader.decoderPath == "/draco/")
        loader.setDecoderConfig(["type": "js"])
        #expect(loader.decoderConfig["type"] as? String == "js")
        loader.setWorkerLimit(0)
        #expect(loader.workerLimit == 1)
        loader.preload()
        loader.dispose()
        #expect(loader.decoderConfig.isEmpty)
    }

    @Test("parse reports decoder unavailable")
    func parseUnavailable() {
        let loader = DRACOLoader()
        #expect(throws: DRACOLoaderError.decoderUnavailable) {
            _ = try loader.parse(Data([1, 2, 3]))
        }
        #expect(throws: DRACOLoaderError.decoderUnavailable) {
            _ = try loader.decodeDracoFile(Data([1, 2, 3]))
        }
        var received: Error?
        loader.parse(
            Data([1, 2, 3]),
            onLoad: { _ in Issue.record("Unexpected geometry") },
            onError: { error in received = error }
        )
        #expect((received as? DRACOLoaderError) == .decoderUnavailable)
        let base: Loader = loader
        #expect(base.parse(Data([1, 2, 3])) == nil)
    }

    @Test("load reports decoder unavailable for readable files")
    func loadUnavailable() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "bunny.drc", data: Data([1, 2, 3, 4]), in: directory)
        await #expect(throws: DRACOLoaderError.decoderUnavailable) {
            _ = try await DRACOLoader().loadAsync(url.path)
        }
        await #expect(throws: DRACOLoaderError.decoderUnavailable) {
            _ = try await DRACOLoader().loadAsync(url.path, nil) as? BufferGeometry
        }
        var callbackError: Error?
        do {
            _ = try await awaitLoaderCallback {
                (onLoad: @escaping (BufferGeometry) -> Void, onError: @escaping (Error) -> Void) in
                DRACOLoader().load(url.path, onLoad, nil, onError)
            }
            Issue.record("Expected callback load to fail")
        } catch {
            callbackError = error
        }
        #expect((callbackError as? DRACOLoaderError) == .decoderUnavailable)
    }

    @Test("load reports missing files")
    func loadMissing() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let missing = directory.appendingPathComponent("missing.drc").path
        await #expect(throws: LoaderError.self) {
            _ = try await DRACOLoader().loadAsync(missing)
        }
    }
}
