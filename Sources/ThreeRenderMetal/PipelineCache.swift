import Foundation
import Metal

/// Deterministic 64-bit hash used for shader source cache keys.
enum StableHash {
    static func fnv1a64(_ string: String) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return hash
    }
}

/// Identifies a compiled render pipeline permutation.
struct PipelineKey: Hashable, Sendable {
    let shaderSourceHash: UInt64
    let vertexFunction: String
    let fragmentFunction: String
    let colorPixelFormat: MTLPixelFormat
    let depthPixelFormat: MTLPixelFormat
    let sampleCount: Int
    let blendingEnabled: Bool
    let premultipliedAlpha: Bool
    let featureFlags: UInt64

    init(
        shaderSourceHash: UInt64,
        vertexFunction: String,
        fragmentFunction: String,
        colorPixelFormat: MTLPixelFormat,
        depthPixelFormat: MTLPixelFormat = .invalid,
        sampleCount: Int = 1,
        blendingEnabled: Bool = false,
        premultipliedAlpha: Bool = true,
        featureFlags: UInt64 = 0
    ) {
        self.shaderSourceHash = shaderSourceHash
        self.vertexFunction = vertexFunction
        self.fragmentFunction = fragmentFunction
        self.colorPixelFormat = colorPixelFormat
        self.depthPixelFormat = depthPixelFormat
        self.sampleCount = sampleCount
        self.blendingEnabled = blendingEnabled
        self.premultipliedAlpha = premultipliedAlpha
        self.featureFlags = featureFlags
    }

    init(
        source: String,
        vertexFunction: String,
        fragmentFunction: String,
        colorPixelFormat: MTLPixelFormat,
        depthPixelFormat: MTLPixelFormat = .invalid,
        sampleCount: Int = 1,
        blendingEnabled: Bool = false,
        premultipliedAlpha: Bool = true,
        featureFlags: UInt64 = 0
    ) {
        self.init(
            shaderSourceHash: StableHash.fnv1a64(source),
            vertexFunction: vertexFunction,
            fragmentFunction: fragmentFunction,
            colorPixelFormat: colorPixelFormat,
            depthPixelFormat: depthPixelFormat,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: premultipliedAlpha,
            featureFlags: featureFlags
        )
    }
}

/// Identifies a compiled depth-only render pipeline permutation.
struct DepthPipelineKey: Hashable, Sendable {
    let shaderSourceHash: UInt64
    let vertexFunction: String
    let depthPixelFormat: MTLPixelFormat
    let sampleCount: Int
    let featureFlags: UInt64

    init(
        shaderSourceHash: UInt64,
        vertexFunction: String,
        depthPixelFormat: MTLPixelFormat,
        sampleCount: Int = 1,
        featureFlags: UInt64 = 0
    ) {
        self.shaderSourceHash = shaderSourceHash
        self.vertexFunction = vertexFunction
        self.depthPixelFormat = depthPixelFormat
        self.sampleCount = sampleCount
        self.featureFlags = featureFlags
    }
}

/// Main-actor cache of compiled shader libraries and render pipeline states.
@MainActor
final class PipelineCache {
    private let context: MetalContext
    private var libraries: [String: any MTLLibrary] = [:]
    private var pipelines: [PipelineKey: any MTLRenderPipelineState] = [:]
    private var depthPipelines: [DepthPipelineKey: any MTLRenderPipelineState] = [:]

    init(context: MetalContext) {
        self.context = context
    }

    var pipelineCount: Int { pipelines.count + depthPipelines.count }
    var libraryCount: Int { libraries.count }

    /// Compiles `source` once and reuses the resulting library for identical source strings.
    func library(
        for source: String,
        material: String = "shader",
        defines: [String: String] = [:]
    ) throws -> any MTLLibrary {
        if let cached = libraries[source] {
            return cached
        }
        let library = try context.makeLibrary(source: source, material: material, defines: defines)
        libraries[source] = library
        return library
    }

    /// Returns a pipeline state for `key`, compiling the library and building the pipeline on a miss.
    ///
    /// The key carries the shader source hash, function names, pixel formats, sample count, and
    /// blend flags, so each feature permutation gets its own cached pipeline.
    func pipelineState(
        for key: PipelineKey,
        source: String,
        material: String = "shader",
        defines: [String: String] = [:],
        vertexDescriptor: MTLVertexDescriptor? = nil
    ) throws -> any MTLRenderPipelineState {
        guard key.shaderSourceHash == StableHash.fnv1a64(source) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: pipeline key shader source hash does not match the supplied source"
            )
        }
        if let cached = pipelines[key] {
            return cached
        }

        let library = try library(for: source, material: material, defines: defines)
        guard let vertexFunction = library.makeFunction(name: key.vertexFunction) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: vertex function '\(key.vertexFunction)' was not found in the compiled library"
            )
        }
        guard let fragmentFunction = library.makeFunction(name: key.fragmentFunction) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: fragment function '\(key.fragmentFunction)' was not found in the compiled library"
            )
        }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.label = "\(material): \(key.vertexFunction) + \(key.fragmentFunction)"
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction
        descriptor.vertexDescriptor = vertexDescriptor
        descriptor.rasterSampleCount = key.sampleCount
        descriptor.colorAttachments[0].pixelFormat = key.colorPixelFormat
        descriptor.depthAttachmentPixelFormat = key.depthPixelFormat
        if key.blendingEnabled {
            descriptor.colorAttachments[0].isBlendingEnabled = true
            descriptor.colorAttachments[0].sourceRGBBlendFactor = key.premultipliedAlpha ? .one : .sourceAlpha
            descriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
            descriptor.colorAttachments[0].sourceAlphaBlendFactor = .one
            descriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        }

        let pipeline = try context.makeRenderPipelineState(descriptor: descriptor, material: material)
        pipelines[key] = pipeline
        return pipeline
    }

    /// Returns a depth-only pipeline state for `source` and `vertexFunction`.
    ///
    /// The pipeline has no color attachment and no fragment stage, matching a shadow map depth
    /// pass. Keys include the shader source hash, vertex function, depth pixel format, and
    /// sample count.
    func depthPipelineState(
        source: String,
        vertexFunction: String,
        depthPixelFormat: MTLPixelFormat,
        sampleCount: Int = 1,
        material: String = "shadow",
        defines: [String: String] = [:],
        vertexDescriptor: MTLVertexDescriptor? = nil,
        featureFlags: UInt64 = 0
    ) throws -> any MTLRenderPipelineState {
        let key = DepthPipelineKey(
            shaderSourceHash: StableHash.fnv1a64(source),
            vertexFunction: vertexFunction,
            depthPixelFormat: depthPixelFormat,
            sampleCount: sampleCount,
            featureFlags: featureFlags
        )
        if let cached = depthPipelines[key] {
            return cached
        }
        let library = try library(for: source, material: material, defines: defines)
        guard let vertexFunctionState = library.makeFunction(name: vertexFunction) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: vertex function '\(vertexFunction)' was not found in the compiled library"
            )
        }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.label = "\(material): \(vertexFunction)"
        descriptor.vertexFunction = vertexFunctionState
        descriptor.fragmentFunction = nil
        descriptor.vertexDescriptor = vertexDescriptor
        descriptor.rasterSampleCount = sampleCount
        descriptor.colorAttachments[0].pixelFormat = .invalid
        descriptor.depthAttachmentPixelFormat = depthPixelFormat
        let pipeline = try context.makeRenderPipelineState(descriptor: descriptor, material: material)
        depthPipelines[key] = pipeline
        return pipeline
    }

    func removeAll() {
        pipelines.removeAll()
        depthPipelines.removeAll()
        libraries.removeAll()
    }
}
