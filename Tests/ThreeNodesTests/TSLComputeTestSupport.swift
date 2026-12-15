import Metal
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes
import ThreeRenderMetal

/// Runs compute kernels on the CPU reference interpreter and, when Metal is available, on the GPU.
@MainActor
enum ComputeTestHarness {
    case cpu
    case metal(MetalRenderer)

    func run(_ kernel: ComputeNode) async throws {
        switch self {
        case .cpu:
            try kernel.executeCPU()
        case .metal(let renderer):
            try await renderer.computeAsync(kernel)
        }
    }

    static func runOnAllBackends(
        _ body: @escaping @MainActor (ComputeTestHarness) async throws -> Void
    ) async throws {
        try await body(.cpu)
        if ProcessInfo.processInfo.environment["TSL_COMPUTE_SKIP_METAL"] != "1",
            MTLCreateSystemDefaultDevice() != nil
        {
            let renderer = try MetalRenderer(offscreenWidth: 1, offscreenHeight: 1)
            defer { renderer.dispose() }
            try await body(.metal(renderer))
        }
    }
}
enum TSLComputeTestSupportSupport {
    @MainActor
    static func computeVoidNode() -> Node {
        ConstNode(0, nodeType: "void")
    }

    @MainActor
    static func seedAtomicCounter(
        _ harness: ComputeTestHarness,
        _ counter: StorageBufferNode,
        _ value: UInt,
    ) async throws {
        let kernel = FunctionNode("seedAtomicCounter", returnType: "void") { _, builder in
            _ = builder.build(counter.element(ConstNode(uint: 0)).atomicStore(ConstNode(uint: value)), "void")
            return TSLComputeTestSupportSupport.computeVoidNode()
        }.compute(1)
        try await harness.run(kernel)
    }
}
