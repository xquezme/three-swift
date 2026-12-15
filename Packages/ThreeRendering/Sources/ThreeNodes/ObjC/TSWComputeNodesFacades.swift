#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeNodes

    @objc(TSWComputeScope)
    public final class TSWComputeScope: NSObject {
        let value: ComputeScope
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = ComputeScope(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .workgroup
                valid = false
            }
            super.init()
        }

        init(value: ComputeScope) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWComputeScope) -> Bool {
            value == other.value
        }
        @objc public static var workgroup: TSWComputeScope { TSWComputeScope(value: .workgroup) }
        @objc public static var storage: TSWComputeScope { TSWComputeScope(value: .storage) }
        @objc public static var texture: TSWComputeScope { TSWComputeScope(value: .texture) }
    }

    @objc(TSWAtomicMethod)
    public final class TSWAtomicMethod: NSObject {
        let value: AtomicMethod
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = AtomicMethod(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .atomicLoad
                valid = false
            }
            super.init()
        }

        init(value: AtomicMethod) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWAtomicMethod) -> Bool {
            value == other.value
        }
        @objc public static var atomicLoad: TSWAtomicMethod { TSWAtomicMethod(value: .atomicLoad) }
        @objc public static var atomicStore: TSWAtomicMethod { TSWAtomicMethod(value: .atomicStore) }
        @objc public static var atomicAdd: TSWAtomicMethod { TSWAtomicMethod(value: .atomicAdd) }
        @objc public static var atomicSub: TSWAtomicMethod { TSWAtomicMethod(value: .atomicSub) }
        @objc public static var atomicMax: TSWAtomicMethod { TSWAtomicMethod(value: .atomicMax) }
        @objc public static var atomicMin: TSWAtomicMethod { TSWAtomicMethod(value: .atomicMin) }
        @objc public static var atomicAnd: TSWAtomicMethod { TSWAtomicMethod(value: .atomicAnd) }
        @objc public static var atomicOr: TSWAtomicMethod { TSWAtomicMethod(value: .atomicOr) }
        @objc public static var atomicXor: TSWAtomicMethod { TSWAtomicMethod(value: .atomicXor) }
    }

    @objc(TSWComputeBuiltinName)
    public final class TSWComputeBuiltinName: NSObject {
        let value: ComputeBuiltinName
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = ComputeBuiltinName(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .localId
                valid = false
            }
            super.init()
        }

        init(value: ComputeBuiltinName) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWComputeBuiltinName) -> Bool {
            value == other.value
        }
        @objc public static var localId: TSWComputeBuiltinName { TSWComputeBuiltinName(value: .localId) }
        @objc public static var workgroupId: TSWComputeBuiltinName { TSWComputeBuiltinName(value: .workgroupId) }
        @objc public static var globalId: TSWComputeBuiltinName { TSWComputeBuiltinName(value: .globalId) }
        @objc public static var numWorkgroups: TSWComputeBuiltinName { TSWComputeBuiltinName(value: .numWorkgroups) }
        @objc public static var subgroupSize: TSWComputeBuiltinName { TSWComputeBuiltinName(value: .subgroupSize) }
    }

    @objc(TSWSubgroupMethod)
    public final class TSWSubgroupMethod: NSObject {
        let value: SubgroupMethod
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = SubgroupMethod(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .subgroupElect
                valid = false
            }
            super.init()
        }

        init(value: SubgroupMethod) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWSubgroupMethod) -> Bool {
            value == other.value
        }
        @objc public static var subgroupElect: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupElect) }
        @objc public static var subgroupBallot: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupBallot) }
        @objc public static var subgroupAdd: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupAdd) }
        @objc public static var subgroupInclusiveAdd: TSWSubgroupMethod {
            TSWSubgroupMethod(value: .subgroupInclusiveAdd)
        }
        @objc public static var subgroupExclusiveAdd: TSWSubgroupMethod {
            TSWSubgroupMethod(value: .subgroupExclusiveAdd)
        }
        @objc public static var subgroupMul: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupMul) }
        @objc public static var subgroupInclusiveMul: TSWSubgroupMethod {
            TSWSubgroupMethod(value: .subgroupInclusiveMul)
        }
        @objc public static var subgroupExclusiveMul: TSWSubgroupMethod {
            TSWSubgroupMethod(value: .subgroupExclusiveMul)
        }
        @objc public static var subgroupAnd: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupAnd) }
        @objc public static var subgroupOr: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupOr) }
        @objc public static var subgroupXor: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupXor) }
        @objc public static var subgroupMin: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupMin) }
        @objc public static var subgroupMax: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupMax) }
        @objc public static var subgroupAll: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupAll) }
        @objc public static var subgroupAny: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupAny) }
        @objc public static var subgroupBroadcastFirst: TSWSubgroupMethod {
            TSWSubgroupMethod(value: .subgroupBroadcastFirst)
        }
        @objc public static var subgroupBroadcast: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupBroadcast) }
        @objc public static var subgroupShuffle: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupShuffle) }
        @objc public static var subgroupShuffleXor: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupShuffleXor) }
        @objc public static var subgroupShuffleUp: TSWSubgroupMethod { TSWSubgroupMethod(value: .subgroupShuffleUp) }
        @objc public static var subgroupShuffleDown: TSWSubgroupMethod {
            TSWSubgroupMethod(value: .subgroupShuffleDown)
        }
    }

    /// Objective-C facade for StorageBufferAttribute.
    @objc(TSWStorageBufferAttribute) public final class TSWStorageBufferAttribute: NSObject {
        public let attribute: StorageBufferAttribute
        public init(_ attribute: StorageBufferAttribute) { self.attribute = attribute }
        @objc public init(count: Int, itemSize: Int) {
            attribute = StorageBufferAttribute(count: count, itemSize: itemSize)
        }
        @objc public var count: Int { attribute.count }
        @objc public var itemSize: Int { attribute.itemSize }
        @objc public var elementType: String { attribute.elementType }
        @objc public var byteStride: Int { attribute.byteStride }
        @objc public var version: Int { attribute.version }
        @objc public func uint32Values() -> [UInt32] { attribute.uint32Values() }
        @objc public func int32Values() -> [Int32] { attribute.int32Values() }
        @objc public func float32Values() -> [Float] { attribute.float32Values() }
    }

    /// Objective-C facade for StorageBufferNode.
    @objc(TSWStorageBufferNode) public final class TSWStorageBufferNode: NSObject {
        public let node: StorageBufferNode
        public init(_ node: StorageBufferNode) { self.node = node }
        @objc public init(count: Int, type: String) {
            node = StorageBufferNode(count: count, type: type)
        }
        @objc public var value: TSWStorageBufferAttribute { TSWStorageBufferAttribute(node.value) }
        @objc public var bufferType: String { node.bufferType }
        @objc public var bufferCount: Int { node.bufferCount }
        @objc public var isAtomic: Bool { node.isAtomic }
        @objc public var isStorageBufferNode: Bool { true }
        @objc public func toAtomic() -> TSWStorageBufferNode {
            node.toAtomic()
            return self
        }
        @objc public func toReadOnly() -> TSWStorageBufferNode {
            node.toReadOnly()
            return self
        }
        @objc public func element(index: Int) -> TSWStorageArrayElementNode {
            TSWStorageArrayElementNode(node.element(index))
        }
    }

    /// Objective-C facade for StorageArrayElementNode.
    @objc(TSWStorageArrayElementNode) public final class TSWStorageArrayElementNode: NSObject {
        public let node: StorageArrayElementNode
        public init(_ node: StorageArrayElementNode) { self.node = node }
        @objc public var storageBufferNode: TSWStorageBufferNode { TSWStorageBufferNode(node.storageBufferNode) }
        @objc public var isStorageArrayElementNode: Bool { true }
    }

    /// Objective-C facade for StorageTexture.
    @objc(TSWStorageTexture) public final class TSWStorageTexture: NSObject {
        public let texture: StorageTexture
        public init(_ texture: StorageTexture) { self.texture = texture }
        @objc public init(width: Int, height: Int) {
            texture = StorageTexture(width: width, height: height)
        }
        @objc public var storageWidth: Int { texture.storageWidth }
        @objc public var storageHeight: Int { texture.storageHeight }
        @objc public var isStorageTexture: Bool { true }
        @objc public var texels: [Float] { texture.texels }
    }

    /// Objective-C facade for StorageTextureNode.
    @objc(TSWStorageTextureNode) public final class TSWStorageTextureNode: NSObject {
        public let node: StorageTextureNode
        public init(_ node: StorageTextureNode) { self.node = node }
        @objc public var isStorageTextureNode: Bool { true }
        @objc public var mipLevel: Int { node.mipLevel }
        @objc public func toReadWrite() -> TSWStorageTextureNode {
            node.toReadWrite()
            return self
        }
        @objc public func toReadOnly() -> TSWStorageTextureNode {
            node.toReadOnly()
            return self
        }
        @objc public func toWriteOnly() -> TSWStorageTextureNode {
            node.toWriteOnly()
            return self
        }
        @objc public func setSampler(_ enabled: Bool) -> TSWStorageTextureNode {
            node.setSampler(enabled)
            return self
        }
    }

    /// Objective-C facade for WorkgroupInfoNode.
    @objc(TSWWorkgroupInfoNode) public final class TSWWorkgroupInfoNode: NSObject {
        public let node: WorkgroupInfoNode
        public init(_ node: WorkgroupInfoNode) { self.node = node }
        @objc public init(type: String, count: Int) {
            node = WorkgroupInfoNode(scope: .workgroup, bufferType: type, bufferCount: count)
        }
        @objc public var scope: TSWComputeScope { TSWComputeScope(value: node.scope) }
        @objc public var bufferType: String { node.bufferType }
        @objc public var bufferCount: Int { node.bufferCount }
        @objc public var isAtomic: Bool { node.isAtomic }
        @objc public var isWorkgroupInfoNode: Bool { true }
        @objc public func toAtomic() -> TSWWorkgroupInfoNode {
            node.toAtomic()
            return self
        }
        @objc public func setName(_ name: String) -> TSWWorkgroupInfoNode {
            node.setName(name)
            return self
        }
        @objc public func setScope(_ scope: TSWComputeScope) -> TSWWorkgroupInfoNode {
            node.setScope(scope.value)
            return self
        }
        @objc public func element(index: Int) -> TSWWorkgroupInfoElementNode {
            TSWWorkgroupInfoElementNode(node.element(index))
        }
    }

    /// Objective-C facade for WorkgroupInfoElementNode.
    @objc(TSWWorkgroupInfoElementNode) public final class TSWWorkgroupInfoElementNode: NSObject {
        public let node: WorkgroupInfoElementNode
        public init(_ node: WorkgroupInfoElementNode) { self.node = node }
        @objc public var workgroupInfoNode: TSWWorkgroupInfoNode { TSWWorkgroupInfoNode(node.workgroupInfoNode) }
        @objc public var isWorkgroupInfoElementNode: Bool { true }
    }

    /// Objective-C facade for AtomicFunctionNode.
    @objc(TSWAtomicFunctionNode) public final class TSWAtomicFunctionNode: NSObject {
        public let node: AtomicFunctionNode
        public init(_ node: AtomicFunctionNode) { self.node = node }
        @objc public var method: TSWAtomicMethod { TSWAtomicMethod(value: node.method) }
        @objc public var isAtomicFunctionNode: Bool { true }
    }

    /// Objective-C facade for BarrierNode.
    @objc(TSWBarrierNode) public final class TSWBarrierNode: NSObject {
        public let node: BarrierNode
        public init(_ node: BarrierNode) { self.node = node }
        @objc public init(scope: TSWComputeScope) { node = BarrierNode(scope.value) }
        @objc public var scope: TSWComputeScope { TSWComputeScope(value: node.scope) }
        @objc public var isBarrierNode: Bool { true }
    }

    /// Objective-C facade for ComputeBuiltinNode.
    @objc(TSWComputeBuiltinNode) public final class TSWComputeBuiltinNode: NSObject {
        public let node: ComputeBuiltinNode
        public init(_ node: ComputeBuiltinNode) { self.node = node }
        @objc public init(builtinName: TSWComputeBuiltinName, nodeType: String) {
            node = ComputeBuiltinNode(builtinName.value, nodeType)
        }
        @objc public var builtinName: TSWComputeBuiltinName { TSWComputeBuiltinName(value: node.builtinName) }
        @objc public func getBuiltinName() -> TSWComputeBuiltinName {
            TSWComputeBuiltinName(value: node.getBuiltinName())
        }
    }

    /// Objective-C facade for IndexNode.
    @objc(TSWIndexNode) public final class TSWIndexNode: NSObject {
        public let node: IndexNode
        public init(_ node: IndexNode) { self.node = node }
        @objc public init(scope: String) {
            node = IndexNode(IndexNode.Scope(rawValue: scope) ?? .instance)
        }
        @objc public var scope: String { node.scope.rawValue }
    }

    /// Objective-C facade for SubgroupFunctionNode.
    @objc(TSWSubgroupFunctionNode) public final class TSWSubgroupFunctionNode: NSObject {
        public let node: SubgroupFunctionNode
        public init(_ node: SubgroupFunctionNode) { self.node = node }
        @objc public var method: TSWSubgroupMethod { TSWSubgroupMethod(value: node.method) }
    }

    /// Objective-C facade for ComputeNodeError.
    @objc(TSWComputeNodeError) public final class TSWComputeNodeError: NSObject {
        public let message: String
        public init(message: String) { self.message = message }
        @objc public var errorDescription: String { message }
    }

    /// Objective-C facade for ComputeBindingDescription.
    @objc(TSWComputeBindingDescription) public final class TSWComputeBindingDescription: NSObject {
        public let descriptionValue: ComputeBindingDescription
        public init(_ description: ComputeBindingDescription) { self.descriptionValue = description }
        @objc public var name: String { descriptionValue.name }
        @objc public var index: Int { descriptionValue.index }
        @objc public var kind: String { descriptionValue.kind }
    }

    /// Objective-C facade for NodeComputeStorageBufferBinding.
    @objc(TSWNodeComputeStorageBufferBinding) public final class TSWNodeComputeStorageBufferBinding: NSObject {
        public let binding: NodeComputeStorageBufferBinding
        public init(_ binding: NodeComputeStorageBufferBinding) { self.binding = binding }
        @objc public var name: String { binding.name }
        @objc public var index: Int { binding.index }
        @objc public var elementType: String { binding.elementType }
        @objc public var isAtomic: Bool { binding.isAtomic }
        @objc public var node: TSWStorageBufferNode { TSWStorageBufferNode(binding.node) }
    }

    /// Objective-C facade for NodeComputeStorageTextureBinding.
    @objc(TSWNodeComputeStorageTextureBinding)
    public final class TSWNodeComputeStorageTextureBinding: NSObject {
        public let binding: NodeComputeStorageTextureBinding
        public init(_ binding: NodeComputeStorageTextureBinding) { self.binding = binding }
        @objc public var name: String { binding.name }
        @objc public var index: Int { binding.index }
        @objc public var access: String { binding.access }
        @objc public var node: TSWStorageTextureNode { TSWStorageTextureNode(binding.node) }
    }

    /// Objective-C facade for NodeComputeProgram.
    @objc(TSWNodeComputeProgram) public final class TSWNodeComputeProgram: NSObject {
        public let program: NodeComputeProgram
        public init(_ program: NodeComputeProgram) { self.program = program }
        @objc public var source: String { program.source }
        @objc public var functionName: String { program.functionName }
        @objc public var workgroupSize: [Int] { program.workgroupSize }
        @objc public var dispatchSize: [Int] { program.dispatchSize }
        @objc public var gridSize: [Int] { program.gridSize }
        @objc public var usesSubgroups: Bool { program.usesSubgroups }
        @objc public var storageBuffers: [TSWNodeComputeStorageBufferBinding] {
            program.storageBuffers.map { TSWNodeComputeStorageBufferBinding($0) }
        }
        @objc public var storageTextures: [TSWNodeComputeStorageTextureBinding] {
            program.storageTextures.map { TSWNodeComputeStorageTextureBinding($0) }
        }
    }

    /// Objective-C facade for ComputeNode.
    @objc(TSWComputeNode) public final class TSWComputeNode: NSObject {
        public let node: ComputeNode
        public init(_ node: ComputeNode) { self.node = node }
        @objc public var isComputeNode: Bool { true }
        @objc public var workgroupSize: [Int] { node.workgroupSize }
        @objc public var dispatchSize: [Int] { node.dispatchWorkgroups }
        @objc public var gridSize: [Int] { node.gridSize }
        @objc public var name: String { node.name }
        @objc public func setName(_ name: String) -> TSWComputeNode {
            node.setName(name)
            return self
        }
        @objc public func buildProgram() -> TSWNodeComputeProgram? {
            (try? node.buildComputeProgram()).map { TSWNodeComputeProgram($0) }
        }
        @objc public func executeOnCPU() -> Bool {
            do {
                try node.executeCPU()
                return true
            } catch {
                return false
            }
        }
    }

    /// Objective-C facade for ComputeCPUExecutor.
    @objc(TSWComputeCPUExecutor) public final class TSWComputeCPUExecutor: NSObject {
        @objc public static func execute(_ node: TSWComputeNode) -> Bool {
            do {
                try node.node.executeCPU()
                return true
            } catch {
                return false
            }
        }
    }

    extension TSWRenderer {
        @objc(computeNode:) public func compute(_ node: TSWComputeNode) -> Bool {
            do {
                try renderer.compute(node.node)
                return true
            } catch {
                return false
            }
        }
    }

    @objc(TSWNodeComputeScheduler)
    public final class TSWNodeComputeScheduler: NSObject {
        let value: any NodeComputeScheduler

        init(value: any NodeComputeScheduler) {
            self.value = value
            super.init()
        }

        @objc(initWithRenderer:)
        public convenience init(renderer: TSWRenderer) {
            self.init(value: renderer.renderer)
        }

        @objc(compute:error:)
        public func compute(_ computeNode: TSWComputeNode) throws {
            try value.compute(computeNode.node)
        }
    }

#endif
