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
@Suite("TDSLoader")
struct TDSLoaderTests {
    @Test("Instancing and defaults")
    func instancing() {
        let loader = TDSLoader()
        #expect(loader.debug == false)
        #expect(loader.priority == .auto)
        let base: Loader = loader
        #expect(base === loader)
    }

    @Test("parse mesh, materials, texture map, and groups")
    func parseMesh() throws {
        let directory = try TestSupportSupport.makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        _ = try TestSupportSupport.writeTestPNG(name: "checker.png", in: directory)
        let data = TDSLoaderTestsPrivateSupport.makeTDSFixture()

        let group = try TDSLoader().parse(data, directory.path + "/")
        #expect(group.children.count == 1)
        #expect(abs(group.scale.x - 1) < 0.0001)
        let mesh = try #require(group.children.first as? Mesh)
        #expect(mesh.name == "Cube")
        #expect(mesh.position.x == 0)
        #expect(mesh.position.y == 0)
        #expect(mesh.position.z == 0)
        #expect(mesh.scale.x == 1)

        let positions = try #require(mesh.geometry.getAttribute(.position, as: BufferAttribute.self))
        #expect(positions.count == 4)
        #expect(positions.array.toArray() == [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0])
        let uvs = try #require(mesh.geometry.getAttribute(.uv, as: BufferAttribute.self))
        #expect(uvs.count == 4)
        #expect(uvs.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 1])
        let normals = try #require(mesh.geometry.getAttribute(.normal, as: BufferAttribute.self))
        #expect(normals.count == 4)
        #expect(abs(normals.getX(0) - 0) < 0.001)
        #expect(abs(normals.getY(0) - 0) < 0.001)
        #expect(abs(normals.getZ(0) - 1) < 0.001)
        #expect(mesh.geometry.index?.array.toArray() == [0, 1, 2, 0, 2, 3])
        #expect(mesh.geometry.groups.count == 1)
        #expect(mesh.geometry.groups[0].start == 0)
        #expect(mesh.geometry.groups[0].count == 6)
        #expect(mesh.geometry.groups[0].materialIndex == 0)

        let material = try #require(mesh.material as? MeshPhongMaterial)
        #expect(material.name == "RedMat")
        #expect(abs(material.color.r - 1) < 0.0001)
        #expect(abs(material.color.g - 0) < 0.0001)
        #expect(abs(material.color.b - 0) < 0.0001)
        #expect(abs(material.specular.r - 0.5) < 0.0001)
        #expect(abs(material.specular.g - 0.5) < 0.0001)
        #expect(abs(material.specular.b - 0.25) < 0.0001)
        #expect(abs(material.shininess - 80) < 0.001)
        #expect(abs(material.opacity - 0.75) < 0.0001)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        let map = try #require(material.map)
        #expect(map.name == "checker.png")
        #expect(abs(map.offset.x - 0.1) < 0.0001)
        #expect(abs(map.offset.y - 0.2) < 0.0001)
        #expect(abs(map.`repeat`.x - 2) < 0.0001)
        #expect(abs(map.`repeat`.y - 3) < 0.0001)
    }

    @Test("material without texture map")
    func materialWithoutMap() throws {
        let data = TDSLoaderTestsPrivateSupport.makeTDSFixture(includeMap: false)
        let group = try TDSLoader().parse(data)
        let mesh = try #require(group.children.first as? Mesh)
        let material = try #require(mesh.material as? MeshPhongMaterial)
        #expect(material.map == nil)
        #expect(material.name == "RedMat")
    }

    @Test("invalid header and truncated data throw")
    func invalidData() {
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(Data())
        }
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(Data([0x11, 0x22, 0x33, 0x44, 0x55, 0x66]))
        }
        var badSize = Data()
        TestSupportSupport.appendLE16(&badSize, 0x4D4D)
        TestSupportSupport.appendLE32(&badSize, 1000)
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(badSize)
        }
        let fixture = TDSLoaderTestsPrivateSupport.makeTDSFixture()
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(fixture.dropLast(4))
        }
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try TestSupportSupport.makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try TestSupportSupport.writeTemporaryFile(
            name: "model.3ds",
            data: TDSLoaderTestsPrivateSupport.makeTDSFixture(includeMap: false),
            in: directory,
        )
        let group = try await TDSLoader().loadAsync(url.path)
        #expect(group.children.count == 1)
        #expect((group.children.first as? Mesh)?.name == "Cube")

        let untyped: Group = try await TDSLoader().loadAsync(url.path, nil)
        #expect(untyped.children.count == 1)

        let callbackGroup = try await TestSupportSupport.awaitLoaderCallback {
            (onLoad: @escaping (Group) -> Void, onError: @escaping (Error) -> Void) in
            TDSLoader().load(url.path, onLoad, nil, onError)
        }
        #expect(callbackGroup.children.count == 1)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try TestSupportSupport.makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try TestSupportSupport.writeTemporaryFile(
            name: "broken.3ds",
            data: Data("not 3ds".utf8),
            in: directory,
        )
        await #expect(throws: LoaderError.self) {
            _ = try await TDSLoader().loadAsync(url.path)
        }
    }
}
private enum TDSLoaderTestsPrivateSupport {
    static func tdsChunk(_ id: UInt16, _ payload: Data) -> Data {
        var chunk = Data()
        TestSupportSupport.appendLE16(&chunk, id)
        TestSupportSupport.appendLE32(&chunk, UInt32(payload.count + 6))
        chunk.append(payload)
        return chunk
    }

    static func tdsString(_ value: String) -> Data {
        var data = Data(value.utf8)
        data.append(0)
        return data
    }

    static func makeTDSFixture(includeMap: Bool = true) -> Data {
        var material = Data()
        material.append(
            TDSLoaderTestsPrivateSupport.tdsChunk(0xA000, TDSLoaderTestsPrivateSupport.tdsString("RedMat"))
        )
        material.append(
            TDSLoaderTestsPrivateSupport.tdsChunk(
                0xA020,
                {
                    var payload = Data()
                    TestSupportSupport.appendLE16(&payload, 0x0011)
                    TestSupportSupport.appendLE32(&payload, 9)
                    payload.append(contentsOf: [255, 0, 0])
                    return payload
                }(),
            )
        )
        material.append(
            TDSLoaderTestsPrivateSupport.tdsChunk(
                0xA030,
                {
                    var payload = Data()
                    TestSupportSupport.appendLE16(&payload, 0x0013)
                    TestSupportSupport.appendLE32(&payload, 18)
                    TestSupportSupport.appendLEFloat(&payload, 0.5)
                    TestSupportSupport.appendLEFloat(&payload, 0.5)
                    TestSupportSupport.appendLEFloat(&payload, 0.25)
                    return payload
                }(),
            )
        )
        material.append(
            TDSLoaderTestsPrivateSupport.tdsChunk(
                0xA040,
                TDSLoaderTestsPrivateSupport.tdsChunk(
                    0x0030,
                    {
                        var payload = Data()
                        TestSupportSupport.appendLE16(&payload, 80)
                        return payload
                    }(),
                ),
            )
        )
        material.append(
            TDSLoaderTestsPrivateSupport.tdsChunk(
                0xA050,
                TDSLoaderTestsPrivateSupport.tdsChunk(
                    0x0030,
                    {
                        var payload = Data()
                        TestSupportSupport.appendLE16(&payload, 25)
                        return payload
                    }(),
                ),
            )
        )
        material.append(TDSLoaderTestsPrivateSupport.tdsChunk(0xA081, Data()))
        if includeMap {
            var mapPayload = Data()
            mapPayload.append(
                TDSLoaderTestsPrivateSupport.tdsChunk(0xA300, TDSLoaderTestsPrivateSupport.tdsString("checker.png"))
            )
            var uOffset = Data()
            TestSupportSupport.appendLEFloat(&uOffset, 0.1)
            mapPayload.append(TDSLoaderTestsPrivateSupport.tdsChunk(0xA358, uOffset))
            var vOffset = Data()
            TestSupportSupport.appendLEFloat(&vOffset, 0.2)
            mapPayload.append(TDSLoaderTestsPrivateSupport.tdsChunk(0xA35A, vOffset))
            var uScale = Data()
            TestSupportSupport.appendLEFloat(&uScale, 2)
            mapPayload.append(TDSLoaderTestsPrivateSupport.tdsChunk(0xA354, uScale))
            var vScale = Data()
            TestSupportSupport.appendLEFloat(&vScale, 3)
            mapPayload.append(TDSLoaderTestsPrivateSupport.tdsChunk(0xA356, vScale))
            material.append(TDSLoaderTestsPrivateSupport.tdsChunk(0xA200, mapPayload))
        }
        let materialChunk = TDSLoaderTestsPrivateSupport.tdsChunk(0xAFFF, material)

        var points = Data()
        TestSupportSupport.appendLE16(&points, 4)
        for value: Float in [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0] {
            TestSupportSupport.appendLEFloat(&points, value)
        }
        var uvs = Data()
        TestSupportSupport.appendLE16(&uvs, 4)
        for value: Float in [0, 0, 1, 0, 1, 1, 0, 1] {
            TestSupportSupport.appendLEFloat(&uvs, value)
        }
        var faces = Data()
        TestSupportSupport.appendLE16(&faces, 2)
        for index: UInt16 in [0, 1, 2, 0, 0, 2, 3, 0] {
            TestSupportSupport.appendLE16(&faces, index)
        }
        var materialGroup = Data()
        materialGroup.append(TDSLoaderTestsPrivateSupport.tdsString("RedMat"))
        TestSupportSupport.appendLE16(&materialGroup, 2)
        TestSupportSupport.appendLE16(&materialGroup, 0)
        TestSupportSupport.appendLE16(&materialGroup, 1)
        faces.append(TDSLoaderTestsPrivateSupport.tdsChunk(0x4130, materialGroup))
        let faceChunk = TDSLoaderTestsPrivateSupport.tdsChunk(0x4120, faces)

        var matrix = Data()
        for value: Float in [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0] {
            TestSupportSupport.appendLEFloat(&matrix, value)
        }
        var triMesh = Data()
        triMesh.append(TDSLoaderTestsPrivateSupport.tdsChunk(0x4110, points))
        triMesh.append(TDSLoaderTestsPrivateSupport.tdsChunk(0x4140, uvs))
        triMesh.append(faceChunk)
        triMesh.append(TDSLoaderTestsPrivateSupport.tdsChunk(0x4160, matrix))
        var named = TDSLoaderTestsPrivateSupport.tdsString("Cube")
        named.append(TDSLoaderTestsPrivateSupport.tdsChunk(0x4100, triMesh))
        let objectChunk = TDSLoaderTestsPrivateSupport.tdsChunk(0x4000, named)

        var scalePayload = Data()
        TestSupportSupport.appendLEFloat(&scalePayload, 1)
        var meshData = Data()
        meshData.append(TDSLoaderTestsPrivateSupport.tdsChunk(0x0100, scalePayload))
        meshData.append(materialChunk)
        meshData.append(objectChunk)
        let mdataChunk = TDSLoaderTestsPrivateSupport.tdsChunk(0x3D3D, meshData)

        var mainPayload = Data()
        var version = Data()
        TestSupportSupport.appendLE32(&version, 3)
        mainPayload.append(TDSLoaderTestsPrivateSupport.tdsChunk(0x0002, version))
        mainPayload.append(mdataChunk)
        return TDSLoaderTestsPrivateSupport.tdsChunk(0x4D4D, mainPayload)
    }
}
