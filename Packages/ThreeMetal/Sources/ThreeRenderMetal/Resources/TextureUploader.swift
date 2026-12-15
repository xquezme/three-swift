import CoreGraphics
import Dispatch
import Foundation
import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures
struct TextureGPUResource {
    let texture: any MTLTexture
    let samplerState: any MTLSamplerState
}

/// A sampled environment texture resource, optionally a cube map with prefiltered mips.
struct EnvironmentGPUResource {
    let texture: any MTLTexture
    let samplerState: any MTLSamplerState
    let isCube: Bool
    let mipLevelCount: Int

    var maxLod: Float {
        Float(Swift.max(0, mipLevelCount - 1))
    }
}

/// Identifies the texture state that a cached Metal texture and sampler were built from.
struct TextureSignature: Equatable, Sendable {
    let version: Int
    let sourceVersion: Int
    let width: Int
    let height: Int
    let type: TextureDataType
    let colorSpace: ColorSpace
    let flipY: Bool
    let premultiplyAlpha: Bool
    let generateMipmaps: Bool
    let wrapS: TextureWrapping
    let wrapT: TextureWrapping
    let magFilter: TextureFilter
    let minFilter: TextureFilter
    let anisotropy: Int
}

/// Uploads image-backed textures to RGBA8 Metal textures and builds matching sampler states.
final class TextureUploader {
    private let device: any MTLDevice
    private let engine: MetalGPUCommandEngine
    private let uploadBudget: MetalUploadBudget
    private var cache: [Int: Entry] = [:]
    private var cachedBytes = 0
    private var useClock: UInt64 = 0
    private let maximumCacheBytes: Int
    private var framebufferEntries: [Int: FramebufferEntry] = [:]
    private var renderTargetEntries: [Int: RenderTargetEntry] = [:]
    private var depthTargetEntries: [Int: RenderTargetEntry] = [:]
    private var cubeTargetEntries: [Int: CubeTargetEntry] = [:]
    private var environment2DCache: [Int: EnvironmentEntry] = [:]
    private var cubeImageCache: [Int: CubeImageEntry] = [:]
    private var environmentCachedBytes = 0
    private var whiteFallbackResource: TextureGPUResource?
    private final class Entry {
        let signature: TextureSignature
        let resource: TextureGPUResource
        weak var owner: Texture?
        var lastUse: UInt64
        let byteCost: Int

        init(
            signature: TextureSignature,
            resource: TextureGPUResource,
            owner: Texture,
            lastUse: UInt64,
            byteCost: Int,
        ) {
            self.signature = signature
            self.resource = resource
            self.owner = owner
            self.lastUse = lastUse
            self.byteCost = byteCost
        }
    }
    private final class FramebufferEntry {
        weak var owner: Texture?
        var texture: (any MTLTexture)?
        var signature: TextureSignature?
        var samplerState: (any MTLSamplerState)?

        init(owner: Texture) {
            self.owner = owner
        }
    }
    private final class EnvironmentEntry {
        let signature: TextureSignature
        let resource: EnvironmentGPUResource
        weak var owner: Texture?
        var lastUse: UInt64
        let byteCost: Int

        init(
            signature: TextureSignature,
            resource: EnvironmentGPUResource,
            owner: Texture,
            lastUse: UInt64,
            byteCost: Int,
        ) {
            self.signature = signature
            self.resource = resource
            self.owner = owner
            self.lastUse = lastUse
            self.byteCost = byteCost
        }
    }
    private final class CubeImageEntry {
        let signature: TextureSignature
        let resource: EnvironmentGPUResource
        weak var owner: Texture?
        var lastUse: UInt64
        let byteCost: Int

        init(
            signature: TextureSignature,
            resource: EnvironmentGPUResource,
            owner: Texture,
            lastUse: UInt64,
            byteCost: Int,
        ) {
            self.signature = signature
            self.resource = resource
            self.owner = owner
            self.lastUse = lastUse
            self.byteCost = byteCost
        }
    }
    private final class RenderTargetEntry {
        weak var target: MetalRenderTarget?
        var signature: TextureSignature?
        var samplerState: (any MTLSamplerState)?

        init(target: MetalRenderTarget) {
            self.target = target
        }
    }
    private final class CubeTargetEntry {
        weak var target: MetalCubeRenderTarget?
        var signature: TextureSignature?
        var samplerState: (any MTLSamplerState)?

        init(target: MetalCubeRenderTarget) {
            self.target = target
        }
    }

    init(context: MetalContext) {
        device = context.device
        engine = context.engine
        uploadBudget = context.uploadBudget
        let workingSet = Int(clamping: context.device.recommendedMaxWorkingSetSize / 4)
        maximumCacheBytes = Swift.max(64 * 1024 * 1024, Swift.min(512 * 1024 * 1024, workingSet))
    }

    var cachedCount: Int { cache.count }

    func register(renderTarget: MetalRenderTarget) {
        let id = renderTarget.texture.id
        if let entry = renderTargetEntries[id], entry.target === renderTarget {
            return
        }
        renderTargetEntries[id] = RenderTargetEntry(target: renderTarget)
        if let depthTexture = renderTarget.depthTextureView {
            depthTargetEntries[depthTexture.id] = RenderTargetEntry(target: renderTarget)
        }
    }

    func register(cubeTarget: MetalCubeRenderTarget) {
        let id = cubeTarget.texture.id
        if let entry = cubeTargetEntries[id], entry.target === cubeTarget {
            return
        }
        cubeTargetEntries[id] = CubeTargetEntry(target: cubeTarget)
    }

    /// Returns the sampled cube resource for a registered PMREM target or image cube texture.
    func cubeResource(for texture: Texture) -> EnvironmentGPUResource? {
        if let entry = cubeTargetEntries[texture.id] {
            if let target = entry.target {
                if let cubeTexture = target.cubeTexture {
                    let signature = Self.signature(
                        for: texture,
                        width: target.width,
                        height: target.width,
                    )
                    if entry.signature != signature || entry.samplerState == nil {
                        guard
                            let sampler = makeSamplerState(
                                texture: texture,
                                hasMipmaps: target.mipLevelCount > 1,
                            )
                        else {
                            return nil
                        }
                        entry.signature = signature
                        entry.samplerState = sampler
                    }
                    guard let samplerState = entry.samplerState else { return nil }
                    return EnvironmentGPUResource(
                        texture: cubeTexture,
                        samplerState: samplerState,
                        isCube: true,
                        mipLevelCount: target.mipLevelCount,
                    )
                }
            }
            cubeTargetEntries.removeValue(forKey: texture.id)
        }
        guard let cubeTexture = texture as? CubeTexture else { return nil }
        return uploadCubeTexture(cubeTexture)
    }

    /// Returns a sampled environment resource for an equirectangular or 2D texture.
    func environment2DResource(for texture: Texture) -> EnvironmentGPUResource? {
        switch texture.type {
        case .float, .halfFloat:
            let width = texture.width
            let height = texture.height
            guard width > 0, height > 0 else { return nil }
            let signature = Self.signature(for: texture, width: width, height: height)
            if let entry = environment2DCache[texture.id], entry.signature == signature {
                entry.lastUse = nextUseClock()
                return entry.resource
            }
            guard
                let halves = Self.floatHalves(
                    from: texture,
                    width: width,
                    height: height,
                    flipY: texture.flipY,
                    premultiplyAlpha: texture.premultiplyAlpha,
                )
            else {
                return nil
            }
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .rgba16Float,
                width: width,
                height: height,
                mipmapped: false,
            )
            descriptor.usage = .shaderRead
            descriptor.storageMode = .shared
            guard let metalTexture = device.makeTexture(descriptor: descriptor) else {
                return nil
            }
            halves.withUnsafeBytes { raw in
                guard let baseAddress = raw.baseAddress else { return }
                metalTexture.replace(
                    region: MTLRegionMake2D(0, 0, width, height),
                    mipmapLevel: 0,
                    withBytes: baseAddress,
                    bytesPerRow: width * 8,
                )
            }
            guard let sampler = makeSamplerState(texture: texture, hasMipmaps: false) else {
                return nil
            }
            RenderDiagnostics.recordTextureUpload()
            let resource = EnvironmentGPUResource(
                texture: metalTexture,
                samplerState: sampler,
                isCube: false,
                mipLevelCount: 1,
            )
            if let previous = environment2DCache[texture.id] {
                environmentCachedBytes -= previous.byteCost
            }
            let byteCost = Swift.max(1, metalTexture.allocatedSize)
            environment2DCache[texture.id] = EnvironmentEntry(
                signature: signature,
                resource: resource,
                owner: texture,
                lastUse: nextUseClock(),
                byteCost: byteCost,
            )
            environmentCachedBytes += byteCost
            evictEnvironmentIfNeeded(keepingTexture: texture.id)
            return resource
        default:
            guard let uploaded = upload(texture) else { return nil }
            return EnvironmentGPUResource(
                texture: uploaded.texture,
                samplerState: uploaded.samplerState,
                isCube: false,
                mipLevelCount: uploaded.texture.mipmapLevelCount,
            )
        }
    }

    /// Copies the active framebuffer into a texture backed by a Metal texture resource.
    ///
    /// The destination texture is cached by texture identity and rebuilt when its dimensions
    /// or pixel format change. The copy and mipmap generation run on the renderer command queue.
    @discardableResult
    func copyFramebuffer(
        to texture: Texture,
        source: any MTLTexture,
        position: Vector2?,
        level: Int,
    ) -> Bool {
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return false }
        let wantsMipmaps = level == 0 && texture.generateMipmaps && texture.minFilter.isMipmapped
        let mipLevelCount = wantsMipmaps ? 1 + Int(log2(Float(Swift.max(width, height)))) : 1
        let pixelFormat = source.pixelFormat
        let entry = framebufferEntries[texture.id] ?? FramebufferEntry(owner: texture)
        let needsTexture =
            entry.texture == nil
            || entry.texture?.width != width
            || entry.texture?.height != height
            || entry.texture?.pixelFormat != pixelFormat
            || entry.texture?.mipmapLevelCount != mipLevelCount
            || entry.texture?.storageMode != .private
        if needsTexture {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: pixelFormat,
                width: width,
                height: height,
                mipmapped: mipLevelCount > 1,
            )
            descriptor.mipmapLevelCount = mipLevelCount
            descriptor.usage = .shaderRead
            descriptor.storageMode = .private
            guard let created = device.makeTexture(descriptor: descriptor) else { return false }
            entry.texture = created
            entry.signature = nil
            entry.samplerState = nil
            framebufferEntries[texture.id] = entry
        }
        guard let destination = entry.texture else {
            return false
        }
        let levelScale = Swift.max(1, 1 << Swift.min(level, 30))
        let copyWidth = Swift.max(1, Swift.min(width / levelScale, source.width))
        let copyHeight = Swift.max(1, Swift.min(height / levelScale, source.height))
        let originX = Swift.min(Swift.max(0, Int(position?.x ?? 0)), Swift.max(0, source.width - copyWidth))
        let originY = Swift.min(Swift.max(0, Int(position?.y ?? 0)), Swift.max(0, source.height - copyHeight))
        let destinationLevel = Swift.min(Swift.max(0, level), destination.mipmapLevelCount - 1)
        var blits: [MetalBlitCommand] = [
            .copyTextureToTexture(
                from: UncheckedSendable(source),
                sourceSlice: 0,
                sourceLevel: 0,
                sourceOrigin: MTLOrigin(x: originX, y: originY, z: 0),
                sourceSize: MTLSize(width: copyWidth, height: copyHeight, depth: 1),
                to: UncheckedSendable(destination),
                destinationSlice: 0,
                destinationLevel: destinationLevel,
                destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            )
        ]
        if wantsMipmaps, level == 0 {
            blits.append(.generateMipmaps(UncheckedSendable(destination)))
        }
        engine.submit(MetalRenderPacket(passes: [], blits: blits))
        return true
    }

    func upload(_ texture: Texture) -> TextureGPUResource? {
        if let entry = framebufferEntries[texture.id] {
            let width = texture.width
            let height = texture.height
            if let framebuffer = entry.texture,
                framebuffer.width == width,
                framebuffer.height == height
            {
                let signature = Self.signature(for: texture, width: width, height: height)
                if entry.signature != signature || entry.samplerState == nil {
                    guard
                        let sampler = makeSamplerState(
                            texture: texture,
                            hasMipmaps: framebuffer.mipmapLevelCount > 1,
                        )
                    else {
                        return nil
                    }
                    entry.signature = signature
                    entry.samplerState = sampler
                }
                guard let samplerState = entry.samplerState else { return nil }
                return TextureGPUResource(texture: framebuffer, samplerState: samplerState)
            }
            framebufferEntries.removeValue(forKey: texture.id)
        }
        if let entry = depthTargetEntries[texture.id] {
            if let target = entry.target, let depth = target.depthTexture {
                let signature = Self.signature(
                    for: texture,
                    width: texture.width,
                    height: texture.height,
                )
                if entry.signature != signature || entry.samplerState == nil {
                    guard let sampler = makeSamplerState(texture: texture, hasMipmaps: false) else { return nil }
                    entry.signature = signature
                    entry.samplerState = sampler
                }
                guard let samplerState = entry.samplerState else { return nil }
                return TextureGPUResource(texture: depth, samplerState: samplerState)
            }
            depthTargetEntries.removeValue(forKey: texture.id)
        }
        if let entry = renderTargetEntries[texture.id] {
            if let target = entry.target, let colorTexture = target.colorTexture {
                let signature = Self.signature(
                    for: texture,
                    width: texture.width,
                    height: texture.height,
                )
                if entry.signature != signature || entry.samplerState == nil {
                    let hasMipmaps = target.generateMipmaps && texture.minFilter.isMipmapped
                    guard
                        let sampler = makeSamplerState(
                            texture: texture,
                            hasMipmaps: hasMipmaps,
                        )
                    else {
                        return nil
                    }
                    entry.signature = signature
                    entry.samplerState = sampler
                }
                guard let samplerState = entry.samplerState else { return nil }
                return TextureGPUResource(texture: colorTexture, samplerState: samplerState)
            }
            renderTargetEntries.removeValue(forKey: texture.id)
        }

        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return nil }
        let signature = Self.signature(for: texture, width: width, height: height)
        if let entry = cache[texture.id], entry.signature == signature {
            entry.lastUse = nextUseClock()
            return entry.resource
        }

        let wantsMipmaps = texture.generateMipmaps && texture.minFilter.isMipmapped
        let mipLevelCount =
            wantsMipmaps
            ? 1 + Int(log2(Float(Swift.max(width, height))))
            : 1
        let uploadBytes = width * height * 4 * (wantsMipmaps ? 4 / 3 : 1)
        guard uploadBudget.request(uploadBytes) else { return nil }
        let pixelFormat: MTLPixelFormat =
            texture.colorSpace == SRGBColorSpace
            ? .rgba8Unorm_srgb
            : .rgba8Unorm

        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: pixelFormat,
            width: width,
            height: height,
            mipmapped: mipLevelCount > 1,
        )
        descriptor.mipmapLevelCount = mipLevelCount
        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared
        guard let metalTexture = device.makeTexture(descriptor: descriptor) else {
            return nil
        }
        if !Self.uploadDirectRGBA8(
            from: texture.image,
            flipY: texture.flipY,
            premultiplyAlpha: texture.premultiplyAlpha,
            width: width,
            height: height,
            into: metalTexture,
        ) {
            guard
                let pixels = Self.rgba8Pixels(
                    from: texture,
                    width: width,
                    height: height,
                    flipY: texture.flipY,
                    premultiplyAlpha: texture.premultiplyAlpha,
                )
            else {
                return nil
            }
            pixels.withUnsafeBytes { raw in
                guard let baseAddress = raw.baseAddress else { return }
                metalTexture.replace(
                    region: MTLRegionMake2D(0, 0, width, height),
                    mipmapLevel: 0,
                    withBytes: baseAddress,
                    bytesPerRow: width * 4,
                )
            }
        }

        var generatedMipmaps = false
        if mipLevelCount > 1 {
            engine.submit(
                MetalRenderPacket(
                    passes: [],
                    blits: [.generateMipmaps(UncheckedSendable(metalTexture))],
                )
            )
            generatedMipmaps = true
        }

        guard
            let sampler = makeSamplerState(
                texture: texture,
                hasMipmaps: generatedMipmaps,
            )
        else {
            return nil
        }
        RenderDiagnostics.recordTextureUpload()
        let resource = TextureGPUResource(texture: metalTexture, samplerState: sampler)
        let byteCost = Swift.max(1, metalTexture.allocatedSize)
        if let previous = cache[texture.id] {
            cachedBytes -= previous.byteCost
        }
        cache[texture.id] = Entry(
            signature: signature,
            resource: resource,
            owner: texture,
            lastUse: nextUseClock(),
            byteCost: byteCost,
        )
        cachedBytes += byteCost
        evictIfNeeded(limit: maximumCacheBytes, keeping: texture.id)
        return resource
    }

    func whiteFallback() -> TextureGPUResource? {
        if let whiteFallbackResource {
            return whiteFallbackResource
        }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: 1,
            height: 1,
            mipmapped: false,
        )
        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            return nil
        }
        let pixel: [UInt8] = [255, 255, 255, 255]
        pixel.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            texture.replace(
                region: MTLRegionMake2D(0, 0, 1, 1),
                mipmapLevel: 0,
                withBytes: baseAddress,
                bytesPerRow: 4,
            )
        }
        let samplerDescriptor = MTLSamplerDescriptor()
        samplerDescriptor.minFilter = .linear
        samplerDescriptor.magFilter = .linear
        samplerDescriptor.mipFilter = .notMipmapped
        samplerDescriptor.sAddressMode = .clampToEdge
        samplerDescriptor.tAddressMode = .clampToEdge
        samplerDescriptor.normalizedCoordinates = true
        guard let sampler = device.makeSamplerState(descriptor: samplerDescriptor) else {
            return nil
        }
        let resource = TextureGPUResource(texture: texture, samplerState: sampler)
        whiteFallbackResource = resource
        return resource
    }

    func trim(aggressive: Bool = false) {
        for (key, entry) in cache where entry.owner == nil {
            cachedBytes -= entry.byteCost
            cache.removeValue(forKey: key)
        }
        framebufferEntries = framebufferEntries.filter { $0.value.owner != nil }
        renderTargetEntries = renderTargetEntries.filter { $0.value.target != nil }
        depthTargetEntries = depthTargetEntries.filter { $0.value.target != nil }
        cubeTargetEntries = cubeTargetEntries.filter { $0.value.target != nil }
        for (key, entry) in environment2DCache where entry.owner == nil {
            environmentCachedBytes -= entry.byteCost
            environment2DCache.removeValue(forKey: key)
        }
        for (key, entry) in cubeImageCache where entry.owner == nil {
            environmentCachedBytes -= entry.byteCost
            cubeImageCache.removeValue(forKey: key)
        }
        let limit = aggressive ? maximumCacheBytes / 2 : maximumCacheBytes
        evictIfNeeded(limit: limit, keeping: nil)
        evictEnvironment(limit: limit, keepingTexture: nil)
    }

    private func nextUseClock() -> UInt64 {
        useClock &+= 1
        return useClock
    }

    private func evictIfNeeded(limit: Int, keeping: Int?) {
        guard cachedBytes > limit, cache.count > 1 else { return }
        let candidates =
            cache
            .filter { $0.key != keeping }
            .sorted { $0.value.lastUse < $1.value.lastUse }
        for candidate in candidates where cachedBytes > limit {
            cachedBytes -= candidate.value.byteCost
            cache.removeValue(forKey: candidate.key)
        }
    }

    private func evictEnvironmentIfNeeded(keepingTexture: Int?) {
        evictEnvironment(limit: maximumCacheBytes, keepingTexture: keepingTexture)
    }

    private func evictEnvironment(limit: Int, keepingTexture: Int?) {
        guard environmentCachedBytes > limit,
            environment2DCache.count + cubeImageCache.count > 1
        else { return }
        struct Candidate: Sendable {
            let isCube: Bool
            let key: Int
            let lastUse: UInt64
            let byteCost: Int
        }
        var candidates: [Candidate] = []
        candidates.reserveCapacity(environment2DCache.count + cubeImageCache.count)
        for (key, entry) in environment2DCache where key != keepingTexture {
            candidates.append(Candidate(isCube: false, key: key, lastUse: entry.lastUse, byteCost: entry.byteCost))
        }
        for (key, entry) in cubeImageCache where key != keepingTexture {
            candidates.append(Candidate(isCube: true, key: key, lastUse: entry.lastUse, byteCost: entry.byteCost))
        }
        candidates.sort { $0.lastUse < $1.lastUse }
        for candidate in candidates where environmentCachedBytes > limit {
            if candidate.isCube {
                cubeImageCache.removeValue(forKey: candidate.key)
            } else {
                environment2DCache.removeValue(forKey: candidate.key)
            }
            environmentCachedBytes -= candidate.byteCost
        }
    }

    func invalidateAll() {
        cache.removeAll()
        cachedBytes = 0
        framebufferEntries.removeAll()
        renderTargetEntries.removeAll()
        depthTargetEntries.removeAll()
        cubeTargetEntries.removeAll()
        environment2DCache.removeAll()
        cubeImageCache.removeAll()
        environmentCachedBytes = 0
    }

    private static func signature(for texture: Texture, width: Int, height: Int) -> TextureSignature {
        TextureSignature(
            version: texture.version,
            sourceVersion: texture.source.version,
            width: width,
            height: height,
            type: texture.type,
            colorSpace: texture.colorSpace,
            flipY: texture.flipY,
            premultiplyAlpha: texture.premultiplyAlpha,
            generateMipmaps: texture.generateMipmaps,
            wrapS: texture.wrapS,
            wrapT: texture.wrapT,
            magFilter: texture.magFilter,
            minFilter: texture.minFilter,
            anisotropy: texture.anisotropy,
        )
    }

    private func makeSamplerState(
        texture: Texture,
        hasMipmaps: Bool,
    ) -> (any MTLSamplerState)? {
        let descriptor = MTLSamplerDescriptor()
        descriptor.minFilter = Self.minMagFilter(texture.minFilter)
        descriptor.magFilter = Self.minMagFilter(texture.magFilter)
        descriptor.mipFilter = hasMipmaps ? Self.mipFilter(texture.minFilter) : .notMipmapped
        descriptor.sAddressMode = Self.addressMode(texture.wrapS)
        descriptor.tAddressMode = Self.addressMode(texture.wrapT)
        descriptor.normalizedCoordinates = true
        let anisotropy = Swift.min(Swift.max(1, texture.anisotropy), 16)
        if anisotropy > 1 {
            descriptor.maxAnisotropy = anisotropy
        }
        return device.makeSamplerState(descriptor: descriptor)
    }

    private static func minMagFilter(_ filter: TextureFilter) -> MTLSamplerMinMagFilter {
        switch filter {
        case .nearest, .nearestMipmapNearest, .nearestMipmapLinear:
            return .nearest
        case .linear, .linearMipmapNearest, .linearMipmapLinear:
            return .linear
        }
    }

    private static func mipFilter(_ filter: TextureFilter) -> MTLSamplerMipFilter {
        switch filter {
        case .nearest, .linear:
            return .notMipmapped
        case .nearestMipmapNearest, .linearMipmapNearest:
            return .nearest
        case .nearestMipmapLinear, .linearMipmapLinear:
            return .linear
        }
    }

    private static func addressMode(_ wrapping: TextureWrapping) -> MTLSamplerAddressMode {
        switch wrapping {
        case .repeatMode:
            return .repeat
        case .clampToEdge:
            return .clampToEdge
        case .mirroredRepeat:
            return .mirrorRepeat
        }
    }
    private static func uploadDirectRGBA8(
        from image: ImageSource?,
        flipY: Bool,
        premultiplyAlpha: Bool,
        width: Int,
        height: Int,
        into metalTexture: any MTLTexture,
    ) -> Bool {
        withDirectRGBA8Bytes(
            from: image,
            flipY: flipY,
            premultiplyAlpha: premultiplyAlpha,
            width: width,
            height: height,
        ) { baseAddress in
            metalTexture.replace(
                region: MTLRegionMake2D(0, 0, width, height),
                mipmapLevel: 0,
                withBytes: baseAddress,
                bytesPerRow: width * 4,
            )
        }
    }
    private static func withDirectRGBA8Bytes(
        from image: ImageSource?,
        flipY: Bool,
        premultiplyAlpha: Bool,
        width: Int,
        height: Int,
        _ body: (UnsafeRawPointer) -> Void,
    ) -> Bool {
        guard !flipY, !premultiplyAlpha, let image else { return false }
        let pixelBytes = width * height * 4
        guard width > 0, height > 0, pixelBytes > 0 else { return false }
        switch image {
        case .data(let data, let imageWidth, let imageHeight, let depth):
            guard imageWidth == width, imageHeight == height, depth <= 1, data.count == pixelBytes else {
                return false
            }
            return data.withUnsafeBytes { raw in
                guard let baseAddress = raw.baseAddress else { return false }
                body(baseAddress)
                return true
            }
        case .typedArray(let array, let imageWidth, let imageHeight, let depth):
            guard let array,
                imageWidth == width,
                imageHeight == height,
                depth <= 1,
                array.kind == .uint8 || array.kind == .uint8Clamped,
                array.length == pixelBytes
            else {
                return false
            }
            var uploaded = false
            array.withRawBytes { raw in
                guard let baseAddress = raw.baseAddress else { return }
                body(baseAddress)
                uploaded = true
            }
            return uploaded
        default:
            return false
        }
    }
    private static func rgba8Pixels(
        from texture: Texture,
        width: Int,
        height: Int,
        flipY: Bool,
        premultiplyAlpha: Bool,
    ) -> [UInt8]? {
        guard let image = texture.image,
            let straight = Self.straightPixels(from: image)
        else { return nil }
        guard straight.count == width * height * 4 else { return nil }
        var result = straight
        if premultiplyAlpha {
            Self.premultiply(&result, pixelCount: width * height)
        }
        if flipY {
            Self.flipRows(&result, width: width, height: height)
        }
        return result
    }
    private static func straightPixels(from image: ImageSource) -> [UInt8]? {
        switch image {
        case .cgImage(let image):
            return Self.straightPixels(from: image)
        case .canvas(let canvas):
            guard let image = canvas.cgImage else { return nil }
            return Self.straightPixels(from: image)
        case .data(let data, let dataWidth, let dataHeight, let depth):
            return Self.straightPixels(from: data, width: dataWidth, height: dataHeight, depth: depth)
        case .typedArray(let array, let arrayWidth, let arrayHeight, let depth):
            return Self.straightPixels(from: array, width: arrayWidth, height: arrayHeight, depth: depth)
        case .pixelBuffer, .dimensions, .video, .images, .compressedCube:
            return nil
        }
    }

    private func uploadCubeTexture(_ texture: CubeTexture) -> EnvironmentGPUResource? {
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return nil }
        let signature = Self.signature(for: texture, width: width, height: height)
        if let entry = cubeImageCache[texture.id], entry.signature == signature {
            entry.lastUse = nextUseClock()
            return entry.resource
        }
        let images = texture.images
        guard images.count == 6 else { return nil }
        let wantsMipmaps = texture.generateMipmaps && texture.minFilter.isMipmapped
        let mipLevelCount = wantsMipmaps ? 1 + Int(log2(Float(Swift.max(width, height)))) : 1
        let uploadBytes = width * height * 4 * 6 * (wantsMipmaps ? 4 / 3 : 1)
        guard uploadBudget.request(uploadBytes) else { return nil }
        let pixelFormat: MTLPixelFormat =
            texture.colorSpace == SRGBColorSpace
            ? .rgba8Unorm_srgb
            : .rgba8Unorm
        let descriptor = MTLTextureDescriptor.textureCubeDescriptor(
            pixelFormat: pixelFormat,
            size: width,
            mipmapped: mipLevelCount > 1,
        )
        descriptor.mipmapLevelCount = mipLevelCount
        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared
        guard let metalTexture = device.makeTexture(descriptor: descriptor) else {
            return nil
        }
        for (face, image) in images.enumerated() {
            let uploaded = Self.withDirectRGBA8Bytes(
                from: image,
                flipY: texture.flipY,
                premultiplyAlpha: texture.premultiplyAlpha,
                width: width,
                height: height,
            ) { baseAddress in
                metalTexture.replace(
                    region: MTLRegionMake2D(0, 0, width, height),
                    mipmapLevel: 0,
                    slice: face,
                    withBytes: baseAddress,
                    bytesPerRow: width * 4,
                    bytesPerImage: width * height * 4,
                )
            }
            if uploaded { continue }
            guard let straight = Self.straightPixels(from: image),
                straight.count == width * height * 4
            else { return nil }
            var pixels = straight
            if texture.premultiplyAlpha {
                Self.premultiply(&pixels, pixelCount: width * height)
            }
            if texture.flipY {
                Self.flipRows(&pixels, width: width, height: height)
            }
            pixels.withUnsafeBytes { raw in
                guard let baseAddress = raw.baseAddress else { return }
                metalTexture.replace(
                    region: MTLRegionMake2D(0, 0, width, height),
                    mipmapLevel: 0,
                    slice: face,
                    withBytes: baseAddress,
                    bytesPerRow: width * 4,
                    bytesPerImage: width * height * 4,
                )
            }
        }
        var generatedMipmaps = false
        if mipLevelCount > 1 {
            engine.submit(
                MetalRenderPacket(
                    passes: [],
                    blits: [.generateMipmaps(UncheckedSendable(metalTexture))],
                )
            )
            generatedMipmaps = true
        }
        guard
            let sampler = makeSamplerState(
                texture: texture,
                hasMipmaps: generatedMipmaps,
            )
        else {
            return nil
        }
        RenderDiagnostics.recordTextureUpload()
        let resource = EnvironmentGPUResource(
            texture: metalTexture,
            samplerState: sampler,
            isCube: true,
            mipLevelCount: generatedMipmaps ? mipLevelCount : 1,
        )
        if let previous = cubeImageCache[texture.id] {
            environmentCachedBytes -= previous.byteCost
        }
        let byteCost = Swift.max(1, metalTexture.allocatedSize)
        cubeImageCache[texture.id] = CubeImageEntry(
            signature: signature,
            resource: resource,
            owner: texture,
            lastUse: nextUseClock(),
            byteCost: byteCost,
        )
        environmentCachedBytes += byteCost
        evictEnvironmentIfNeeded(keepingTexture: texture.id)
        return resource
    }

    private static func halfBits(_ value: Float) -> UInt16 {
        let clamped = Swift.min(Swift.max(value, -65504), 65504)
        return Float16(clamped).bitPattern
    }
    private static func floatHalves(
        from texture: Texture,
        width: Int,
        height: Int,
        flipY: Bool,
        premultiplyAlpha: Bool,
    ) -> [UInt16]? {
        guard let image = texture.image else { return nil }
        let pixelCount = width * height
        guard pixelCount > 0 else { return nil }
        var sourceFloats: [Float]?
        var components = 0

        switch image {
        case .typedArray(let array, let imageWidth, let imageHeight, let depth):
            guard let array, imageWidth == width, imageHeight == height, depth <= 1 else {
                return nil
            }
            guard array.length % pixelCount == 0 else { return nil }
            components = array.length / pixelCount
            guard components == 3 || components == 4 else { return nil }
            if texture.type == .halfFloat && array.kind == .uint16 {
                let bytes = array.rawBytes()
                let floatCount = bytes.count / 2
                var floats = [Float](repeating: 0, count: floatCount)
                for index in 0..<floatCount {
                    let bits = UInt16(bytes[index * 2]) | (UInt16(bytes[index * 2 + 1]) << 8)
                    floats[index] = Float(Float16(bitPattern: bits))
                }
                sourceFloats = floats
            } else {
                sourceFloats = array.float32Array()
            }
        case .data(let data, let imageWidth, let imageHeight, let depth):
            guard imageWidth == width, imageHeight == height, depth <= 1 else { return nil }
            let bytes = [UInt8](data)
            if texture.type == .halfFloat {
                guard bytes.count % 2 == 0 else { return nil }
                let elementCount = bytes.count / 2
                guard elementCount % pixelCount == 0 else { return nil }
                components = elementCount / pixelCount
                guard components == 3 || components == 4 else { return nil }
                var floats = [Float](repeating: 0, count: elementCount)
                for index in 0..<elementCount {
                    let low = UInt16(bytes[index * 2])
                    let high = UInt16(bytes[index * 2 + 1]) << 8
                    floats[index] = Float(Float16(bitPattern: low | high))
                }
                sourceFloats = floats
            } else {
                guard bytes.count % 4 == 0 else { return nil }
                let elementCount = bytes.count / 4
                guard elementCount % pixelCount == 0 else { return nil }
                components = elementCount / pixelCount
                guard components == 3 || components == 4 else { return nil }
                var floats = [Float](repeating: 0, count: elementCount)
                for index in 0..<elementCount {
                    let offset = index * 4
                    let raw =
                        UInt32(bytes[offset])
                        | (UInt32(bytes[offset + 1]) << 8)
                        | (UInt32(bytes[offset + 2]) << 16)
                        | (UInt32(bytes[offset + 3]) << 24)
                    floats[index] = Float(bitPattern: raw)
                }
                sourceFloats = floats
            }
        default:
            return nil
        }

        guard let source = sourceFloats else { return nil }
        var halves = [UInt16](repeating: 0, count: pixelCount * 4)
        for y in 0..<height {
            let sourceRow = y * width
            let destinationRow = (flipY ? height - 1 - y : y) * width
            for x in 0..<width {
                let sourceIndex = (sourceRow + x) * components
                var r = source[sourceIndex]
                var g = source[sourceIndex + 1]
                var b = source[sourceIndex + 2]
                let a = components == 4 ? source[sourceIndex + 3] : 1
                if premultiplyAlpha {
                    r *= a
                    g *= a
                    b *= a
                }
                let destination = (destinationRow + x) * 4
                halves[destination] = halfBits(r)
                halves[destination + 1] = halfBits(g)
                halves[destination + 2] = halfBits(b)
                halves[destination + 3] = halfBits(a)
            }
        }
        return halves
    }

    private static func straightPixels(from image: CGImage) -> [UInt8]? {
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else { return nil }
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            return nil
        }
        let ok: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard
                let context = CGContext(
                    data: buffer.baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: width * 4,
                    space: colorSpace,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                )
            else {
                return false
            }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard ok else { return nil }
        unpremultiply(&pixels, pixelCount: width * height)
        return pixels
    }

    private static func straightPixels(from data: Data, width: Int, height: Int, depth: Int) -> [UInt8]? {
        guard width > 0, height > 0, depth <= 1 else { return nil }
        let pixelCount = width * height
        if data.count == pixelCount * 4 {
            return [UInt8](data)
        }
        if data.count == pixelCount * 3 {
            let bytes = [UInt8](data)
            var pixels = [UInt8](repeating: 255, count: pixelCount * 4)
            for index in 0..<pixelCount {
                pixels[index * 4] = bytes[index * 3]
                pixels[index * 4 + 1] = bytes[index * 3 + 1]
                pixels[index * 4 + 2] = bytes[index * 3 + 2]
            }
            return pixels
        }
        return nil
    }

    private static func straightPixels(from array: TypedArray?, width: Int, height: Int, depth: Int) -> [UInt8]? {
        guard let array, width > 0, height > 0, depth <= 1 else { return nil }
        let pixelCount = width * height
        switch array.kind {
        case .uint8, .uint8Clamped:
            let values = array.rawBytes()
            if values.count == pixelCount * 4 {
                return values
            }
            if values.count == pixelCount * 3 {
                var pixels = [UInt8](repeating: 255, count: pixelCount * 4)
                for index in 0..<pixelCount {
                    pixels[index * 4] = values[index * 3]
                    pixels[index * 4 + 1] = values[index * 3 + 1]
                    pixels[index * 4 + 2] = values[index * 3 + 2]
                }
                return pixels
            }
        case .float32:
            let values = array.float32Array()
            if values.count == pixelCount * 4 {
                return values.map { UInt8(clamping: Int((Swift.min(Swift.max($0, 0), 1) * 255).rounded())) }
            }
        default:
            break
        }
        return nil
    }

    private nonisolated static func unpremultiply(_ pixels: inout [UInt8], pixelCount: Int) {
        let workers = Swift.min(Swift.max(1, ProcessInfo.processInfo.activeProcessorCount), 8)
        if pixelCount >= 131_072, workers > 1 {
            pixels.withUnsafeMutableBufferPointer { buffer in
                guard let base = buffer.baseAddress else { return }
                nonisolated(unsafe) let pointer = base
                let chunk = (pixelCount + workers - 1) / workers
                DispatchQueue.concurrentPerform(iterations: workers) { worker in
                    let start = worker * chunk
                    let end = Swift.min(pixelCount, start + chunk)
                    if start < end {
                        unpremultiplyRange(pointer, start, end)
                    }
                }
            }
            return
        }
        pixels.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            unpremultiplyRange(base, 0, pixelCount)
        }
    }

    private nonisolated static func unpremultiplyRange(
        _ pixels: UnsafeMutablePointer<UInt8>,
        _ start: Int,
        _ end: Int,
    ) {
        for index in start..<end {
            let base = index * 4
            let alpha = Int(pixels[base + 3])
            guard alpha > 0, alpha < 255 else {
                if alpha == 0 {
                    pixels[base] = 0
                    pixels[base + 1] = 0
                    pixels[base + 2] = 0
                }
                continue
            }
            pixels[base] = UInt8(Swift.min(255, (Int(pixels[base]) * 255 + alpha / 2) / alpha))
            pixels[base + 1] = UInt8(Swift.min(255, (Int(pixels[base + 1]) * 255 + alpha / 2) / alpha))
            pixels[base + 2] = UInt8(Swift.min(255, (Int(pixels[base + 2]) * 255 + alpha / 2) / alpha))
        }
    }

    private nonisolated static func premultiply(_ pixels: inout [UInt8], pixelCount: Int) {
        let workers = Swift.min(Swift.max(1, ProcessInfo.processInfo.activeProcessorCount), 8)
        if pixelCount >= 131_072, workers > 1 {
            pixels.withUnsafeMutableBufferPointer { buffer in
                guard let base = buffer.baseAddress else { return }
                nonisolated(unsafe) let pointer = base
                let chunk = (pixelCount + workers - 1) / workers
                DispatchQueue.concurrentPerform(iterations: workers) { worker in
                    let start = worker * chunk
                    let end = Swift.min(pixelCount, start + chunk)
                    if start < end {
                        premultiplyRange(pointer, start, end)
                    }
                }
            }
            return
        }
        pixels.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            premultiplyRange(base, 0, pixelCount)
        }
    }

    private nonisolated static func premultiplyRange(
        _ pixels: UnsafeMutablePointer<UInt8>,
        _ start: Int,
        _ end: Int,
    ) {
        for index in start..<end {
            let base = index * 4
            let alpha = Int(pixels[base + 3])
            pixels[base] = UInt8((Int(pixels[base]) * alpha + 127) / 255)
            pixels[base + 1] = UInt8((Int(pixels[base + 1]) * alpha + 127) / 255)
            pixels[base + 2] = UInt8((Int(pixels[base + 2]) * alpha + 127) / 255)
        }
    }

    private nonisolated static func flipRows(_ pixels: inout [UInt8], width: Int, height: Int) {
        guard height > 1 else { return }
        let rowBytes = width * 4
        pixels.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            for y in 0..<(height / 2) {
                let top = y * rowBytes
                let bottom = (height - 1 - y) * rowBytes
                for offset in 0..<rowBytes {
                    let value = base[top + offset]
                    base[top + offset] = base[bottom + offset]
                    base[bottom + offset] = value
                }
            }
        }
    }
}

extension TextureFilter {
    fileprivate var isMipmapped: Bool {
        switch self {
        case .nearest, .linear:
            return false
        case .nearestMipmapNearest, .nearestMipmapLinear, .linearMipmapNearest, .linearMipmapLinear:
            return true
        }
    }
}
