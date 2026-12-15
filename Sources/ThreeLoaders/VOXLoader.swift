import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A MagicaVoxel model chunk.
public struct VOXChunk: Sendable, Equatable {
    /// The voxel grid dimensions.
    public struct Size: Sendable, Equatable {
        public var x: Int
        public var y: Int
        public var z: Int

        public init(x: Int = 0, y: Int = 0, z: Int = 0) {
            self.x = x
            self.y = y
            self.z = z
        }
    }

    /// The 256-entry color palette applied to the chunk.
    public var palette: [UInt32]
    /// The chunk dimensions.
    public var size: Size
    /// Raw voxel records grouped as `x`, `y`, `z`, color index bytes.
    public var data: [UInt8]

    public init(
        palette: [UInt32] = VOXChunk.defaultPalette,
        size: Size = Size(),
        data: [UInt8] = []
    ) {
        self.palette = palette
        self.size = size
        self.data = data
    }

    /// The default 256-entry MagicaVoxel palette.
    public static let defaultPalette: [UInt32] = [
        0x00000000, 0xffffffff, 0xffccffff, 0xff99ffff, 0xff66ffff, 0xff33ffff, 0xff00ffff, 0xffffccff,
        0xffccccff, 0xff99ccff, 0xff66ccff, 0xff33ccff, 0xff00ccff, 0xffff99ff, 0xffcc99ff, 0xff9999ff,
        0xff6699ff, 0xff3399ff, 0xff0099ff, 0xffff66ff, 0xffcc66ff, 0xff9966ff, 0xff6666ff, 0xff3366ff,
        0xff0066ff, 0xffff33ff, 0xffcc33ff, 0xff9933ff, 0xff6633ff, 0xff3333ff, 0xff0033ff, 0xffff00ff,
        0xffcc00ff, 0xff9900ff, 0xff6600ff, 0xff3300ff, 0xff0000ff, 0xffffffcc, 0xffccffcc, 0xff99ffcc,
        0xff66ffcc, 0xff33ffcc, 0xff00ffcc, 0xffffcccc, 0xffcccccc, 0xff99cccc, 0xff66cccc, 0xff33cccc,
        0xff00cccc, 0xffff99cc, 0xffcc99cc, 0xff9999cc, 0xff6699cc, 0xff3399cc, 0xff0099cc, 0xffff66cc,
        0xffcc66cc, 0xff9966cc, 0xff6666cc, 0xff3366cc, 0xff0066cc, 0xffff33cc, 0xffcc33cc, 0xff9933cc,
        0xff6633cc, 0xff3333cc, 0xff0033cc, 0xffff00cc, 0xffcc00cc, 0xff9900cc, 0xff6600cc, 0xff3300cc,
        0xff0000cc, 0xffffff99, 0xffccff99, 0xff99ff99, 0xff66ff99, 0xff33ff99, 0xff00ff99, 0xffffcc99,
        0xffcccc99, 0xff99cc99, 0xff66cc99, 0xff33cc99, 0xff00cc99, 0xffff9999, 0xffcc9999, 0xff999999,
        0xff669999, 0xff339999, 0xff009999, 0xffff6699, 0xffcc6699, 0xff996699, 0xff666699, 0xff336699,
        0xff006699, 0xffff3399, 0xffcc3399, 0xff993399, 0xff663399, 0xff333399, 0xff003399, 0xffff0099,
        0xffcc0099, 0xff990099, 0xff660099, 0xff330099, 0xff000099, 0xffffff66, 0xffccff66, 0xff99ff66,
        0xff66ff66, 0xff33ff66, 0xff00ff66, 0xffffcc66, 0xffcccc66, 0xff99cc66, 0xff66cc66, 0xff33cc66,
        0xff00cc66, 0xffff9966, 0xffcc9966, 0xff999966, 0xff669966, 0xff339966, 0xff009966, 0xffff6666,
        0xffcc6666, 0xff996666, 0xff666666, 0xff336666, 0xff006666, 0xffff3366, 0xffcc3366, 0xff993366,
        0xff663366, 0xff333366, 0xff003366, 0xffff0066, 0xffcc0066, 0xff990066, 0xff660066, 0xff330066,
        0xff000066, 0xffffff33, 0xffccff33, 0xff99ff33, 0xff66ff33, 0xff33ff33, 0xff00ff33, 0xffffcc33,
        0xffcccc33, 0xff99cc33, 0xff66cc33, 0xff33cc33, 0xff00cc33, 0xffff9933, 0xffcc9933, 0xff999933,
        0xff669933, 0xff339933, 0xff009933, 0xffff6633, 0xffcc6633, 0xff996633, 0xff666633, 0xff336633,
        0xff006633, 0xffff3333, 0xffcc3333, 0xff993333, 0xff663333, 0xff333333, 0xff003333, 0xffff0033,
        0xffcc0033, 0xff990033, 0xff660033, 0xff330033, 0xff000033, 0xffffff00, 0xffccff00, 0xff99ff00,
        0xff66ff00, 0xff33ff00, 0xff00ff00, 0xffffcc00, 0xffcccc00, 0xff99cc00, 0xff66cc00, 0xff33cc00,
        0xff00cc00, 0xffff9900, 0xffcc9900, 0xff999900, 0xff669900, 0xff339900, 0xff009900, 0xffff6600,
        0xffcc6600, 0xff996600, 0xff666600, 0xff336600, 0xff006600, 0xffff3300, 0xffcc3300, 0xff993300,
        0xff663300, 0xff333300, 0xff003300, 0xffff0000, 0xffcc0000, 0xff990000, 0xff660000, 0xff330000,
        0xff0000ee, 0xff0000dd, 0xff0000bb, 0xff0000aa, 0xff000088, 0xff000077, 0xff000055, 0xff000044,
        0xff000022, 0xff000011, 0xff00ee00, 0xff00dd00, 0xff00bb00, 0xff00aa00, 0xff008800, 0xff007700,
        0xff005500, 0xff004400, 0xff002200, 0xff001100, 0xffee0000, 0xffdd0000, 0xffbb0000, 0xffaa0000,
        0xff880000, 0xff770000, 0xff550000, 0xff440000, 0xff220000, 0xff110000, 0xffeeeeee, 0xffdddddd,
        0xffbbbbbb, 0xffaaaaaa, 0xff888888, 0xff777777, 0xff555555, 0xff444444, 0xff222222, 0xff111111,
    ]
}

/// The result of parsing a MagicaVoxel file.
///
/// `chunks` contains each `SIZE`/`XYZI` model chunk, and `scene` is the object
/// graph assembled from the file's `nTRN`, `nGRP`, and `nSHP` nodes when present.
///
/// ```js
/// const loader = new VOXLoader();
/// const result = await loader.loadAsync( 'models/vox/monu10.vox' );
/// scene.add( result.scene );
/// ```
///
/// ```swift
/// let loader = VOXLoader()
/// let result = try await loader.loadAsync("models/vox/monu10.vox") as? VOXResult
/// if let model = result?.scene {
///     scene.add(model)
/// }
/// ```
@MainActor
public final class VOXResult {
    /// The model chunks in file order.
    public let chunks: [VOXChunk]
    /// The scene graph built from the file's node chunks, or `nil` when none exist.
    public var scene: Object3D?

    public init(chunks: [VOXChunk], scene: Object3D? = nil) {
        self.chunks = chunks
        self.scene = scene
    }
}

private struct VOXNode {
    enum Kind {
        case transform(childNodeId: Int, frames: [(rotation: Matrix4?, translation: Vector3?)], attributes: [String: String])
        case group(childIds: [Int], attributes: [String: String])
        case shape(models: [(modelId: Int, attributes: [String: String])], attributes: [String: String])
    }

    let id: Int
    let kind: Kind
}

private struct VOXScanner {
    let bytes: [UInt8]
    var offset: Int

    mutating func readUInt8() throws -> UInt8 {
        guard offset < bytes.count else { throw LoaderError("VOXLoader: Unexpected end of file.") }
        defer { offset += 1 }
        return bytes[offset]
    }

    mutating func readUInt32() throws -> UInt32 {
        guard offset + 4 <= bytes.count else { throw LoaderError("VOXLoader: Unexpected end of file.") }
        defer { offset += 4 }
        return UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    mutating func readInt32() throws -> Int32 {
        Int32(bitPattern: try readUInt32())
    }

    mutating func readString() throws -> String {
        let size = Int(try readUInt32())
        guard size >= 0, offset + size <= bytes.count else {
            throw LoaderError("VOXLoader: Truncated string chunk.")
        }
        let value = String(decoding: bytes[offset..<(offset + size)], as: UTF8.self)
        offset += size
        return value
    }

    mutating func readDictionary() throws -> [String: String] {
        let count = Int(try readUInt32())
        guard count >= 0, count < 10_000 else {
            throw LoaderError("VOXLoader: Invalid dictionary count.")
        }
        var dictionary: [String: String] = [:]
        for _ in 0..<count {
            let key = try readString()
            let value = try readString()
            dictionary[key] = value
        }
        return dictionary
    }
}

/// Loads MagicaVoxel `.vox` models, palettes, and scene graphs.
///
/// The loader parses the VOX header and chunk stream (`SIZE`, `XYZI`, `RGBA`,
/// `nTRN`, `nGRP`, `nSHP`), applies the palette, and builds a scene graph from
/// node chunks. `VOXLoader.buildMesh(_:)` performs greedy meshing into a
/// `Mesh`, and `VOXLoader.buildData3DTexture(_:)` fills a red-channel
/// `Data3DTexture`.
///
/// ```js
/// const loader = new VOXLoader();
/// const result = await loader.loadAsync( 'models/vox/monu10.vox' );
///
/// scene.add( result.scene.children[ 0 ] );
/// ```
///
/// ```swift
/// let loader = VOXLoader()
/// let result = try await loader.loadAsync("models/vox/monu10.vox") as? VOXResult
/// if let model = result?.scene {
///     scene.add(model)
/// }
/// ```
@MainActor
open class VOXLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a VOX file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.vox', ( result ) => console.log( result.chunks ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.vox") { result in
    ///     print(result.chunks.count)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((VOXResult) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { result in callback(result) } },
            onProgress: onProgress,
            onError: onError
        )
    }

    /// Loads a VOX file asynchronously.
    ///
    /// ```js
    /// const result = await loader.loadAsync( 'model.vox' );
    /// ```
    ///
    /// ```swift
    /// let result = try await loader.loadAsync("model.vox") as? VOXResult
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil
    ) async throws -> Any {
        var result: VOXResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { loaded in
                    result = loaded
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) }
            )
        }
        guard let result else {
            throw LoaderError("VOXLoader: No model was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses VOX bytes and returns chunks and an optional scene graph.
    ///
    /// ```js
    /// const result = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let result = try loader.parse(data)
    /// ```
    public func parse(_ data: Data) throws -> VOXResult {
        let bytes = [UInt8](data)
        guard bytes.count >= 8 else {
            throw LoaderError("VOXLoader: Invalid VOX file.")
        }
        var header = VOXScanner(bytes: bytes, offset: 0)
        let magic = try header.readUInt32()
        let version = try header.readUInt32()
        guard magic == 542_658_390 else {
            throw LoaderError("VOXLoader: Invalid VOX file.")
        }
        guard version == 150 || version == 200 else {
            throw LoaderError("VOXLoader: Invalid VOX file. Unsupported version: \(version).")
        }

        var chunks: [VOXChunk] = []
        var nodes: [Int: VOXNode] = [:]
        var palette = VOXChunk.defaultPalette
        var offset = 8

        while offset < bytes.count {
            guard offset + 12 <= bytes.count else {
                throw LoaderError("VOXLoader: Truncated chunk header.")
            }
            let id = String(decoding: bytes[offset..<(offset + 4)], as: UTF8.self)
            offset += 4
            var scanner = VOXScanner(bytes: bytes, offset: offset)
            let chunkSize = Int(try scanner.readUInt32())
            _ = try scanner.readUInt32()
            let contentStart = scanner.offset
            guard chunkSize >= 0, contentStart + chunkSize <= bytes.count else {
                throw LoaderError("VOXLoader: Truncated \(id) chunk.")
            }
            let nextChunk = contentStart + chunkSize

            switch id {
            case "SIZE":
                let x = Int(try scanner.readUInt32())
                let y = Int(try scanner.readUInt32())
                let z = Int(try scanner.readUInt32())
                chunks.append(VOXChunk(palette: palette, size: .init(x: x, y: y, z: z)))
            case "XYZI":
                let numVoxels = Int(try scanner.readUInt32())
                guard numVoxels >= 0, scanner.offset + numVoxels * 4 <= bytes.count else {
                    throw LoaderError("VOXLoader: Truncated XYZI chunk.")
                }
                guard !chunks.isEmpty else {
                    throw LoaderError("VOXLoader: XYZI chunk without a preceding SIZE chunk.")
                }
                chunks[chunks.count - 1].data = Array(bytes[scanner.offset..<(scanner.offset + numVoxels * 4)])
            case "RGBA":
                var newPalette = [UInt32](repeating: 0, count: 257)
                for index in 0..<256 {
                    newPalette[index + 1] = try scanner.readUInt32()
                }
                palette = Array(newPalette.prefix(256))
                if !chunks.isEmpty {
                    chunks[chunks.count - 1].palette = palette
                }
            case "nTRN":
                let nodeId = Int(try scanner.readUInt32())
                let attributes = try scanner.readDictionary()
                let childNodeId = Int(try scanner.readUInt32())
                _ = try scanner.readUInt32()
                _ = try scanner.readInt32()
                let numFrames = Int(try scanner.readUInt32())
                guard numFrames >= 0, numFrames < 10_000 else {
                    throw LoaderError("VOXLoader: Invalid frame count.")
                }
                var frames: [(rotation: Matrix4?, translation: Vector3?)] = []
                for _ in 0..<numFrames {
                    let frameDictionary = try scanner.readDictionary()
                    var rotation: Matrix4?
                    if let rotationText = frameDictionary["_r"], let byte = Int(rotationText) {
                        rotation = decodeRotation(byte)
                    }
                    var translation: Vector3?
                    if let translationText = frameDictionary["_t"] {
                        let parts = translationText.split(whereSeparator: { $0.isWhitespace }).compactMap { Float($0) }
                        if parts.count >= 3 {
                            translation = Vector3(parts[0], parts[1], parts[2])
                        }
                    }
                    frames.append((rotation, translation))
                }
                nodes[nodeId] = VOXNode(
                    id: nodeId,
                    kind: .transform(childNodeId: childNodeId, frames: frames, attributes: attributes)
                )
            case "nGRP":
                let nodeId = Int(try scanner.readUInt32())
                let attributes = try scanner.readDictionary()
                let numChildren = Int(try scanner.readUInt32())
                guard numChildren >= 0, numChildren < 10_000 else {
                    throw LoaderError("VOXLoader: Invalid child count.")
                }
                var childIds: [Int] = []
                for _ in 0..<numChildren {
                    childIds.append(Int(try scanner.readUInt32()))
                }
                nodes[nodeId] = VOXNode(
                    id: nodeId,
                    kind: .group(childIds: childIds, attributes: attributes)
                )
            case "nSHP":
                let nodeId = Int(try scanner.readUInt32())
                let attributes = try scanner.readDictionary()
                let numModels = Int(try scanner.readUInt32())
                guard numModels >= 0, numModels < 10_000 else {
                    throw LoaderError("VOXLoader: Invalid model count.")
                }
                var models: [(modelId: Int, attributes: [String: String])] = []
                for _ in 0..<numModels {
                    let modelId = Int(try scanner.readUInt32())
                    let modelAttributes = try scanner.readDictionary()
                    models.append((modelId, modelAttributes))
                }
                nodes[nodeId] = VOXNode(
                    id: nodeId,
                    kind: .shape(models: models, attributes: attributes)
                )
            default:
                break
            }
            offset = nextChunk
        }

        for index in chunks.indices {
            chunks[index].palette = palette
        }

        var scene: Object3D?
        if !nodes.isEmpty {
            scene = try buildObject(0, nodes: nodes, chunks: chunks)
        }
        return VOXResult(chunks: chunks, scene: scene)
    }

    /// Parses VOX data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
    }

    /// Builds a greedy-meshed `Mesh` from a voxel chunk.
    ///
    /// ```js
    /// const mesh = buildMesh( chunk );
    /// ```
    ///
    /// ```swift
    /// let mesh = VOXLoader.buildMesh(chunk)
    /// ```
    public static func buildMesh(_ chunk: VOXChunk) -> Mesh {
        let sx = max(chunk.size.x, 0)
        let sy = max(chunk.size.y, 0)
        let sz = max(chunk.size.z, 0)
        let volumeCount = sx * sy * sz
        var volume = [UInt8](repeating: 0, count: volumeCount)
        let data = chunk.data
        var index = 0
        while index + 3 < data.count {
            let x = Int(data[index])
            let y = Int(data[index + 1])
            let z = Int(data[index + 2])
            let color = data[index + 3]
            let volumeIndex = x + y * sx + z * sx * sy
            if x >= 0, x < sx, y >= 0, y < sy, z >= 0, z < sz, volumeIndex < volumeCount {
                volume[volumeIndex] = color
            }
            index += 4
        }

        var vertices: [Float] = []
        var indices: [Int] = []
        var colors: [Float] = []
        var hasColors = false
        var faceColor = Color()
        let dims = [sx, sy, sz]

        for d in 0..<3 {
            let u = (d + 1) % 3
            let v = (d + 2) % 3
            let dimsD = dims[d]
            let dimsU = dims[u]
            let dimsV = dims[v]
            guard dimsU > 0, dimsV > 0 else { continue }
            var q = [0, 0, 0]
            q[d] = 1
            var mask = [Int16](repeating: 0, count: dimsU * dimsV)

            for slice in 0...dimsD {
                mask = [Int16](repeating: 0, count: dimsU * dimsV)
                for vv in 0..<dimsV {
                    for uu in 0..<dimsU {
                        var position = [0, 0, 0]
                        position[d] = slice
                        position[u] = uu
                        position[v] = vv
                        let x0 = position[0]
                        let y0 = position[1]
                        let z0 = position[2]
                        let behind: UInt8
                        if slice > 0 {
                            let bx = x0 - q[0]
                            let by = y0 - q[1]
                            let bz = z0 - q[2]
                            let behindIndex = bx + by * sx + bz * sx * sy
                            behind = behindIndex >= 0 && behindIndex < volumeCount ? volume[behindIndex] : 0
                        } else {
                            behind = 0
                        }
                        let infront: UInt8
                        if slice < dimsD {
                            let frontIndex = x0 + y0 * sx + z0 * sx * sy
                            infront = frontIndex >= 0 && frontIndex < volumeCount ? volume[frontIndex] : 0
                        } else {
                            infront = 0
                        }
                        let maskIndex = vv * dimsU + uu
                        if behind > 0 && infront == 0 {
                            mask[maskIndex] = Int16(behind)
                        } else if infront > 0 && behind == 0 {
                            mask[maskIndex] = -Int16(infront)
                        } else {
                            mask[maskIndex] = 0
                        }
                    }
                }

                for vv in 0..<dimsV {
                    var uu = 0
                    while uu < dimsU {
                        let maskIndex = vv * dimsU + uu
                        let cell = mask[maskIndex]
                        if cell == 0 {
                            uu += 1
                            continue
                        }
                        var width = 1
                        while uu + width < dimsU, mask[maskIndex + width] == cell {
                            width += 1
                        }
                        var height = 1
                        var done = false
                        while vv + height < dimsV, !done {
                            for k in 0..<width {
                                if mask[maskIndex + k + height * dimsU] != cell {
                                    done = true
                                    break
                                }
                            }
                            if !done { height += 1 }
                        }

                        var position = [0, 0, 0]
                        position[d] = slice
                        position[u] = uu
                        position[v] = vv
                        var du = [0, 0, 0]
                        var dv = [0, 0, 0]
                        du[u] = width
                        dv[v] = height

                        let colorIndex = Int(abs(Int(cell)))
                        let hex = colorIndex < chunk.palette.count ? chunk.palette[colorIndex] : 0
                        let r = Float(hex & 0xff) / 255
                        let g = Float((hex >> 8) & 0xff) / 255
                        let b = Float((hex >> 16) & 0xff) / 255
                        if r > 0 || g > 0 || b > 0 { hasColors = true }
                        faceColor.setRGB(r, g, b, SRGBColorSpace)

                        func toThree(_ p: [Int]) -> [Float] {
                            [
                                Float(p[0]) - Float(sx) / 2,
                                Float(p[2]) - Float(sz) / 2,
                                -Float(p[1]) + Float(sy) / 2,
                            ]
                        }
                        let v0 = toThree(position)
                        let v1 = toThree([
                            position[0] + du[0], position[1] + du[1], position[2] + du[2],
                        ])
                        let v2 = toThree([
                            position[0] + du[0] + dv[0],
                            position[1] + du[1] + dv[1],
                            position[2] + du[2] + dv[2],
                        ])
                        let v3 = toThree([
                            position[0] + dv[0], position[1] + dv[1], position[2] + dv[2],
                        ])
                        let base = vertices.count / 3
                        if cell > 0 {
                            vertices.append(contentsOf: v0)
                            vertices.append(contentsOf: v1)
                            vertices.append(contentsOf: v2)
                            vertices.append(contentsOf: v3)
                        } else {
                            vertices.append(contentsOf: v0)
                            vertices.append(contentsOf: v3)
                            vertices.append(contentsOf: v2)
                            vertices.append(contentsOf: v1)
                        }
                        indices.append(contentsOf: [base, base + 1, base + 2, base, base + 2, base + 3])
                        for _ in 0..<4 {
                            colors.append(faceColor.r)
                            colors.append(faceColor.g)
                            colors.append(faceColor.b)
                        }

                        for hh in 0..<height {
                            for ww in 0..<width {
                                mask[maskIndex + ww + hh * dimsU] = 0
                            }
                        }
                        uu += width
                    }
                }
            }
        }

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setIndex(indices)
        geometry.computeVertexNormals()
        let material = MeshStandardMaterial()
        if hasColors {
            geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
            material.vertexColors = true
        }
        return Mesh(geometry, material)
    }

    /// Builds a red-channel `Data3DTexture` occupancy volume from a voxel chunk.
    ///
    /// ```js
    /// const texture = buildData3DTexture( chunk );
    /// ```
    ///
    /// ```swift
    /// let texture = VOXLoader.buildData3DTexture(chunk)
    /// ```
    public static func buildData3DTexture(_ chunk: VOXChunk) -> Data3DTexture {
        let sx = max(chunk.size.x, 0)
        let sy = max(chunk.size.y, 0)
        let sz = max(chunk.size.z, 0)
        var array = [UInt8](repeating: 0, count: sx * sy * sz)
        var index = 0
        while index + 3 < chunk.data.count {
            let x = Int(chunk.data[index])
            let y = Int(chunk.data[index + 1])
            let z = Int(chunk.data[index + 2])
            let offset = x + y * sx + z * sx * sy
            if x >= 0, x < sx, y >= 0, y < sy, z >= 0, z < sz, offset < array.count {
                array[offset] = 255
            }
            index += 4
        }
        let texture = Data3DTexture(TypedArray.uint8(array), sx, sy, sz)
        texture.format = RedFormat
        texture.minFilter = NearestFilter
        texture.magFilter = LinearFilter
        texture.unpackAlignment = 1
        texture.needsUpdate = true
        return texture
    }

    private func buildObject(
        _ nodeId: Int,
        nodes: [Int: VOXNode],
        chunks: [VOXChunk]
    ) throws -> Object3D? {
        guard let node = nodes[nodeId] else { return nil }
        switch node.kind {
        case .transform(let childNodeId, let frames, let attributes):
            let child = try buildObject(childNodeId, nodes: nodes, chunks: chunks)
            if case .shape(let models, _)? = nodes[childNodeId]?.kind, models.count == 1 {
                let modelId = models[0].modelId
                guard modelId >= 0, modelId < chunks.count else {
                    throw LoaderError("VOXLoader: Shape references missing model \(modelId).")
                }
                let mesh = Self.buildMesh(chunks[modelId])
                applyTransform(mesh, attributes: attributes, frames: frames)
                return mesh
            }
            guard let child else { return nil }
            let frame = frames.first
            let hasTransform = frame?.rotation != nil || frame?.translation != nil
            if !hasTransform {
                if let name = attributes["_name"] {
                    child.name = name
                }
                return child
            }
            let group = Group()
            applyTransform(group, attributes: attributes, frames: frames)
            group.add(child)
            return group
        case .group(let childIds, _):
            let group = Group()
            for childId in childIds {
                if let child = try buildObject(childId, nodes: nodes, chunks: chunks) {
                    group.add(child)
                }
            }
            return group
        case .shape(let models, _):
            if models.count == 1 {
                let modelId = models[0].modelId
                guard modelId >= 0, modelId < chunks.count else {
                    throw LoaderError("VOXLoader: Shape references missing model \(modelId).")
                }
                return Self.buildMesh(chunks[modelId])
            }
            let group = Group()
            for model in models {
                guard model.modelId >= 0, model.modelId < chunks.count else {
                    throw LoaderError("VOXLoader: Shape references missing model \(model.modelId).")
                }
                group.add(Self.buildMesh(chunks[model.modelId]))
            }
            return group
        }
    }

    private func applyTransform(
        _ object: Object3D,
        attributes: [String: String],
        frames: [(rotation: Matrix4?, translation: Vector3?)]
    ) {
        if let name = attributes["_name"] {
            object.name = name
        }
        guard let frame = frames.first else { return }
        if let rotation = frame.rotation {
            object.applyMatrix4(rotation)
        }
        if let translation = frame.translation {
            object.position.set(translation.x, translation.z, -translation.y)
        }
    }

    private func decodeRotation(_ byte: Int) -> Matrix4 {
        let index1 = byte & 0x3
        let index2 = (byte >> 2) & 0x3
        let sign1: Float = (byte >> 4) & 0x1 != 0 ? -1 : 1
        let sign2: Float = (byte >> 5) & 0x1 != 0 ? -1 : 1
        let sign3: Float = (byte >> 6) & 0x1 != 0 ? -1 : 1
        let index3 = 3 - index1 - index2
        var r = [[Float](repeating: 0, count: 3), [Float](repeating: 0, count: 3), [Float](repeating: 0, count: 3)]
        r[0][index1] = sign1
        r[1][index2] = sign2
        r[2][index3] = sign3
        var matrix = Matrix4()
        matrix.set(
            r[0][0], r[0][2], -r[0][1], 0,
            r[2][0], r[2][2], -r[2][1], 0,
            -r[1][0], -r[1][2], r[1][1], 0,
            0, 0, 0, 1
        )
        return matrix
    }

    private func startLoad(
        _ url: String,
        onLoad: ((VOXResult) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("VOXLoader: Expected binary VOX data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError
        )
    }
}
