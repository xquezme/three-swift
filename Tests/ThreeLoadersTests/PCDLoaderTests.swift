import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

private let asciiPCDFixture = """
    # .PCD v0.7 - Point Cloud Data file format
    VERSION 0.7
    FIELDS x y z rgb intensity normal_x normal_y normal_z label
    SIZE 4 4 4 4 4 4 4 4 4
    TYPE F F F F F F F F I
    COUNT 1 1 1 1 1 1 1 1 1
    WIDTH 2
    HEIGHT 1
    VIEWPOINT 0 0 0 1 0 0 0
    POINTS 2
    DATA ascii
    0 0 0 1.0 0.5 0 1 0 7
    1 2 3 2.5 0.25 0 0 1 -3
    """

@MainActor
@Suite("PCDLoader")
struct PCDLoaderTests {
    @Test("Extending")
    func extending() {
        let object = PCDLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = PCDLoader()
        #expect(loader.priority == .auto)
        #expect(loader.path == "")
        #expect(loader.littleEndian == true)
    }

    @Test("parse ASCII point cloud")
    func parseASCII() throws {
        let points = try PCDLoader().parse(Data(asciiPCDFixture.utf8))
        let geometry = points.geometry
        let positions = geometry.getAttribute(.position, as: BufferAttribute.self)
        let normals = geometry.getAttribute(.normal, as: BufferAttribute.self)
        let colors = geometry.getAttribute(.color, as: BufferAttribute.self)
        let intensity = geometry.getAttribute("intensity", as: BufferAttribute.self)
        let labels = geometry.getAttribute("label", as: BufferAttribute.self)

        #expect(positions?.array.toArray() == [0, 0, 0, 1, 2, 3])
        #expect(normals?.array.toArray() == [0, 1, 0, 0, 0, 1])
        #expect(intensity?.array.toArray() == [0.5, 0.25])
        #expect(labels?.array.kind == .int32)
        #expect(labels?.array.toArray() == [7, -3])
        #expect(colors?.count == 2)

        var expected = Color()
        expected.setRGB(Float((Float(1.0).floatBitPattern >> 16) & 0xff) / 255, 0, 0, SRGBColorSpace)
        let values = colors?.array.toArray() ?? []
        #expect(abs(values[0] - expected.r) < 0.0001)
        #expect(abs(values[1] - expected.g) < 0.0001)
        #expect(geometry.boundingSphere != nil)

        let material = points.material as? PointsMaterial
        #expect(material?.size == 0.005)
        #expect(material?.vertexColors == true)
    }

    @Test("parse binary point cloud")
    func parseBinary() throws {
        let points = try PCDLoader().parse(PCDLoaderTestsPrivateSupport.makeBinaryPCDFixture())
        let geometry = points.geometry
        let positions = geometry.getAttribute(.position, as: BufferAttribute.self)
        let colors = geometry.getAttribute(.color, as: BufferAttribute.self)
        let intensity = geometry.getAttribute("intensity", as: BufferAttribute.self)
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 2, 3])
        #expect(colors?.count == 2)
        #expect(intensity?.array.toArray() == [0.5, 0.25])
        #expect(geometry.getAttribute(.normal) == nil)
        #expect(geometry.getAttribute("label") == nil)
    }

    @Test("parse binary compressed point cloud")
    func parseBinaryCompressed() throws {
        let points = try PCDLoader().parse(PCDLoaderTestsPrivateSupport.makeCompressedPCDFixture())
        let geometry = points.geometry
        let positions = geometry.getAttribute(.position, as: BufferAttribute.self)
        let colors = geometry.getAttribute(.color, as: BufferAttribute.self)
        let intensity = geometry.getAttribute("intensity", as: BufferAttribute.self)
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 2, 3])
        #expect(colors?.count == 2)
        #expect(intensity?.array.toArray() == [0.5, 0.25])
    }

    @Test("base entry point")
    func baseEntryPoint() throws {
        let result: Points? = PCDLoader().parse(Data(asciiPCDFixture.utf8) as Any, as: Points.self)
        #expect(result?.geometry.getAttribute(.position)?.count == 2)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try TestSupportSupport.makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try TestSupportSupport.writeTemporaryFile(
            name: "cloud.pcd",
            data: Data(asciiPCDFixture.utf8),
            in: directory,
        )

        let loader = PCDLoader()
        let points: Points = try await loader.loadAsync(url.path)
        #expect(points.geometry.getAttribute(.position)?.count == 2)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try PCDLoader().parse(Data([1, 2, 3]))
        }
        let missingFields = "VERSION 0.7\nSIZE 4\nTYPE F\nPOINTS 1\nDATA ascii\n1 2 3\n"
        #expect(throws: LoaderError.self) {
            _ = try PCDLoader().parse(Data(missingFields.utf8))
        }
        let mismatched = "VERSION 0.7\nFIELDS x y z\nSIZE 4 4\nTYPE F F F\nPOINTS 1\nDATA ascii\n1 2 3\n"
        #expect(throws: LoaderError.self) {
            _ = try PCDLoader().parse(Data(mismatched.utf8))
        }
        let badType = "VERSION 0.7\nFIELDS x y z\nSIZE 4 4 4\nTYPE F F Q\nPOINTS 1\nDATA ascii\n1 2 3\n"
        #expect(throws: LoaderError.self) {
            _ = try PCDLoader().parse(Data(badType.utf8))
        }
        let truncated = PCDLoaderTestsPrivateSupport.makeBinaryPCDFixture().dropLast(10)
        #expect(throws: LoaderError.self) {
            _ = try PCDLoader().parse(Data(truncated))
        }
        let badRow = "VERSION 0.7\nFIELDS x y z\nSIZE 4 4 4\nTYPE F F F\nPOINTS 1\nDATA ascii\n1 2\n"
        #expect(throws: LoaderError.self) {
            _ = try PCDLoader().parse(Data(badRow.utf8))
        }
        let unsupportedData = "FIELDS x y z\nSIZE 4 4 4\nTYPE F F F\nPOINTS 1\nDATA compressed\n"
        #expect(throws: LoaderError.self) {
            _ = try PCDLoader().parse(Data(unsupportedData.utf8))
        }
    }
}
private enum PCDLoaderTestsPrivateSupport {
    static func appendPCDUInt32LE(_ value: UInt32, to data: inout Data) {
        data.append(UInt8(value & 0xff))
        data.append(UInt8((value >> 8) & 0xff))
        data.append(UInt8((value >> 16) & 0xff))
        data.append(UInt8((value >> 24) & 0xff))
    }

    static func appendPCDFloatLE(_ value: Float, to data: inout Data) {
        PCDLoaderTestsPrivateSupport.appendPCDUInt32LE(value.floatBitPattern, to: &data)
    }

    static func makeBinaryPCDFixture() -> Data {
        let header = """
            VERSION 0.7
            FIELDS x y z rgb intensity
            SIZE 4 4 4 4 4
            TYPE F F F F F
            COUNT 1 1 1 1 1
            WIDTH 2
            HEIGHT 1
            POINTS 2
            DATA binary
            """
        var data = Data((header + "\n").utf8)
        let rows: [[Float]] = [
            [0, 0, 0, 1.0, 0.5],
            [1, 2, 3, 2.5, 0.25],
        ]
        for row in rows {
            for value in row {
                PCDLoaderTestsPrivateSupport.appendPCDFloatLE(value, to: &data)
            }
        }
        return data
    }

    static func makeCompressedPCDFixture() -> Data {
        let header = """
            VERSION 0.7
            FIELDS x y z rgb intensity
            SIZE 4 4 4 4 4
            TYPE F F F F F
            COUNT 1 1 1 1 1
            WIDTH 2
            HEIGHT 1
            POINTS 2
            DATA binary_compressed
            """
        var data = Data((header + "\n").utf8)
        let columns: [[Float]] = [
            [0, 1],
            [0, 2],
            [0, 3],
            [1.0, 2.5],
            [0.5, 0.25],
        ]
        var uncompressed: [UInt8] = []
        for column in columns {
            for value in column {
                var bytes = Data()
                PCDLoaderTestsPrivateSupport.appendPCDFloatLE(value, to: &bytes)
                uncompressed.append(contentsOf: bytes)
            }
        }
        var compressed: [UInt8] = []
        var position = 0
        while position < uncompressed.count {
            let count = min(32, uncompressed.count - position)
            compressed.append(UInt8(count - 1))
            compressed.append(contentsOf: uncompressed[position..<(position + count)])
            position += count
        }
        PCDLoaderTestsPrivateSupport.appendPCDUInt32LE(UInt32(compressed.count), to: &data)
        PCDLoaderTestsPrivateSupport.appendPCDUInt32LE(UInt32(uncompressed.count), to: &data)
        data.append(contentsOf: compressed)
        return data
    }
}
