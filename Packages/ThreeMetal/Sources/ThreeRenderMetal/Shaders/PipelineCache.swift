import Foundation
import Metal
import Synchronization
import ThreeMacros
import ThreeMaterials

/// Deterministic 64-bit hash used for shader source cache keys.
enum StableHash: Sendable {
    private static let cache = Mutex<[String: UInt64]>([:])
    private static let maximumCachedHashes = 256

    static func fnv1a64(_ string: String) -> UInt64 {
        if let cached = cache.withLock({ $0[string] }) {
            return cached
        }
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100_0000_01b3
        }
        cache.withLock { cache in
            if cache.count >= maximumCachedHashes {
                cache.removeAll(keepingCapacity: true)
            }
            cache[string] = hash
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
    let blending: Blending
    let featureFlags: UInt64
    let colorWrite: Bool

    init(
        shaderSourceHash: UInt64,
        vertexFunction: String,
        fragmentFunction: String,
        colorPixelFormat: MTLPixelFormat,
        depthPixelFormat: MTLPixelFormat = .invalid,
        colorWrite: Bool = true,
        sampleCount: Int = 1,
        blendingEnabled: Bool = false,
        premultipliedAlpha: Bool = true,
        blending: Blending = .normalBlending,
        featureFlags: UInt64 = 0,
    ) {
        self.shaderSourceHash = shaderSourceHash
        self.vertexFunction = vertexFunction
        self.fragmentFunction = fragmentFunction
        self.colorPixelFormat = colorPixelFormat
        self.depthPixelFormat = depthPixelFormat
        self.sampleCount = sampleCount
        self.blendingEnabled = blendingEnabled
        self.premultipliedAlpha = premultipliedAlpha
        self.blending = blending
        self.featureFlags = featureFlags
        self.colorWrite = colorWrite
    }

    init(
        source: String,
        vertexFunction: String,
        fragmentFunction: String,
        colorPixelFormat: MTLPixelFormat,
        depthPixelFormat: MTLPixelFormat = .invalid,
        colorWrite: Bool = true,
        sampleCount: Int = 1,
        blendingEnabled: Bool = false,
        premultipliedAlpha: Bool = true,
        blending: Blending = .normalBlending,
        featureFlags: UInt64 = 0,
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
            blending: blending,
            featureFlags: featureFlags,
        )
    }
}

/// Identifies a compiled depth-only render pipeline permutation.
@ThreeMemberwiseInit
struct DepthPipelineKey: Hashable, Sendable {
    let shaderSourceHash: UInt64
    let vertexFunction: String
    let depthPixelFormat: MTLPixelFormat
    @ThreeInit(default: 1)
    let sampleCount: Int
    @ThreeInit(default: 0)
    let featureFlags: UInt64
}

/// Identifies a compiled compute pipeline permutation.
struct ComputePipelineKey: Hashable, Sendable {
    let sourceHash: UInt64
    let functionName: String
}

/// Cache of compiled shader libraries and render pipeline states.
final class PipelineCache {
    private let context: MetalContext
    private let archive: (any MTLBinaryArchive)?
    private let archiveURL: URL?
    private var archiveAdditions = 0
    private var libraries: [String: any MTLLibrary] = [:]
    private var pipelines: [PipelineKey: any MTLRenderPipelineState] = [:]
    private var libraryLastUse: [String: UInt64] = [:]
    private var pipelineLastUse: [PipelineKey: UInt64] = [:]
    private var depthPipelineLastUse: [DepthPipelineKey: UInt64] = [:]
    private var useClock: UInt64 = 0
    private let maximumPipelineCount = 512
    private let maximumComputePipelineCount = 128
    private let maximumLibraryCount = 128

    private static func blendFactors(
        for blending: Blending,
        premultipliedAlpha: Bool,
    ) -> (
        sourceRGB: MTLBlendFactor,
        destinationRGB: MTLBlendFactor,
        sourceAlpha: MTLBlendFactor,
        destinationAlpha: MTLBlendFactor
    ) {
        switch blending {
        case .additiveBlending:
            if premultipliedAlpha {
                return (.one, .one, .one, .one)
            }
            return (.sourceAlpha, .one, .one, .one)
        case .subtractiveBlending:
            return (.zero, .oneMinusSourceColor, .zero, .one)
        case .multiplyBlending:
            return (.destinationColor, .oneMinusSourceAlpha, .zero, .one)
        case .noBlending, .normalBlending, .customBlending, .materialBlending:
            if premultipliedAlpha {
                return (.one, .oneMinusSourceAlpha, .one, .oneMinusSourceAlpha)
            }
            return (.sourceAlpha, .oneMinusSourceAlpha, .one, .oneMinusSourceAlpha)
        }
    }
    private var depthPipelines: [DepthPipelineKey: any MTLRenderPipelineState] = [:]
    private var computePipelines: [ComputePipelineKey: any MTLComputePipelineState] = [:]
    private var computePipelineLastUse: [ComputePipelineKey: UInt64] = [:]

    init(context: MetalContext, archiveURL: URL? = nil) {
        self.context = context
        self.archiveURL = archiveURL
        if let archiveURL {
            let descriptor = MTLBinaryArchiveDescriptor()
            if FileManager.default.fileExists(atPath: archiveURL.path) {
                descriptor.url = archiveURL
            }
            self.archive = try? context.device.makeBinaryArchive(descriptor: descriptor)
        } else {
            self.archive = nil
        }
    }

    var pipelineCount: Int { pipelines.count + depthPipelines.count }
    var computePipelineCount: Int { computePipelines.count }
    var libraryCount: Int { libraries.count }

    /// Compiles `source` once and reuses the resulting library for identical source strings.
    func library(
        for source: String,
        material: String = "shader",
        defines: [String: String] = [:],
    ) throws -> any MTLLibrary {
        if let cached = libraries[source] {
            libraryLastUse[source] = nextUseClock()
            return cached
        }
        RenderDiagnostics.recordLibraryCompilation()
        let library = try context.makeLibrary(source: source, material: material, defines: defines)
        libraries[source] = library
        libraryLastUse[source] = nextUseClock()
        if libraries.count > maximumLibraryCount,
            let oldest = libraryLastUse.min(by: { $0.value < $1.value })?.key,
            oldest != source
        {
            libraries.removeValue(forKey: oldest)
            libraryLastUse.removeValue(forKey: oldest)
        }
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
        vertexDescriptor: MTLVertexDescriptor? = nil,
    ) throws -> any MTLRenderPipelineState {
        guard key.shaderSourceHash == StableHash.fnv1a64(source) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: pipeline key shader source hash does not match the supplied source"
            )
        }
        if let cached = pipelines[key] {
            pipelineLastUse[key] = nextUseClock()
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

        let descriptor = makeDescriptor(
            for: key,
            vertexFunction: vertexFunction,
            fragmentFunction: fragmentFunction,
            vertexDescriptor: vertexDescriptor,
            material: material,
        )
        RenderDiagnostics.recordPipelineCompilation()
        let pipeline = try context.makeRenderPipelineState(descriptor: descriptor, material: material)
        storePipeline(pipeline, descriptor: descriptor, for: key)
        return pipeline
    }

    /// Returns a cached render pipeline, compiling the library and pipeline off the main actor.
    func pipelineStateAsync(
        for key: PipelineKey,
        source: String,
        material: String = "shader",
        defines: [String: String] = [:],
        vertexDescriptor: MTLVertexDescriptor? = nil,
    ) async throws -> any MTLRenderPipelineState {
        guard key.shaderSourceHash == StableHash.fnv1a64(source) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: pipeline key shader source hash does not match the supplied source"
            )
        }
        if let cached = pipelines[key] {
            pipelineLastUse[key] = nextUseClock()
            return cached
        }
        let library = try await libraryAsync(for: source, material: material, defines: defines)
        if let cached = pipelines[key] {
            pipelineLastUse[key] = nextUseClock()
            return cached
        }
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
        let descriptor = makeDescriptor(
            for: key,
            vertexFunction: vertexFunction,
            fragmentFunction: fragmentFunction,
            vertexDescriptor: vertexDescriptor,
            material: material,
        )
        RenderDiagnostics.recordPipelineCompilation()
        let pipeline: any MTLRenderPipelineState
        do {
            pipeline = try await Self.makeRenderPipelineStateAsync(device: context.device, descriptor: descriptor)
        } catch {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: \(error.localizedDescription)"
            )
        }
        storePipeline(pipeline, descriptor: descriptor, for: key)
        return pipeline
    }

    private func makeDescriptor(
        for key: PipelineKey,
        vertexFunction: any MTLFunction,
        fragmentFunction: any MTLFunction,
        vertexDescriptor: MTLVertexDescriptor?,
        material: String,
    ) -> MTLRenderPipelineDescriptor {
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.label = "\(material): \(key.vertexFunction) + \(key.fragmentFunction)"
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction
        descriptor.vertexDescriptor = vertexDescriptor
        descriptor.rasterSampleCount = key.sampleCount
        descriptor.colorAttachments[0].pixelFormat = key.colorPixelFormat
        descriptor.depthAttachmentPixelFormat = key.depthPixelFormat
        descriptor.stencilAttachmentPixelFormat =
            key.depthPixelFormat == .depth32Float_stencil8 ? .depth32Float_stencil8 : .invalid
        descriptor.colorAttachments[0].writeMask = key.colorWrite ? .all : []
        if key.blendingEnabled {
            descriptor.colorAttachments[0].isBlendingEnabled = true
            let factors = Self.blendFactors(for: key.blending, premultipliedAlpha: key.premultipliedAlpha)
            descriptor.colorAttachments[0].sourceRGBBlendFactor = factors.sourceRGB
            descriptor.colorAttachments[0].destinationRGBBlendFactor = factors.destinationRGB
            descriptor.colorAttachments[0].sourceAlphaBlendFactor = factors.sourceAlpha
            descriptor.colorAttachments[0].destinationAlphaBlendFactor = factors.destinationAlpha
        }
        if let archive {
            descriptor.binaryArchives = [archive]
        }
        return descriptor
    }

    private func storePipeline(
        _ pipeline: any MTLRenderPipelineState,
        descriptor: MTLRenderPipelineDescriptor,
        for key: PipelineKey,
    ) {
        recordPipeline(descriptor)
        pipelines[key] = pipeline
        pipelineLastUse[key] = nextUseClock()
        evictPipelineIfNeeded(keepingRender: key, keepingDepth: nil)
    }

    nonisolated private static func makeRenderPipelineStateAsync(
        device: any MTLDevice,
        descriptor: MTLRenderPipelineDescriptor,
    ) async throws -> any MTLRenderPipelineState {
        try await withCheckedThrowingContinuation { continuation in
            device.makeRenderPipelineState(descriptor: descriptor) { pipeline, error in
                if let pipeline {
                    continuation.resume(returning: pipeline)
                } else {
                    continuation.resume(
                        throwing: error ?? MetalRenderError.pipelineCreation("unknown error")
                    )
                }
            }
        }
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
        featureFlags: UInt64 = 0,
    ) throws -> any MTLRenderPipelineState {
        let key = DepthPipelineKey(
            shaderSourceHash: StableHash.fnv1a64(source),
            vertexFunction: vertexFunction,
            depthPixelFormat: depthPixelFormat,
            sampleCount: sampleCount,
            featureFlags: featureFlags,
        )
        if let cached = depthPipelines[key] {
            depthPipelineLastUse[key] = nextUseClock()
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
        if let archive {
            descriptor.binaryArchives = [archive]
        }
        RenderDiagnostics.recordPipelineCompilation()
        let pipeline = try context.makeRenderPipelineState(descriptor: descriptor, material: material)
        recordPipeline(descriptor)
        depthPipelines[key] = pipeline
        depthPipelineLastUse[key] = nextUseClock()
        evictPipelineIfNeeded(keepingRender: nil, keepingDepth: key)
        return pipeline
    }

    private func libraryAsync(
        for source: String,
        material: String = "shader",
        defines: [String: String] = [:],
    ) async throws -> any MTLLibrary {
        if let cached = libraries[source] {
            libraryLastUse[source] = nextUseClock()
            return cached
        }
        RenderDiagnostics.recordLibraryCompilation()
        let library: any MTLLibrary
        do {
            library = try await Self.compileLibraryAsync(device: context.device, source: source)
        } catch {
            var lines = ["material: \(material)"]
            if !defines.isEmpty {
                let entries = defines.keys.sorted().map { "\($0)=\(defines[$0] ?? "")" }
                lines.append("defines: \(entries.joined(separator: ", "))")
            }
            lines.append("message: \(error.localizedDescription)")
            throw MetalRenderError.shaderCompilation(lines.joined(separator: "\n"))
        }
        if let cached = libraries[source] {
            libraryLastUse[source] = nextUseClock()
            return cached
        }
        libraries[source] = library
        libraryLastUse[source] = nextUseClock()
        if libraries.count > maximumLibraryCount,
            let oldest = libraryLastUse.min(by: { $0.value < $1.value })?.key,
            oldest != source
        {
            libraries.removeValue(forKey: oldest)
            libraryLastUse.removeValue(forKey: oldest)
        }
        return library
    }

    /// Returns a cached compute pipeline, compiling the library and pipeline on a miss.
    func computePipelineState(
        source: String,
        functionName: String,
        material: String = "compute",
    ) throws -> any MTLComputePipelineState {
        let key = ComputePipelineKey(
            sourceHash: StableHash.fnv1a64(source),
            functionName: functionName,
        )
        if let cached = computePipelines[key] {
            computePipelineLastUse[key] = nextUseClock()
            return cached
        }
        let library = try library(for: source, material: material)
        guard let function = library.makeFunction(name: functionName) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: compute function '\(functionName)' was not found"
            )
        }
        RenderDiagnostics.recordPipelineCompilation()
        let pipeline: any MTLComputePipelineState
        do {
            pipeline = try context.device.makeComputePipelineState(function: function)
        } catch {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: \(error.localizedDescription)"
            )
        }
        storeComputePipeline(pipeline, for: key)
        return pipeline
    }

    /// Returns a cached compute pipeline, compiling the library and pipeline off the main actor.
    func computePipelineStateAsync(
        source: String,
        functionName: String,
        material: String = "compute",
    ) async throws -> any MTLComputePipelineState {
        let key = ComputePipelineKey(
            sourceHash: StableHash.fnv1a64(source),
            functionName: functionName,
        )
        if let cached = computePipelines[key] {
            computePipelineLastUse[key] = nextUseClock()
            return cached
        }
        let library = try await libraryAsync(for: source, material: material)
        if let cached = computePipelines[key] {
            computePipelineLastUse[key] = nextUseClock()
            return cached
        }
        guard let function = library.makeFunction(name: functionName) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: compute function '\(functionName)' was not found"
            )
        }
        RenderDiagnostics.recordPipelineCompilation()
        let pipeline: any MTLComputePipelineState
        do {
            pipeline = try await Self.makeComputePipelineAsync(device: context.device, function: function)
        } catch {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: \(error.localizedDescription)"
            )
        }
        storeComputePipeline(pipeline, for: key)
        return pipeline
    }

    private func storeComputePipeline(
        _ pipeline: any MTLComputePipelineState,
        for key: ComputePipelineKey,
    ) {
        computePipelines[key] = pipeline
        computePipelineLastUse[key] = nextUseClock()
        while computePipelines.count > maximumComputePipelineCount,
            let oldest =
                computePipelineLastUse
                .filter({ $0.key != key })
                .min(by: { $0.value < $1.value })?.key
        {
            computePipelines.removeValue(forKey: oldest)
            computePipelineLastUse.removeValue(forKey: oldest)
        }
    }

    nonisolated private static func compileLibraryAsync(
        device: any MTLDevice,
        source: String,
    ) async throws -> any MTLLibrary {
        try await withCheckedThrowingContinuation { continuation in
            device.makeLibrary(source: source, options: nil) { library, error in
                if let library {
                    continuation.resume(returning: library)
                } else {
                    continuation.resume(
                        throwing: error ?? MetalRenderError.shaderCompilation("unknown error")
                    )
                }
            }
        }
    }

    nonisolated private static func makeComputePipelineAsync(
        device: any MTLDevice,
        function: any MTLFunction,
    ) async throws -> any MTLComputePipelineState {
        try await withCheckedThrowingContinuation { continuation in
            device.makeComputePipelineState(function: function) { pipeline, error in
                if let pipeline {
                    continuation.resume(returning: pipeline)
                } else {
                    continuation.resume(
                        throwing: error ?? MetalRenderError.pipelineCreation("unknown error")
                    )
                }
            }
        }
    }

    private func recordPipeline(_ descriptor: MTLRenderPipelineDescriptor) {
        guard let archive, let archiveURL else { return }
        try? archive.addRenderPipelineFunctions(descriptor: descriptor)
        archiveAdditions += 1
        guard archiveAdditions >= 16 else { return }
        archiveAdditions = 0
        try? FileManager.default.createDirectory(
            at: archiveURL.deletingLastPathComponent(),
            withIntermediateDirectories: true,
        )
        try? archive.serialize(to: archiveURL)
    }

    private func nextUseClock() -> UInt64 {
        useClock &+= 1
        return useClock
    }

    private func evictPipelineIfNeeded(
        keepingRender: PipelineKey?,
        keepingDepth: DepthPipelineKey?,
        limit: Int? = nil,
    ) {
        let target = limit ?? maximumPipelineCount
        while pipelines.count + depthPipelines.count > target {
            let renderCandidate =
                pipelineLastUse
                .filter { $0.key != keepingRender }
                .min { $0.value < $1.value }
            let depthCandidate =
                depthPipelineLastUse
                .filter { $0.key != keepingDepth }
                .min { $0.value < $1.value }
            if let renderCandidate, depthCandidate.map({ renderCandidate.value <= $0.value }) ?? true {
                pipelines.removeValue(forKey: renderCandidate.key)
                pipelineLastUse.removeValue(forKey: renderCandidate.key)
            } else if let depthCandidate {
                depthPipelines.removeValue(forKey: depthCandidate.key)
                depthPipelineLastUse.removeValue(forKey: depthCandidate.key)
            } else {
                break
            }
        }
    }

    func trim(aggressive: Bool = false) {
        let limit = aggressive ? maximumPipelineCount / 2 : maximumPipelineCount
        evictPipelineIfNeeded(keepingRender: nil, keepingDepth: nil, limit: limit)
        let computeLimit = aggressive ? maximumComputePipelineCount / 2 : maximumComputePipelineCount
        while computePipelines.count > computeLimit,
            let oldest = computePipelineLastUse.min(by: { $0.value < $1.value })?.key
        {
            computePipelines.removeValue(forKey: oldest)
            computePipelineLastUse.removeValue(forKey: oldest)
        }
        while libraries.count > (aggressive ? maximumLibraryCount / 2 : maximumLibraryCount),
            let oldest = libraryLastUse.min(by: { $0.value < $1.value })?.key
        {
            libraries.removeValue(forKey: oldest)
            libraryLastUse.removeValue(forKey: oldest)
        }
    }

    func removeAll() {
        if let archive, let archiveURL, archiveAdditions > 0 {
            archiveAdditions = 0
            try? FileManager.default.createDirectory(
                at: archiveURL.deletingLastPathComponent(),
                withIntermediateDirectories: true,
            )
            try? archive.serialize(to: archiveURL)
        }
        pipelines.removeAll()
        depthPipelines.removeAll()
        computePipelines.removeAll()
        libraries.removeAll()
        pipelineLastUse.removeAll()
        depthPipelineLastUse.removeAll()
        computePipelineLastUse.removeAll()
        libraryLastUse.removeAll()
    }
}
