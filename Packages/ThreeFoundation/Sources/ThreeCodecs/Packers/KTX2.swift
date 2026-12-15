import Foundation

/// Header fields of a KTX2 texture container.
public struct KTX2Header: Sendable, Equatable {
    /// Vulkan format identifier stored in the header.
    public let vkFormat: UInt32
    /// Size in bytes of a single texel block for the format.
    public let typeSize: UInt32
    /// Texture width in pixels.
    public let pixelWidth: UInt32
    /// Texture height in pixels, or zero for one-dimensional textures.
    public let pixelHeight: UInt32
    /// Texture depth in pixels, or zero for one- and two-dimensional textures.
    public let pixelDepth: UInt32
    /// Number of array layers, or zero for non-array textures.
    public let layerCount: UInt32
    /// Number of faces per layer, such as six for cube maps.
    public let faceCount: UInt32
    /// Number of mip levels described by the level index.
    public let levelCount: UInt32
    /// Supercompression scheme applied to level data.
    public let supercompressionScheme: UInt32
    /// Byte offset from the start of the file to the data format descriptor.
    public let dfdByteOffset: UInt32
    /// Length in bytes of the data format descriptor.
    public let dfdByteLength: UInt32
    /// Byte offset from the start of the file to the key/value data.
    public let kvdByteOffset: UInt32
    /// Length in bytes of the key/value data.
    public let kvdByteLength: UInt32
    /// Byte offset from the start of the file to supercompression global data.
    public let sgdByteOffset: UInt64
    /// Length in bytes of the supercompression global data.
    public let sgdByteLength: UInt64
}

/// Errors thrown while parsing a KTX2 container.
public enum KTX2Error: Error, Equatable, Sendable {
    /// The 12-byte KTX2 identifier does not match the specification.
    case invalidIdentifier
    /// The input ended before the identifier and 80-byte header were complete.
    case truncatedHeader
    /// The header contains a value that cannot describe a valid container.
    case invalidHeader
    /// The input ended before the level index table was complete.
    case truncatedLevelIndex
    /// A level index entry points outside the file or overlaps the container preamble.
    case levelOutOfBounds(Int)
    /// A data format descriptor, key/value, or supercompression section lies outside the file.
    case sectionOutOfBounds
}

/// Parsed KTX2 texture container.
public struct KTX2File: Sendable {
    /// Parsed 80-byte KTX2 header.
    public let header: KTX2Header
    /// Level data slices in mip order, each copied from the bytes described by the level index.
    public let levels: [Data]
    /// Raw key/value data bytes described by the header.
    public let keyValueData: Data

    private static let identifier: [UInt8] = [
        0xAB, 0x4B, 0x54, 0x58, 0x20, 0x32, 0x30, 0xBB, 0x0D, 0x0A, 0x1A, 0x0A,
    ]

    /// Parses a KTX2 container from `data`.
    ///
    /// Validates the identifier, reads the header, checks the level index and
    /// data sections against the input bounds, and copies each level's bytes.
    /// Throws `KTX2Error` when the identifier is wrong, the header or level
    /// index is truncated, the header is invalid, or a section or level lies
    /// outside the input.
    public init(data: Data) throws {
        let bytes = [UInt8](data)
        let count = bytes.count
        guard count >= 12 else { throw KTX2Error.truncatedHeader }
        guard Array(bytes[0..<12]) == KTX2File.identifier else {
            throw KTX2Error.invalidIdentifier
        }
        guard count >= 80 else { throw KTX2Error.truncatedHeader }

        let header = KTX2Header(
            vkFormat: (bytes).ktxUInt32(12),
            typeSize: (bytes).ktxUInt32(16),
            pixelWidth: (bytes).ktxUInt32(20),
            pixelHeight: (bytes).ktxUInt32(24),
            pixelDepth: (bytes).ktxUInt32(28),
            layerCount: (bytes).ktxUInt32(32),
            faceCount: (bytes).ktxUInt32(36),
            levelCount: (bytes).ktxUInt32(40),
            supercompressionScheme: (bytes).ktxUInt32(44),
            dfdByteOffset: (bytes).ktxUInt32(48),
            dfdByteLength: (bytes).ktxUInt32(52),
            kvdByteOffset: (bytes).ktxUInt32(56),
            kvdByteLength: (bytes).ktxUInt32(60),
            sgdByteOffset: (bytes).ktxUInt64(64),
            sgdByteLength: (bytes).ktxUInt64(72),
        )
        guard header.levelCount > 0 else { throw KTX2Error.invalidHeader }

        let tableLength = UInt64(header.levelCount) * 24
        guard tableLength <= UInt64(count - 80) else {
            throw KTX2Error.truncatedLevelIndex
        }
        let levelIndexEnd = 80 + Int(tableLength)

        try KTX2File.validateSection(
            offset: UInt64(header.dfdByteOffset),
            length: UInt64(header.dfdByteLength),
            minimumOffset: levelIndexEnd,
            fileLength: count,
        )
        try KTX2File.validateSection(
            offset: UInt64(header.kvdByteOffset),
            length: UInt64(header.kvdByteLength),
            minimumOffset: levelIndexEnd,
            fileLength: count,
        )
        try KTX2File.validateSection(
            offset: header.sgdByteOffset,
            length: header.sgdByteLength,
            minimumOffset: levelIndexEnd,
            fileLength: count,
        )

        let totalLength = UInt64(count)
        var levels: [Data] = []
        levels.reserveCapacity(Int(header.levelCount))
        for index in 0..<Int(header.levelCount) {
            let entry = 80 + index * 24
            let byteOffset = (bytes).ktxUInt64(entry)
            let byteLength = (bytes).ktxUInt64(entry + 8)
            _ = (bytes).ktxUInt64(entry + 16)
            guard byteOffset <= totalLength, byteLength <= totalLength - byteOffset else {
                throw KTX2Error.levelOutOfBounds(index)
            }
            guard byteOffset >= UInt64(levelIndexEnd) else {
                throw KTX2Error.levelOutOfBounds(index)
            }
            let start = Int(byteOffset)
            let end = start + Int(byteLength)
            levels.append(Data(bytes[start..<end]))
        }

        let kvdStart = Int(header.kvdByteOffset)
        let kvdEnd = kvdStart + Int(header.kvdByteLength)
        let keyValueData = Data(bytes[kvdStart..<kvdEnd])

        self.header = header
        self.levels = levels
        self.keyValueData = keyValueData
    }

    private static func validateSection(
        offset: UInt64,
        length: UInt64,
        minimumOffset: Int,
        fileLength: Int,
    ) throws {
        let totalLength = UInt64(fileLength)
        guard offset <= totalLength, length <= totalLength - offset else {
            throw KTX2Error.sectionOutOfBounds
        }
        if length > 0, offset < UInt64(minimumOffset) {
            throw KTX2Error.sectionOutOfBounds
        }
    }
}

extension Array where Element == UInt8 {
    fileprivate func ktxUInt32(_ offset: Int) -> UInt32 {
        UInt32(self[offset])
            | UInt32(self[offset + 1]) << 8
            | UInt32(self[offset + 2]) << 16
            | UInt32(self[offset + 3]) << 24
    }
}

extension Array where Element == UInt8 {
    fileprivate func ktxUInt64(_ offset: Int) -> UInt64 {
        var value: UInt64 = 0
        for index in 0..<8 {
            value |= UInt64(self[offset + index]) << UInt64(index * 8)
        }
        return value
    }
}
