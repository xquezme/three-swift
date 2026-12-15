import CoreGraphics
import Foundation
import ImageIO
import Testing
import ThreeCodecs
import ThreeCore
import ThreeExporters
import ThreeMath
import ThreeTextures

@MainActor
@Suite("EXRExporter")
struct EXRExporterTests {
    private func floatTexture(_ values: [Float], width: Int, height: Int, type: TextureDataType = FloatType) -> DataTexture {
        if type == .float {
            return DataTexture(
                TypedArray(values, kind: .float32),
                width,
                height,
                RGBAFormat,
                FloatType
            )
        }
        let halves = values.map { DataUtils.toHalfFloat($0) }
        return DataTexture(
            TypedArray.uint16(halves),
            width,
            height,
            RGBAFormat,
            HalfFloatType
        )
    }

    private func readUInt16(_ bytes: [UInt8], _ offset: Int) -> UInt16 {
        UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
    }

    private func readUInt32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | UInt32(bytes[offset + 1]) << 8
            | UInt32(bytes[offset + 2]) << 16
            | UInt32(bytes[offset + 3]) << 24
    }

    private func readUInt64(_ bytes: [UInt8], _ offset: Int) -> UInt64 {
        var value: UInt64 = 0
        for index in 0..<8 {
            value |= UInt64(bytes[offset + index]) << UInt64(index * 8)
        }
        return value
    }

    private func appendUInt16(_ bytes: inout [UInt8], _ value: UInt16) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
    }

    private func readHalf(_ bytes: [UInt8], _ offset: Int) -> Float {
        DataUtils.fromHalfFloat(readUInt16(bytes, offset))
    }

    private func readFloat(_ bytes: [UInt8], _ offset: Int) -> Float {
        Float(bitPattern: readUInt32(bytes, offset))
    }

    private func undoReorderAndPredict(_ input: [UInt8]) -> [UInt8] {
        var reordered = input
        if reordered.count > 1 {
            var previous = reordered[0]
            for index in 1..<reordered.count {
                let predicted = Int(reordered[index])
                let current = UInt8(truncatingIfNeeded: predicted - 128 + Int(previous))
                reordered[index] = current
                previous = current
            }
        }
        let half = (reordered.count + 1) / 2
        var output = [UInt8](repeating: 0, count: reordered.count)
        for index in 0..<reordered.count {
            output[index] = index % 2 == 0 ? reordered[index / 2] : reordered[half + index / 2]
        }
        return output
    }

    private func decodeRLE(_ input: [UInt8]) throws -> [UInt8] {
        var output: [UInt8] = []
        var index = 0
        while index < input.count {
            let count = Int(Int8(bitPattern: input[index]))
            index += 1
            if count >= 0 {
                guard index < input.count else {
                    throw EXRExportError.invalidImageData
                }
                let value = input[index]
                index += 1
                output.append(contentsOf: [UInt8](repeating: value, count: count + 1))
            } else {
                let literals = -count
                guard index + literals <= input.count else {
                    throw EXRExportError.invalidImageData
                }
                output.append(contentsOf: input[index..<(index + literals)])
                index += literals
            }
        }
        return output
    }

    private func decodeEXR(
        _ data: Data,
        width: Int,
        height: Int,
        compression: EXRCompression,
        outputType: TextureDataType
    ) throws -> [Float] {
        let bytes = [UInt8](data)
        #expect(readUInt32(bytes, 0) == 20_000_630)
        #expect(readUInt32(bytes, 4) == 2)
        #expect(bytes[36] == UInt8(compression.rawValue))
        let dataSize = outputType == .float ? 4 : 2
        let headerSize = 331
        let blockLines: Int
        switch compression {
        case .zip: blockLines = 16
        case .piz: blockLines = 32
        default: blockLines = 1
        }
        let numBlocks = (height + blockLines - 1) / blockLines
        let rowBytes = width * 4 * dataSize
        var output = [Float](repeating: 0, count: width * height * 4)

        for block in 0..<numBlocks {
            let chunkOffset = Int(readUInt64(bytes, headerSize + block * 8))
            let y = Int(readUInt32(bytes, chunkOffset))
            let size = Int(readUInt32(bytes, chunkOffset + 4))
            let payload = Array(bytes[(chunkOffset + 8)..<(chunkOffset + 8 + size)])
            let rows = min(blockLines, height - y)
            let rawLength = rows * rowBytes
            let scanlines: [UInt8]
            if size == rawLength {
                scanlines = payload
            } else {
                switch compression {
                case .none:
                    scanlines = payload
                case .rle:
                    scanlines = undoReorderAndPredict(try decodeRLE(payload))
                case .zips, .zip:
                    let inflated = [UInt8](try Inflate.decompress(Data(payload), format: .zlib))
                    scanlines = undoReorderAndPredict(inflated)
                case .piz:
                    scanlines = payload
                }
            }
            #expect(scanlines.count == rawLength)
            let channelStride = width * dataSize
            for row in 0..<rows {
                let base = row * rowBytes
                let outputRow = height - 1 - (y + row)
                for x in 0..<width {
                    let target = (outputRow * width + x) * 4
                    let a = sample(scanlines, base + x * dataSize, outputType)
                    let b = sample(scanlines, base + channelStride + x * dataSize, outputType)
                    let g = sample(scanlines, base + 2 * channelStride + x * dataSize, outputType)
                    let r = sample(scanlines, base + 3 * channelStride + x * dataSize, outputType)
                    output[target] = r
                    output[target + 1] = g
                    output[target + 2] = b
                    output[target + 3] = a
                }
            }
        }
        return output
    }

    private func sample(_ bytes: [UInt8], _ offset: Int, _ type: TextureDataType) -> Float {
        type == .float ? readFloat(bytes, offset) : readHalf(bytes, offset)
    }

    @Test("uncompressed FLOAT layout, header, offsets, channel order, and flipY")
    func floatUncompressed() async throws {
        let values: [Float] = [
            0.25, 0.5, 0.75, 1.0, 1.5, -2.0, 3.25, 0.5,
            4, 5, 6, 7, -0.125, 0.0625, 8, 0.25,
        ]
        let texture = floatTexture(values, width: 2, height: 2)
        let data = try await EXRExporter().parse(
            texture,
            EXRExporter.Options(type: FloatType, compression: NO_COMPRESSION)
        )
        let bytes = [UInt8](data)
        let headerSize = 331
        let tableSize = 2 * 8
        let chunkSize = 8 + 32
        #expect(bytes.count == headerSize + tableSize + 2 * chunkSize)
        #expect(bytes[36] == 0)
        let firstOffset = headerSize + tableSize
        let secondOffset = firstOffset + chunkSize
        #expect(readUInt64(bytes, 331) == UInt64(firstOffset))
        #expect(readUInt64(bytes, 339) == UInt64(secondOffset))
        #expect(readUInt32(bytes, 347) == 0)
        #expect(readUInt32(bytes, 351) == 32)
        #expect(readUInt32(bytes, 387) == 1)
        #expect(readUInt32(bytes, 391) == 32)
        #expect(readFloat(bytes, 355) == 7)
        #expect(readFloat(bytes, 355 + 4) == 0.25)
        #expect(readFloat(bytes, 355 + 8) == 6)
        #expect(readFloat(bytes, 355 + 12) == 8)
        #expect(readFloat(bytes, 355 + 16) == 5)
        #expect(readFloat(bytes, 355 + 20) == 0.0625)
        #expect(readFloat(bytes, 355 + 24) == 4)
        #expect(readFloat(bytes, 355 + 28) == -0.125)
        let decoded = try decodeEXR(
            data,
            width: 2,
            height: 2,
            compression: .none,
            outputType: .float
        )
        #expect(decoded == values)
    }

    @Test("uncompressed HALF output and half input")
    func halfOutputAndInput() async throws {
        let values: [Float] = [
            0.5, -2, 0.25, 1, 2.5, 0.125, -0.5, 0.75,
            1.5, 3, -1, 0.5, 0.25, 0.5, 1, 2,
        ]
        let floatInput = floatTexture(values, width: 2, height: 2)
        let floatData = try await EXRExporter().parse(
            floatInput,
            EXRExporter.Options(type: HalfFloatType, compression: NO_COMPRESSION)
        )
        let floatBytes = [UInt8](floatData)
        let expectedLength = 331 + 2 * 8 + 2 * (8 + 16)
        #expect(floatBytes.count == expectedLength)
        #expect(readUInt16(floatBytes, 347 + 8) == DataUtils.toHalfFloat(0.5))
        let floatDecoded = try decodeEXR(
            floatData,
            width: 2,
            height: 2,
            compression: .none,
            outputType: .halfFloat
        )
        for (lhs, rhs) in zip(floatDecoded, values) {
            let difference = abs(lhs - rhs)
            #expect(difference < 0.001)
        }

        let halfInput = floatTexture(values, width: 2, height: 2, type: HalfFloatType)
        let halfData = try await EXRExporter().parse(
            halfInput,
            EXRExporter.Options(type: HalfFloatType, compression: NO_COMPRESSION)
        )
        let halfDecoded = try decodeEXR(
            halfData,
            width: 2,
            height: 2,
            compression: .none,
            outputType: .halfFloat
        )
        for (lhs, rhs) in zip(halfDecoded, values) {
            let difference = abs(lhs - rhs)
            #expect(difference < 0.001)
        }
    }

    @Test("default options use ZIP compression and half output")
    func defaultOptions() async throws {
        let values: [Float] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
        let texture = floatTexture(values, width: 2, height: 2)
        let data = try await EXRExporter().parse(texture)
        let bytes = [UInt8](data)
        #expect(bytes[36] == 3)
        let decoded = try decodeEXR(data, width: 2, height: 2, compression: .zip, outputType: .halfFloat)
        for (lhs, rhs) in zip(decoded, values) {
            let difference = abs(lhs - rhs)
            #expect(difference < 0.01)
        }
    }

    @Test("RLE, ZIPS, and ZIP round trip gradients and noise")
    func compressionRoundTrips() async throws {
        let compressions: [EXRCompression] = [.none, .rle, .zips, .zip]
        let sizes = [(5, 16), (5, 17), (33, 70)]
        for (width, height) in sizes {
            for noisy in [false, true] {
                let count = width * height * 4
                var values = [Float](repeating: 0, count: count)
                for index in 0..<count {
                    if noisy {
                        values[index] = Float((index * 7919) % 1000) / 250
                    } else {
                        values[index] = Float(index / (width * 4)) / 8
                    }
                }
                let texture = floatTexture(values, width: width, height: height)
                for compression in compressions {
                    for outputType in [TextureDataType.float, .halfFloat] {
                        let data = try await EXRExporter().parse(
                            texture,
                            EXRExporter.Options(type: outputType, compression: compression)
                        )
                        let decoded = try decodeEXR(
                            data,
                            width: width,
                            height: height,
                            compression: compression,
                            outputType: outputType
                        )
                        for (lhs, rhs) in zip(decoded, values) {
                            if outputType == .float {
                                #expect(lhs == rhs)
                            } else {
                                let difference = abs(lhs - rhs)
                                let tolerance = Swift.max(Float(0.01), abs(rhs) * Float(0.001))
                                #expect(difference <= tolerance)
                            }
                        }
                    }
                }
                if !noisy {
                    let uncompressed = try await EXRExporter().parse(
                        texture,
                        EXRExporter.Options(type: FloatType, compression: NO_COMPRESSION)
                    )
                    let compressed = try await EXRExporter().parse(
                        texture,
                        EXRExporter.Options(type: FloatType, compression: ZIP_COMPRESSION)
                    )
                    #expect(compressed.count < uncompressed.count)
                }
            }
        }
    }

    @Test("exported scanline EXR files decode with ImageIO")
    func imageIODecode() async throws {
        let width = 4
        let height = 3
        var values = [Float](repeating: 0, count: width * height * 4)
        for index in 0..<values.count {
            values[index] = Float(index) / 32
        }
        let texture = floatTexture(values, width: width, height: height)
        for compression in [EXRCompression.none, .rle, .zips, .zip] {
            for outputType in [TextureDataType.halfFloat, .float] {
                let data = try await EXRExporter().parse(
                    texture,
                    EXRExporter.Options(type: outputType, compression: compression)
                )
                let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
                let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
                #expect(image.width == width)
                #expect(image.height == height)
            }
        }
    }

    @Test("options, constants, and typed errors")
    func optionsAndErrors() async throws {
        #expect(NO_COMPRESSION == .none)
        #expect(RLE_COMPRESSION == .rle)
        #expect(ZIPS_COMPRESSION == .zips)
        #expect(ZIP_COMPRESSION == .zip)
        #expect(PIZ_COMPRESSION == .piz)
        #expect(EXRCompression.none.rawValue == 0)
        #expect(EXRCompression.piz.rawValue == 4)

        let values: [Float] = [1, 2, 3, 4]
        let texture = floatTexture(values, width: 1, height: 1)
        await #expect(throws: EXRExportError.unsupportedCompression(.piz)) {
            _ = try await EXRExporter().parse(
                texture,
                EXRExporter.Options(compression: PIZ_COMPRESSION)
            )
        }
        await #expect(throws: EXRExportError.unsupportedOutputType) {
            _ = try await EXRExporter().parse(
                texture,
                EXRExporter.Options(type: UnsignedByteType)
            )
        }

        let notDataTexture = Texture()
        await #expect(throws: EXRExportError.unsupportedInput) {
            _ = try await EXRExporter().parse(notDataTexture)
        }

        let wrongFormat = DataTexture(
            TypedArray(values, kind: .float32),
            1,
            1,
            RGFormat,
            FloatType
        )
        await #expect(throws: EXRExportError.unsupportedTextureFormat) {
            _ = try await EXRExporter().parse(wrongFormat)
        }

        let wrongType = DataTexture(
            TypedArray.uint8([0, 0, 0, 0]),
            1,
            1,
            RGBAFormat,
            UnsignedByteType
        )
        await #expect(throws: EXRExportError.unsupportedTextureType) {
            _ = try await EXRExporter().parse(wrongType)
        }

        let floatWithHalfArray = DataTexture(
            TypedArray.uint16([0, 0, 0, 0]),
            1,
            1,
            RGBAFormat,
            FloatType
        )
        await #expect(throws: EXRExportError.dataTypeMismatch) {
            _ = try await EXRExporter().parse(floatWithHalfArray)
        }

        let halfWithFloatArray = DataTexture(
            TypedArray(values, kind: .float32),
            1,
            1,
            RGBAFormat,
            HalfFloatType
        )
        await #expect(throws: EXRExportError.dataTypeMismatch) {
            _ = try await EXRExporter().parse(halfWithFloatArray)
        }

        let emptyArray = DataTexture(
            TypedArray([Float](), kind: .float32),
            1,
            1,
            RGBAFormat,
            FloatType
        )
        await #expect(throws: EXRExportError.invalidImageData) {
            _ = try await EXRExporter().parse(emptyArray)
        }

        let zeroWidth = DataTexture(
            TypedArray([Float](), kind: .float32),
            0,
            1,
            RGBAFormat,
            FloatType
        )
        await #expect(throws: EXRExportError.invalidDimensions) {
            _ = try await EXRExporter().parse(zeroWidth)
        }

        let dataBacked = DataTexture(
            data: Data([0, 0, 0, 0]),
            width: 1,
            height: 1,
            format: RGBAFormat,
            type: FloatType
        )
        await #expect(throws: EXRExportError.invalidImageData) {
            _ = try await EXRExporter().parse(dataBacked)
        }

        let labelled = try await EXRExporter().parseAsync(
            texture: texture,
            options: EXRExporter.Options(type: FloatType, compression: ZIPS_COMPRESSION)
        )
        #expect([UInt8](labelled)[36] == 2)
    }
}
