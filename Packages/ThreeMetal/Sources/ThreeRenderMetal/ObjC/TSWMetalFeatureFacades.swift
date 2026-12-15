#if THREE_SWIFT_OBJC
    import Foundation
    import Metal
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWMetalArgumentBuffer)
    public final class TSWMetalArgumentBuffer: NSObject {
        let value: MetalArgumentBuffer

        init(value: MetalArgumentBuffer) {
            self.value = value
            super.init()
        }

        @objc public var encodedLength: Int { value.encodedLength }
        @objc public var alignment: Int { value.alignment }
        @objc public var bufferIndex: Int { value.bufferIndex }
        @objc public var buffer: any MTLBuffer { value.buffer }

        @objc(setBuffer:offset:index:)
        public func setBuffer(_ buffer: (any MTLBuffer)?, offset: Int, index: Int) {
            value.setBuffer(buffer, offset: offset, index: index)
        }

        @objc(setTexture:index:)
        public func setTexture(_ texture: (any MTLTexture)?, index: Int) {
            value.setTexture(texture, index: index)
        }

        @objc(setSamplerState:index:)
        public func setSamplerState(_ sampler: (any MTLSamplerState)?, index: Int) {
            value.setSamplerState(sampler, index: index)
        }

        @objc(setRenderPipelineState:index:)
        public func setRenderPipelineState(_ pipelineState: (any MTLRenderPipelineState)?, index: Int) {
            value.setRenderPipelineState(pipelineState, index: index)
        }

        @objc(setBytes:length:index:)
        public func setBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
            value.setBytes(bytes, length: length, index: index)
        }

        @objc(setArgumentBuffer:offset:index:)
        public func setArgumentBuffer(_ argumentBuffer: TSWMetalArgumentBuffer?, offset: Int, index: Int) {
            value.setArgumentBuffer(argumentBuffer?.value, offset: offset, index: index)
        }
    }

    @objc(TSWMetalIndirectCommandBuffer)
    public final class TSWMetalIndirectCommandBuffer: NSObject {
        let value: MetalIndirectCommandBuffer

        init(value: MetalIndirectCommandBuffer) {
            self.value = value
            super.init()
        }

        @objc public var commandCount: Int { value.commandCount }
        @objc public var bufferIndex: Int { value.bufferIndex }
        @objc public var indirectCommandBuffer: any MTLIndirectCommandBuffer { value.value }
        @objc public func reset() { value.reset() }

        @objc(resetRange:)
        public func reset(range: NSRange) {
            let lower = range.location
            let upper = range.location + range.length
            value.reset(range: lower..<upper)
        }

        @objc(renderCommandAtIndex:)
        public func renderCommand(at index: Int) -> TSWMetalIndirectRenderCommand {
            TSWMetalIndirectRenderCommand(value: value.renderCommand(at: index))
        }
    }

    @objc(TSWMetalIndirectRenderCommand)
    public final class TSWMetalIndirectRenderCommand: NSObject {
        let value: MetalIndirectRenderCommand

        init(value: MetalIndirectRenderCommand) {
            self.value = value
            super.init()
        }

        @objc public var index: Int { value.index }
        @objc public func reset() { value.reset() }

        @objc(setRenderPipelineState:)
        public func setRenderPipelineState(_ pipelineState: any MTLRenderPipelineState) {
            value.setRenderPipelineState(pipelineState)
        }

        @objc(setVertexBuffer:offset:index:)
        public func setVertexBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int) {
            value.setVertexBuffer(buffer, offset: offset, index: index)
        }

        @objc(setFragmentBuffer:offset:index:)
        public func setFragmentBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int) {
            value.setFragmentBuffer(buffer, offset: offset, index: index)
        }

        @objc(drawPrimitivesVertexStart:vertexCount:instanceCount:baseInstance:)
        public func drawPrimitives(
            vertexStart: Int,
            vertexCount: Int,
            instanceCount: Int,
            baseInstance: Int,
        ) {
            value.drawPrimitives(
                type: .triangle,
                vertexStart: vertexStart,
                vertexCount: vertexCount,
                instanceCount: instanceCount,
                baseInstance: baseInstance,
            )
        }

        @objc(
            drawIndexedPrimitivesIndexCount:
            indexType:
            indexBuffer:
            indexBufferOffset:
            instanceCount:
            baseVertex:
            baseInstance:
        )
        public func drawIndexedPrimitives(
            indexCount: Int,
            indexType: MTLIndexType,
            indexBuffer: any MTLBuffer,
            indexBufferOffset: Int,
            instanceCount: Int,
            baseVertex: Int,
            baseInstance: Int,
        ) {
            value.drawIndexedPrimitives(
                type: .triangle,
                indexCount: indexCount,
                indexType: indexType,
                indexBuffer: indexBuffer,
                indexBufferOffset: indexBufferOffset,
                instanceCount: instanceCount,
                baseVertex: baseVertex,
                baseInstance: baseInstance,
            )
        }
    }

    #if os(macOS) || os(iOS)
        @objc(TSWMetalResidencySet)
        public final class TSWMetalResidencySet: NSObject {
            let value: MetalResidencySet

            init(value: MetalResidencySet) {
                self.value = value
                super.init()
            }

            @objc(initWithDevice:label:initialCapacity:error:)
            public init(device: (any MTLDevice)?, label: String?, initialCapacity: Int) throws {
                value = try MetalResidencySet(device: device, label: label, initialCapacity: initialCapacity)
                super.init()
            }

            @objc public var device: any MTLDevice { value.device }
            @objc public var residencySet: any MTLResidencySet { value.value }
            @objc public var label: String? { value.label }
            @objc public var allocatedSize: Int { value.allocatedSize }
            @objc public var allocationCount: Int { value.allocationCount }

            @objc(addAllocation:)
            public func add(_ allocation: any MTLAllocation) { value.add(allocation) }
            @objc(addBuffer:)
            public func add(_ buffer: any MTLBuffer) { value.add(buffer) }
            @objc(addTexture:)
            public func add(_ texture: any MTLTexture) { value.add(texture) }
            @objc(addHeap:)
            public func add(_ heap: any MTLHeap) { value.add(heap) }
            @objc(removeAllocation:)
            public func remove(_ allocation: any MTLAllocation) { value.remove(allocation) }
            @objc public func removeAll() { value.removeAll() }

            @objc(containsAllocation:)
            public func contains(_ allocation: any MTLAllocation) -> Bool {
                value.contains(allocation)
            }

            @objc public func commit() { value.commit() }
            @objc public func requestResidency() { value.requestResidency() }
            @objc public func endResidency() { value.endResidency() }
        }
    #endif

    @objc(TSWMetalResource)
    public final class TSWMetalResource: NSObject {
        let value: any MetalResource

        init(value: any MetalResource) {
            self.value = value
            super.init()
        }

        @objc public var metalResource: any MTLResource { value.metalResource }
        @objc public var allocatedSize: Int { value.allocatedSize }
        @objc public var storageMode: MTLStorageMode { value.storageMode }
        @objc public var cpuCacheMode: MTLCPUCacheMode { value.cpuCacheMode }
        @objc public var hazardTrackingMode: MTLHazardTrackingMode { value.hazardTrackingMode }
        @objc public var heap: (any MTLHeap)? { value.heap }

        @objc(setPurgeableState:)
        @discardableResult
        public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState {
            value.setPurgeableState(state)
        }
    }

    @objc(TSWMetalThermalState)
    public final class TSWMetalThermalState: NSObject {
        let value: MetalThermalState
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: Int) {
            switch rawValue {
            case 0:
                value = .nominal
                valid = true
            case 1:
                value = .fair
                valid = true
            case 2:
                value = .serious
                valid = true
            case 3:
                value = .critical
                valid = true
            default:
                value = .nominal
                valid = false
            }
            super.init()
        }

        init(value: MetalThermalState) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: Int {
            switch value {
            case .nominal: return 0
            case .fair: return 1
            case .serious: return 2
            case .critical: return 3
            }
        }

        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWMetalThermalState) -> Bool {
            value == other.value
        }

        @objc public static var nominal: TSWMetalThermalState { TSWMetalThermalState(value: .nominal) }
        @objc public static var fair: TSWMetalThermalState { TSWMetalThermalState(value: .fair) }
        @objc public static var serious: TSWMetalThermalState { TSWMetalThermalState(value: .serious) }
        @objc public static var critical: TSWMetalThermalState { TSWMetalThermalState(value: .critical) }
    }

    @objc(TSWMetalQualitySettings)
    public final class TSWMetalQualitySettings: NSObject {
        var value: MetalQualitySettings

        public override init() {
            value = MetalQualitySettings()
            super.init()
        }

        @objc(initWithShadowUpdateInterval:environmentRefreshInterval:uploadBudgetBytes:adaptsToDeviceConditions:)
        public init(
            shadowUpdateInterval: Int,
            environmentRefreshInterval: Int,
            uploadBudgetBytes: Int,
            adaptsToDeviceConditions: Bool,
        ) {
            value = MetalQualitySettings(
                shadowUpdateInterval: shadowUpdateInterval,
                environmentRefreshInterval: environmentRefreshInterval,
                uploadBudgetBytes: uploadBudgetBytes,
                adaptsToDeviceConditions: adaptsToDeviceConditions,
            )
            super.init()
        }

        init(value: MetalQualitySettings) {
            self.value = value
            super.init()
        }

        @objc public var shadowUpdateInterval: Int {
            get { value.shadowUpdateInterval }
            set { value.shadowUpdateInterval = newValue }
        }

        @objc public var environmentRefreshInterval: Int {
            get { value.environmentRefreshInterval }
            set { value.environmentRefreshInterval = newValue }
        }

        @objc public var uploadBudgetBytes: Int {
            get { value.uploadBudgetBytes }
            set { value.uploadBudgetBytes = newValue }
        }

        @objc public var adaptsToDeviceConditions: Bool {
            get { value.adaptsToDeviceConditions }
            set { value.adaptsToDeviceConditions = newValue }
        }

        @objc(equals:)
        public func equals(_ other: TSWMetalQualitySettings) -> Bool {
            value == other.value
        }
    }

    extension TSWRenderer {
        @objc(makeArgumentBufferWithArguments:bufferIndex:additionalLength:storageMode:error:)
        public func makeArgumentBuffer(
            arguments: [MTLArgumentDescriptor],
            bufferIndex: Int,
            additionalLength: Int,
            storageMode: MTLStorageMode,
        ) throws -> TSWMetalArgumentBuffer {
            let buffer = try renderer.makeArgumentBuffer(
                arguments: arguments,
                bufferIndex: bufferIndex,
                additionalLength: additionalLength,
                storageMode: storageMode,
            )
            return TSWMetalArgumentBuffer(value: buffer)
        }

        @objc(
            makeIndirectCommandBufferWithMaximumCommandCount:
            commandTypes:
            inheritPipelineState:
            inheritBuffers:
            maxVertexBufferBindCount:
            maxFragmentBufferBindCount:
            label:
            bufferIndex:
            error:
        )
        public func makeIndirectCommandBuffer(
            maximumCommandCount: Int,
            commandTypes: MTLIndirectCommandType,
            inheritPipelineState: Bool,
            inheritBuffers: Bool,
            maxVertexBufferBindCount: Int,
            maxFragmentBufferBindCount: Int,
            label: String?,
            bufferIndex: Int,
        ) throws -> TSWMetalIndirectCommandBuffer {
            let buffer = try renderer.makeIndirectCommandBuffer(
                maximumCommandCount: maximumCommandCount,
                commandTypes: commandTypes,
                inheritPipelineState: inheritPipelineState,
                inheritBuffers: inheritBuffers,
                maxVertexBufferBindCount: maxVertexBufferBindCount,
                maxFragmentBufferBindCount: maxFragmentBufferBindCount,
                label: label,
                bufferIndex: bufferIndex,
            )
            return TSWMetalIndirectCommandBuffer(value: buffer)
        }

        #if os(macOS) || os(iOS)
            @objc(makeResidencySetWithLabel:initialCapacity:error:)
            public func makeResidencySet(label: String?, initialCapacity: Int) throws -> TSWMetalResidencySet {
                let set = try renderer.makeResidencySet(label: label, initialCapacity: initialCapacity)
                return TSWMetalResidencySet(value: set)
            }

            @objc(attachResidencySet:)
            public func attachResidencySet(_ set: TSWMetalResidencySet) {
                renderer.attachResidencySet(set.value)
            }

            @objc(detachResidencySet:)
            public func detachResidencySet(_ set: TSWMetalResidencySet) {
                renderer.detachResidencySet(set.value)
            }
        #endif

        @objc public var qualitySettings: TSWMetalQualitySettings {
            get { TSWMetalQualitySettings(value: renderer.qualitySettings) }
            set { renderer.qualitySettings = newValue.value }
        }

        @objc public var effectiveQuality: TSWMetalQualitySettings {
            TSWMetalQualitySettings(value: renderer.effectiveQuality)
        }

        @objc public var onQualityChange: ((TSWMetalQualitySettings) -> Void)? {
            get {
                guard let handler = renderer.onQualityChange else { return nil }
                return { settings in
                    handler(settings.value)
                }
            }
            set {
                renderer.onQualityChange = newValue.map { handler in
                    { settings in
                        handler(TSWMetalQualitySettings(value: settings))
                    }
                }
            }
        }

        @objc(updateQualityWithThermalState:lowPowerMode:)
        public func updateQuality(thermalState: TSWMetalThermalState?, lowPowerMode: NSNumber?) {
            renderer.updateQuality(
                thermalState: thermalState?.value,
                lowPowerMode: lowPowerMode?.boolValue,
            )
        }
    }
#endif
