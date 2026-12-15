import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

@MainActor
@Suite("VOXLoader")
struct VOXLoaderTests {
    @Test("Extending")
    func extending() {
        let object = VOXLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = VOXLoader()
        #expect(loader.priority == .auto)
        #expect(loader.path == "")
    }

    @Test("parse chunks and greedy mesh")
    func parseChunksAndMesh() throws {
        let result = try VOXLoader().parse(VOXLoaderTestsPrivateSupport.makeSimpleVOX())
        #expect(result.chunks.count == 1)
        let chunk = try #require(result.chunks.first)
        #expect(chunk.size == VOXChunk.Size(x: 2, y: 1, z: 1))
        #expect(chunk.data == [0, 0, 0, 2])
        #expect(chunk.palette.count == 256)
        #expect(chunk.palette[2] == 0xffcc_ffff)
        #expect(chunk.palette[1] == 0xffff_ffff)
        #expect(result.scene == nil)

        let mesh = VOXLoader.buildMesh(chunk)
        let positions = mesh.geometry.getAttribute(.position, as: BufferAttribute.self)
        #expect(positions?.count == 24)
        let indices = mesh.geometry.index as? BufferAttribute
        #expect(indices?.count == 36)
        mesh.geometry.computeBoundingBox()
        let box = try #require(mesh.geometry.boundingBox)
        #expect(abs(box.min.x - (-1)) < 0.0001)
        #expect(abs(box.max.x) < 0.0001)
        #expect(abs(box.min.y + 0.5) < 0.0001)
        #expect(abs(box.max.y - 0.5) < 0.0001)
        #expect(abs(box.min.z + 0.5) < 0.0001)
        #expect(abs(box.max.z - 0.5) < 0.0001)

        let material = try #require(mesh.material as? MeshStandardMaterial)
        #expect(material.vertexColors == true)
        let colors = mesh.geometry.getAttribute(.color, as: BufferAttribute.self)
        #expect(colors?.count == 24)
        var expected = Color()
        expected.setRGB(1, 1, Float(0xcc) / 255, SRGBColorSpace)
        let values = colors?.array.toArray() ?? []
        #expect(abs(values[0] - expected.r) < 0.0001)
        #expect(abs(values[1] - expected.g) < 0.0001)
        #expect(abs(values[2] - expected.b) < 0.0001)
    }

    @Test("RGBA palette override")
    func paletteOverride() throws {
        let result = try VOXLoader().parse(VOXLoaderTestsPrivateSupport.makeSimpleVOX(withRGBA: true))
        let chunk = try #require(result.chunks.first)
        #expect(chunk.palette[0] == 0)
        #expect(chunk.palette[1] == 0xff00_00ff)
        #expect(chunk.palette[2] == 0)

        let mesh = VOXLoader.buildMesh(chunk)
        let colors = mesh.geometry.getAttribute(.color, as: BufferAttribute.self)
        let values = colors?.array.toArray() ?? []
        #expect(abs(values[0] - 1) < 0.0001)
        #expect(abs(values[1]) < 0.0001)
        #expect(abs(values[2]) < 0.0001)
    }

    @Test("build data 3D texture")
    func data3DTexture() throws {
        let result = try VOXLoader().parse(VOXLoaderTestsPrivateSupport.makeSimpleVOX())
        let chunk = try #require(result.chunks.first)
        let texture = VOXLoader.buildData3DTexture(chunk)
        #expect(texture.format == RedFormat)
        #expect(texture.minFilter == NearestFilter)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.unpackAlignment == 1)
        guard case .typedArray(let pixels, let width, let height, let depth)? = texture.image else {
            Issue.record("Expected typed array image source")
            return
        }
        #expect(width == 2)
        #expect(height == 1)
        #expect(depth == 1)
        #expect(pixels?.toArray() == [255, 0])
    }

    @Test("parse node scene graph")
    func sceneGraph() throws {
        let result = try VOXLoader().parse(VOXLoaderTestsPrivateSupport.makeSceneVOX())
        let scene = try #require(result.scene as? Mesh)
        #expect(scene.name == "Root")
        #expect(abs(scene.position.x - 1) < 0.0001)
        #expect(abs(scene.position.y - 3) < 0.0001)
        #expect(abs(scene.position.z - (-2)) < 0.0001)
        #expect(scene.geometry.getAttribute(.position)?.count == 24)
    }

    @Test("load asynchronously and base entry point")
    func loadAsync() async throws {
        let directory = try TestSupportSupport.makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try TestSupportSupport.writeTemporaryFile(
            name: "model.vox",
            data: VOXLoaderTestsPrivateSupport.makeSimpleVOX(),
            in: directory,
        )
        let loader = VOXLoader()
        let loaded: VOXResult = try await loader.loadAsync(url.path)
        #expect(loaded.chunks.count == 1)
        let parsed: VOXResult? = VOXLoader().parse(
            VOXLoaderTestsPrivateSupport.makeSimpleVOX() as Any,
            as: VOXResult.self,
        )
        #expect(parsed?.chunks.count == 1)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try VOXLoader().parse(Data())
        }
        #expect(throws: LoaderError.self) {
            _ = try VOXLoader().parse(VOXLoaderTestsPrivateSupport.makeVOXFile(version: 100, chunks: []))
        }
        var badMagic = VOXLoaderTestsPrivateSupport.makeVOXFile(chunks: [])
        badMagic[0] = 0
        #expect(throws: LoaderError.self) {
            _ = try VOXLoader().parse(badMagic)
        }
        let truncated = VOXLoaderTestsPrivateSupport.makeSimpleVOX().dropLast(4)
        #expect(throws: LoaderError.self) {
            _ = try VOXLoader().parse(Data(truncated))
        }
        var xyzi = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &xyzi)
        xyzi.append(contentsOf: [0, 0, 0, 2])
        let noSize = VOXLoaderTestsPrivateSupport.makeVOXFile(chunks: [
            VOXLoaderTestsPrivateSupport.voxChunk("XYZI", xyzi)
        ])
        #expect(throws: LoaderError.self) {
            _ = try VOXLoader().parse(noSize)
        }
        var shape = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(0, to: &shape)
        shape.append(VOXLoaderTestsPrivateSupport.voxDictionary([]))
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &shape)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(5, to: &shape)
        shape.append(VOXLoaderTestsPrivateSupport.voxDictionary([]))
        let missingModel = VOXLoaderTestsPrivateSupport.makeVOXFile(chunks: [
            VOXLoaderTestsPrivateSupport.voxChunk("nSHP", shape)
        ])
        #expect(throws: LoaderError.self) {
            _ = try VOXLoader().parse(missingModel)
        }
    }
}
private enum VOXLoaderTestsPrivateSupport {
    static func appendVOXUInt32(_ value: UInt32, to data: inout Data) {
        data.append(UInt8(value & 0xff))
        data.append(UInt8((value >> 8) & 0xff))
        data.append(UInt8((value >> 16) & 0xff))
        data.append(UInt8((value >> 24) & 0xff))
    }

    static func voxString(_ value: String) -> Data {
        var data = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(UInt32(value.utf8.count), to: &data)
        data.append(contentsOf: value.utf8)
        return data
    }

    static func voxDictionary(_ pairs: [(String, String)]) -> Data {
        var data = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(UInt32(pairs.count), to: &data)
        for (key, value) in pairs {
            data.append(VOXLoaderTestsPrivateSupport.voxString(key))
            data.append(VOXLoaderTestsPrivateSupport.voxString(value))
        }
        return data
    }

    static func voxChunk(_ id: String, _ content: Data) -> Data {
        var data = Data(id.utf8)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(UInt32(content.count), to: &data)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(0, to: &data)
        data.append(content)
        return data
    }

    static func makeVOXFile(version: UInt32 = 150, chunks: [Data]) -> Data {
        var data = Data("VOX ".utf8)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(version, to: &data)
        for chunk in chunks {
            data.append(chunk)
        }
        return data
    }

    static func makeSimpleVOX(version: UInt32 = 150, withRGBA: Bool = false) -> Data {
        var size = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(2, to: &size)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &size)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &size)

        var xyzi = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &xyzi)
        xyzi.append(contentsOf: [0, 0, 0, withRGBA ? 1 : 2])

        let rgba: Data? =
            withRGBA
            ? {
                var data = Data()
                VOXLoaderTestsPrivateSupport.appendVOXUInt32(0xff00_00ff, to: &data)
                for _ in 1..<256 {
                    VOXLoaderTestsPrivateSupport.appendVOXUInt32(0, to: &data)
                }
                return data
            }() : nil

        var chunks = [
            VOXLoaderTestsPrivateSupport.voxChunk("SIZE", size), VOXLoaderTestsPrivateSupport.voxChunk("XYZI", xyzi),
        ]
        if let rgba {
            chunks.append(VOXLoaderTestsPrivateSupport.voxChunk("RGBA", rgba))
        }
        return VOXLoaderTestsPrivateSupport.makeVOXFile(version: version, chunks: chunks)
    }

    static func makeSceneVOX() -> Data {
        var size = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(2, to: &size)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &size)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &size)

        var xyzi = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &xyzi)
        xyzi.append(contentsOf: [0, 0, 0, 2])

        var transform = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(0, to: &transform)
        transform.append(VOXLoaderTestsPrivateSupport.voxDictionary([("_name", "Root")]))
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &transform)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(0xffff_ffff, to: &transform)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(0, to: &transform)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &transform)
        transform.append(VOXLoaderTestsPrivateSupport.voxDictionary([("_t", "1 2 3")]))

        var shape = Data()
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &shape)
        shape.append(VOXLoaderTestsPrivateSupport.voxDictionary([]))
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(1, to: &shape)
        VOXLoaderTestsPrivateSupport.appendVOXUInt32(0, to: &shape)
        shape.append(VOXLoaderTestsPrivateSupport.voxDictionary([]))

        return VOXLoaderTestsPrivateSupport.makeVOXFile(chunks: [
            VOXLoaderTestsPrivateSupport.voxChunk("SIZE", size),
            VOXLoaderTestsPrivateSupport.voxChunk("XYZI", xyzi),
            VOXLoaderTestsPrivateSupport.voxChunk("nTRN", transform),
            VOXLoaderTestsPrivateSupport.voxChunk("nSHP", shape),
        ])
    }
}
