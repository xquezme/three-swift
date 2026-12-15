import Synchronization
import os

/// Signpost intervals and counters for frame phases, uploads, and compilation.
enum RenderDiagnostics: Sendable {
    static let signposter = OSSignposter(subsystem: "ThreeSwift", category: "Rendering")

    struct Counters: Sendable, Equatable {
        var frames = 0
        var geometryUploads = 0
        var textureUploads = 0
        var libraryCompilations = 0
        var pipelineCompilations = 0
        var bufferAllocations = 0
        var synchronousGPUWaits = 0
    }

    private static let counters = Mutex(Counters())

    static func recordFrame() {
        counters.withLock { $0.frames &+= 1 }
    }

    static func recordGeometryUpload() {
        counters.withLock { $0.geometryUploads &+= 1 }
    }

    static func recordTextureUpload() {
        counters.withLock { $0.textureUploads &+= 1 }
    }

    static func recordLibraryCompilation() {
        counters.withLock { $0.libraryCompilations &+= 1 }
    }

    static func recordPipelineCompilation() {
        counters.withLock { $0.pipelineCompilations &+= 1 }
    }

    static func recordBufferAllocation() {
        counters.withLock { $0.bufferAllocations &+= 1 }
    }

    static func recordSynchronousGPUWait() {
        counters.withLock { $0.synchronousGPUWaits &+= 1 }
    }

    static func snapshot() -> Counters {
        counters.withLock { $0 }
    }

    static func reset() {
        counters.withLock { $0 = Counters() }
    }
}

extension MetalRenderer {
    /// The number of rendered frames recorded since process start.
    ///
    /// ```swift
    /// let frames = renderer.renderedFrameCount
    /// ```
    public var renderedFrameCount: Int { RenderDiagnostics.snapshot().frames }

    /// The number of geometry buffer uploads recorded since process start.
    ///
    /// ```swift
    /// let uploads = renderer.geometryUploadCount
    /// ```
    public var geometryUploadCount: Int { RenderDiagnostics.snapshot().geometryUploads }

    /// The number of texture uploads recorded since process start.
    ///
    /// ```swift
    /// let uploads = renderer.textureUploadCount
    /// ```
    public var textureUploadCount: Int { RenderDiagnostics.snapshot().textureUploads }

    /// The number of shader library compilations recorded since process start.
    ///
    /// ```swift
    /// let compilations = renderer.shaderLibraryCompilationCount
    /// ```
    public var shaderLibraryCompilationCount: Int { RenderDiagnostics.snapshot().libraryCompilations }

    /// The number of render and compute pipeline compilations recorded since process start.
    ///
    /// ```swift
    /// let compilations = renderer.pipelineCompilationCount
    /// ```
    public var pipelineCompilationCount: Int { RenderDiagnostics.snapshot().pipelineCompilations }

    /// The number of buffer allocations recorded since process start.
    ///
    /// ```swift
    /// let allocations = renderer.bufferAllocationCount
    /// ```
    public var bufferAllocationCount: Int { RenderDiagnostics.snapshot().bufferAllocations }

    /// The number of synchronous GPU waits recorded since process start.
    ///
    /// ```swift
    /// let waits = renderer.synchronousGPUWaitCount
    /// ```
    public var synchronousGPUWaitCount: Int { RenderDiagnostics.snapshot().synchronousGPUWaits }
}
