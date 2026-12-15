import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MeshoptDecoder")
struct MeshoptDecoderTests {
    @Test("reports unsupported decoder")
    func unsupported() async {
        let decoder = MeshoptDecoder.shared
        #expect(decoder.supported == false)
        do {
            try await decoder.ready()
            Issue.record("Expected ready() to fail")
        } catch let error as MeshoptDecoderError {
            #expect(error == .decoderUnavailable)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        #expect(throws: MeshoptDecoderError.decoderUnavailable) {
            _ = try decoder.decodeGltfBuffer(count: 4, size: 3, source: Data([1, 2, 3]), mode: "ATTRIBUTES")
        }
        #expect(throws: MeshoptDecoderError.decoderUnavailable) {
            var target = [UInt8](repeating: 0, count: 12)
            try decoder.decodeVertexBuffer(target: &target, count: 4, size: 3, source: Data([1, 2, 3]), filter: "NONE")
        }
        #expect(throws: MeshoptDecoderError.decoderUnavailable) {
            var target = [UInt8](repeating: 0, count: 12)
            try decoder.decodeIndexBuffer(target: &target, count: 4, size: 2, source: Data([1, 2, 3]))
        }
        #expect(throws: MeshoptDecoderError.decoderUnavailable) {
            var target = [UInt8](repeating: 0, count: 12)
            try decoder.decodeIndexSequence(target: &target, count: 4, size: 2, source: Data([1, 2, 3]))
        }
        #expect(throws: MeshoptDecoderError.unsupportedMode("UNKNOWN")) {
            _ = try decoder.decodeGltfBuffer(count: 4, size: 3, source: Data(), mode: "UNKNOWN")
        }
    }
}
