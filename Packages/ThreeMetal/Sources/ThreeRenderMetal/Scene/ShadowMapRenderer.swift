import CoreGraphics
import Foundation
import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import simd

/// Shadow map textures, uniforms, and defines prepared for one frame.
struct ShadowFrame {
    var uniforms = ThreeShadowUniforms()
    var pointUniforms = ThreePointShadowUniforms()
    /// Four directional shadow textures, padded with a valid depth texture for inactive slots.
    var directionalTextures: [any MTLTexture] = []
    /// Four spot shadow textures, padded with a valid depth texture for inactive slots.
    var spotTextures: [any MTLTexture] = []
    /// Four point light cube shadow texture arrays, padded with a valid array for inactive slots.
    var pointTextures: [any MTLTexture] = []
    var samplerState: (any MTLSamplerState)?
    var defines: [String: String] = [:]
    var sunUniforms: ThreeSunShadowUniforms?
    var sunAtlasTexture: (any MTLTexture)?
    var sunAtlasSize = SIMD2<Float>(1, 1)

    var isActive: Bool { defines["USE_SHADOWMAP"] != nil }
    var hasPointShadows: Bool { !pointTextures.isEmpty }
    var hasSunShadow: Bool { sunAtlasTexture != nil }
}

/// Renders per-light shadow depth maps and prepares shadow uniforms for lit materials.
final class ShadowMapRenderer {
    private final class Entry {
        let texture: any MTLTexture
        let width: Int
        let height: Int
        let isCubeArray: Bool
        let passDescriptors: [MTLRenderPassDescriptor]
        weak var owner: Light?

        init(
            texture: any MTLTexture,
            width: Int,
            height: Int,
            isCubeArray: Bool,
            passDescriptors: [MTLRenderPassDescriptor],
            owner: Light?,
        ) {
            self.texture = texture
            self.width = width
            self.height = height
            self.isCubeArray = isCubeArray
            self.passDescriptors = passDescriptors
            self.owner = owner
        }
    }

    private struct ShadowDrawUniforms {
        var viewProjection: simd_float4x4
    }

    private enum LightKind {
        case directional
        case spot
        case point
        case sun
    }

    private struct ShadowLightRequest {
        let light: Light
        let shadow: LightShadow
        let slot: Int
        let kind: LightKind
    }

    private struct ShadowPass {
        let passDescriptor: MTLRenderPassDescriptor
        let lightViewProjection: Matrix4
        let shadowCamera: Camera
        var viewport: MTLViewport? = nil
        var scissor: MTLScissorRect? = nil
    }

    private struct BatchedShadowRange {
        let instanceId: Int
        let start: Int
        let count: Int
    }

    private struct Caster {
        let mesh: Mesh
        let geometry: BufferGeometry
        let material: Material
        let instancing: InstancedMeshGPUData?
        let batchingMatrix: MetalBufferHandle?
        let batchedRanges: [BatchedShadowRange]
    }

    private static let cubeDirections: [Vector3] = [
        Vector3(1, 0, 0),
        Vector3(-1, 0, 0),
        Vector3(0, 1, 0),
        Vector3(0, -1, 0),
        Vector3(0, 0, 1),
        Vector3(0, 0, -1),
    ]

    private static let cubeUps: [Vector3] = [
        Vector3(0, -1, 0),
        Vector3(0, -1, 0),
        Vector3(0, 0, 1),
        Vector3(0, 0, -1),
        Vector3(0, -1, 0),
        Vector3(0, -1, 0),
    ]

    private let context: MetalContext
    private let pipelineCache: PipelineCache
    private let geometryUploader: GeometryUploader
    private let instanceBufferCache: InstanceBufferCache
    private var entries: [ObjectIdentifier: Entry] = [:]
    private var depthState: (any MTLDepthStencilState)?
    private var samplerState: (any MTLSamplerState)?
    private var depthPipeline: (any MTLRenderPipelineState)?
    private var paddingTextureStorage: (any MTLTexture)?
    private var instancedDepthPipeline: (any MTLRenderPipelineState)?
    private static let maximumShadowMapDimension = 4096

    init(
        context: MetalContext,
        pipelineCache: PipelineCache,
        geometryUploader: GeometryUploader,
        instanceBufferCache: InstanceBufferCache,
    ) {
        self.context = context
        self.pipelineCache = pipelineCache
        self.geometryUploader = geometryUploader
        self.instanceBufferCache = instanceBufferCache
    }

    var cachedShadowMapCount: Int { entries.count }

    func trim() {
        entries = entries.filter { $0.value.owner != nil }
    }

    func shadowMapResolution(for light: Light) -> (width: Int, height: Int)? {
        guard let entry = entries[ObjectIdentifier(light)] else { return nil }
        return (entry.width, entry.height)
    }

    func dispose() {
        entries.removeAll()
        depthState = nil
        samplerState = nil
        depthPipeline = nil
        paddingTextureStorage = nil
        instancedDepthPipeline = nil
    }

    func renderShadowMaps(
        scene: Scene,
        camera: Camera,
        sources: CollectedLightSources,
        config: ShadowMapConfig,
        encoderFactory: any RenderPassEncoderFactory,
        hookRenderer: (any RenderHookRenderer)? = nil,
    ) throws -> ShadowFrame {
        guard config.enabled else { return ShadowFrame() }

        var requests: [ShadowLightRequest] = []
        for (slot, light) in sources.directionalLights.enumerated() where light.castShadow {
            requests.append(
                ShadowLightRequest(
                    light: light,
                    shadow: light.shadow,
                    slot: slot,
                    kind: .directional,
                )
            )
        }
        for (slot, light) in sources.pointLights.enumerated() where light.castShadow {
            requests.append(
                ShadowLightRequest(
                    light: light,
                    shadow: light.shadow,
                    slot: slot,
                    kind: .point,
                )
            )
        }
        for (slot, light) in sources.spotLights.enumerated() where light.castShadow {
            requests.append(
                ShadowLightRequest(
                    light: light,
                    shadow: light.shadow,
                    slot: slot,
                    kind: .spot,
                )
            )
        }
        if let sun = sources.sunLights.first(where: { $0.castShadow }) {
            requests.append(
                ShadowLightRequest(
                    light: sun,
                    shadow: sun.shadow,
                    slot: 0,
                    kind: .sun,
                )
            )
        }

        let requestIDs = Set(requests.map { ObjectIdentifier($0.light) })
        entries = entries.filter { requestIDs.contains($0.key) }
        guard !requests.isEmpty else { return ShadowFrame() }

        var directionalSlots = [ThreeShadowSlot](repeating: ThreeShadowSlot(), count: 4)
        var spotSlots = [ThreeShadowSlot](repeating: ThreeShadowSlot(), count: 4)
        var pointSlots = [ThreePointShadowSlot](repeating: ThreePointShadowSlot(), count: 4)
        var directionalTextures = [(any MTLTexture)?](repeating: nil, count: 4)
        var spotTextures = [(any MTLTexture)?](repeating: nil, count: 4)
        var pointTextures = [(any MTLTexture)?](repeating: nil, count: 4)
        var directionalActive = [Bool](repeating: false, count: 4)
        var spotActive = [Bool](repeating: false, count: 4)
        var pointActive = [Bool](repeating: false, count: 4)
        var passes: [ShadowPass] = []
        var sunUniforms: ThreeSunShadowUniforms?
        var sunAtlasTexture: (any MTLTexture)?
        var sunAtlasSize = SIMD2<Float>(1, 1)

        for request in requests {
            let shadow = request.shadow
            let id = ObjectIdentifier(request.light)
            let allowsUpdate =
                (config.autoUpdate || config.needsUpdate)
                && (shadow.autoUpdate || shadow.needsUpdate)
            let existing = entries[id]
            if !allowsUpdate && existing == nil { continue }

            var lightPositionWorld = Vector3()
            var pointNear: Float = 0
            var pointFar: Float = 0
            var pointFaceProjections: [Matrix4] = []

            switch request.kind {
            case .directional, .spot:
                if let perspective = shadow.camera as? PerspectiveCamera {
                    perspective.updateProjectionMatrix()
                } else if let orthographic = shadow.camera as? OrthographicCamera {
                    orthographic.updateProjectionMatrix()
                }
                shadow.updateMatrices(request.light)
            case .sun:
                if let sunShadow = shadow as? SunLightShadow,
                    let sun = request.light as? SunLight
                {
                    sunShadow.updateMatrices(light: sun, viewCamera: camera)
                }
            case .point:
                guard let perspective = shadow.camera as? PerspectiveCamera else { continue }
                if let point = request.light as? PointLight, point.distance != 0 {
                    perspective.far = point.distance
                }
                perspective.updateProjectionMatrix()
                pointNear = perspective.near
                pointFar = perspective.far
                lightPositionWorld.setFromMatrixPosition(request.light.matrixWorld)
                shadow.matrix.makeTranslation(
                    -lightPositionWorld.x,
                    -lightPositionWorld.y,
                    -lightPositionWorld.z,
                )
                if allowsUpdate {
                    pointFaceProjections = Self.pointFaceViewProjections(
                        camera: perspective,
                        lightPosition: lightPositionWorld,
                    )
                }
            }

            let texture: any MTLTexture
            let width: Int
            let height: Int
            if allowsUpdate {
                if request.kind == .sun, let sunShadow = shadow as? SunLightShadow {
                    let dimensions = Self.sunAtlasDimensions(sunShadow.mapSize)
                    let entry = try ensureSunAtlasEntry(
                        id: id,
                        width: dimensions.width,
                        height: dimensions.height,
                        cascades: sunShadow.getViewportCount(),
                        owner: request.light,
                    )
                    texture = entry.texture
                    width = entry.width
                    height = entry.height
                    for cascade in 0..<sunShadow.getViewportCount() {
                        let vp = sunShadow.getViewport(cascade) ?? Vector4()
                        let frameExtents = sunShadow.getFrameExtents()
                        let fx = Swift.max(frameExtents.x, 1)
                        let fy = Swift.max(frameExtents.y, 1)
                        let x = Int(((vp.x / fx) * Float(width)).rounded())
                        let y = Int(((vp.y / fy) * Float(height)).rounded())
                        let w = Swift.max(1, Int(((vp.z / fx) * Float(width)).rounded()))
                        let h = Swift.max(1, Int(((vp.w / fy) * Float(height)).rounded()))
                        let passIndex = Swift.min(cascade, entry.passDescriptors.count - 1)
                        let cascadeCamera = sunShadow.getCamera(cascade)
                        let lightViewProjection = Self.lightViewProjection(for: cascadeCamera)
                        passes.append(
                            ShadowPass(
                                passDescriptor: entry.passDescriptors[passIndex],
                                lightViewProjection: lightViewProjection,
                                shadowCamera: cascadeCamera,
                                viewport: MTLViewport(
                                    originX: Double(x),
                                    originY: Double(y),
                                    width: Double(w),
                                    height: Double(h),
                                    znear: 0,
                                    zfar: 1,
                                ),
                                scissor: MTLScissorRect(x: x, y: y, width: w, height: h),
                            )
                        )
                    }
                    let params = SIMD4<Float>(
                        Float(sunShadow.intensity),
                        Float(sunShadow.normalBias),
                        Float(sunShadow.bias),
                        Float(sunShadow.radius),
                    )
                    let uniforms = ThreeSunShadowUniforms(
                        matrix0: SceneRenderer.simdMatrix(sunShadow.getMatrix(0)),
                        matrix1: SceneRenderer.simdMatrix(sunShadow.getMatrix(1)),
                        cascade0: Self.vector4(sunShadow.cascadeData[0]),
                        cascade1: Self.vector4(sunShadow.cascadeData[1]),
                        params: params,
                    )
                    _ = params
                    sunUniforms = uniforms
                    sunAtlasTexture = texture
                    sunAtlasSize = SIMD2<Float>(Float(width), Float(height))
                } else if request.kind == .point {
                    let size = Self.pointShadowMapDimension(shadow.mapSize)
                    let entry = try ensurePointEntry(id: id, width: size, height: size, owner: request.light)
                    texture = entry.texture
                    width = entry.width
                    height = entry.height
                    for face in 0..<pointFaceProjections.count {
                        passes.append(
                            ShadowPass(
                                passDescriptor: entry.passDescriptors[face],
                                lightViewProjection: pointFaceProjections[face],
                                shadowCamera: shadow.camera,
                            )
                        )
                    }
                } else {
                    let dimensions = Self.shadowMapDimensions(shadow.mapSize)
                    let entry = try ensureEntry(
                        id: id,
                        width: dimensions.width,
                        height: dimensions.height,
                        owner: request.light,
                    )
                    texture = entry.texture
                    width = entry.width
                    height = entry.height
                    let lightViewProjection = Self.lightViewProjection(for: shadow.camera)
                    passes.append(
                        ShadowPass(
                            passDescriptor: entry.passDescriptors[0],
                            lightViewProjection: lightViewProjection,
                            shadowCamera: shadow.camera,
                        )
                    )
                }
                shadow.needsUpdate = false
            } else if let existing {
                texture = existing.texture
                width = existing.width
                height = existing.height
            } else {
                continue
            }

            switch request.kind {
            case .sun:
                break
            case .directional, .spot:
                var slot = ThreeShadowSlot()
                slot.matrix = SceneRenderer.simdMatrix(shadow.matrix)
                slot.params = SIMD4<Float>(
                    Float(shadow.bias),
                    Float(shadow.normalBias),
                    Float(shadow.radius),
                    Float(shadow.intensity),
                )
                slot.texelSize = SIMD4<Float>(
                    1 / Float(width),
                    1 / Float(height),
                    0,
                    0,
                )
                if request.kind == .directional {
                    directionalSlots[request.slot] = slot
                    directionalTextures[request.slot] = texture
                    directionalActive[request.slot] = true
                } else {
                    spotSlots[request.slot] = slot
                    spotTextures[request.slot] = texture
                    spotActive[request.slot] = true
                }
            case .point:
                var slot = ThreePointShadowSlot()
                slot.lightPosition = SIMD4<Float>(
                    Float(lightPositionWorld.x),
                    Float(lightPositionWorld.y),
                    Float(lightPositionWorld.z),
                    1,
                )
                slot.params = SIMD4<Float>(
                    Float(shadow.bias),
                    Float(shadow.normalBias),
                    Float(shadow.radius),
                    Float(shadow.intensity),
                )
                slot.texelSize = SIMD4<Float>(
                    1 / Float(width),
                    1 / Float(height),
                    Float(pointNear),
                    Float(pointFar),
                )
                pointSlots[request.slot] = slot
                pointTextures[request.slot] = texture
                pointActive[request.slot] = true
            }
        }

        let directionalCount = directionalActive.filter { $0 }.count
        let spotCount = spotActive.filter { $0 }.count
        let pointCount = pointActive.filter { $0 }.count
        let sunCount = sunAtlasTexture == nil ? 0 : 1
        guard directionalCount > 0 || spotCount > 0 || pointCount > 0 || sunCount > 0 else { return ShadowFrame() }

        let casters = try collectCasters(scene: scene, camera: camera)
        if !passes.isEmpty {
            for pass in passes {
                try encodePass(
                    pass,
                    casters: casters,
                    encoderFactory: encoderFactory,
                    hookRenderer: hookRenderer,
                    sceneCamera: camera,
                )
            }
        }

        let directionalFallback =
            directionalTextures.compactMap { $0 }.first
            ?? spotTextures.compactMap { $0 }.first
        let fallback2D: any MTLTexture
        if let directionalFallback {
            fallback2D = directionalFallback
        } else {
            fallback2D = try paddingTexture(using: encoderFactory)
        }

        var frame = ShadowFrame()
        var uniforms = ThreeShadowUniforms()
        uniforms.setDirectional(directionalSlots)
        uniforms.setSpot(spotSlots)
        frame.uniforms = uniforms
        var pointUniforms = ThreePointShadowUniforms()
        pointUniforms.setPoint(pointSlots)
        frame.pointUniforms = pointUniforms
        frame.directionalTextures = (0..<4).map { directionalTextures[$0] ?? fallback2D }
        frame.spotTextures = (0..<4).map { spotTextures[$0] ?? fallback2D }
        if let pointFallback = pointTextures.compactMap({ $0 }).first {
            frame.pointTextures = (0..<4).map { pointTextures[$0] ?? pointFallback }
        }
        frame.samplerState = try shadowSampler()
        if sunCount > 0 {
            frame.sunUniforms = sunUniforms
            frame.sunAtlasTexture = sunAtlasTexture
            frame.sunAtlasSize = sunAtlasSize
            frame.defines["USE_SUN_SHADOWMAP"] = ""
        }
        if directionalCount > 0 || spotCount > 0 || pointCount > 0 {
            frame.defines["USE_SHADOWMAP"] = ""
        }
        frame.defines["NUM_DIR_LIGHT_SHADOWS"] = String(directionalCount)
        frame.defines["NUM_SPOT_LIGHT_SHADOWS"] = String(spotCount)
        frame.defines["NUM_POINT_LIGHT_SHADOWS"] = String(pointCount)
        switch config.type {
        case .basic:
            frame.defines["SHADOWMAP_TYPE_BASIC"] = ""
        case .pcf:
            frame.defines["SHADOWMAP_TYPE_PCF"] = ""
        case .pcfSoft:
            frame.defines["SHADOWMAP_TYPE_PCF_SOFT"] = ""
        }
        return frame
    }

    private static func sunAtlasDimensions(_ mapSize: Vector2) -> (width: Int, height: Int) {
        let base = shadowMapDimensions(mapSize)
        return (Swift.min(maximumShadowMapDimension, base.width * 2), base.height)
    }

    private static func vector4(_ value: Vector4) -> SIMD4<Float> {
        SIMD4<Float>(Float(value.x), Float(value.y), Float(value.z), Float(value.w))
    }

    private func ensureSunAtlasEntry(
        id: ObjectIdentifier,
        width: Int,
        height: Int,
        cascades: Int,
        owner: Light?,
    ) throws -> Entry {
        if let entry = entries[id],
            !entry.isCubeArray,
            entry.width == width,
            entry.height == height,
            entry.passDescriptors.count == cascades
        {
            entry.owner = owner
            return entry
        }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .depth32Float,
            width: width,
            height: height,
            mipmapped: false,
        )
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        let texture = try context.makeTexture(descriptor: descriptor)
        var passDescriptors: [MTLRenderPassDescriptor] = []
        for cascade in 0..<Swift.max(1, cascades) {
            let passDescriptor = MTLRenderPassDescriptor()
            passDescriptor.depthAttachment.texture = texture
            passDescriptor.depthAttachment.loadAction = cascade == 0 ? .clear : .load
            passDescriptor.depthAttachment.storeAction = .store
            passDescriptor.depthAttachment.clearDepth = 1.0
            passDescriptors.append(passDescriptor)
        }
        let entry = Entry(
            texture: texture,
            width: width,
            height: height,
            isCubeArray: false,
            passDescriptors: passDescriptors,
            owner: owner,
        )
        entries[id] = entry
        return entry
    }

    private func ensureEntry(
        id: ObjectIdentifier,
        width: Int,
        height: Int,
        owner: Light?,
    ) throws -> Entry {
        if let entry = entries[id],
            !entry.isCubeArray,
            entry.width == width,
            entry.height == height
        {
            entry.owner = owner
            return entry
        }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .depth32Float,
            width: width,
            height: height,
            mipmapped: false,
        )
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        let texture = try context.makeTexture(descriptor: descriptor)
        let passDescriptor = MTLRenderPassDescriptor()
        passDescriptor.depthAttachment.texture = texture
        passDescriptor.depthAttachment.loadAction = .clear
        passDescriptor.depthAttachment.storeAction = .store
        passDescriptor.depthAttachment.clearDepth = 1.0
        let entry = Entry(
            texture: texture,
            width: width,
            height: height,
            isCubeArray: false,
            passDescriptors: [passDescriptor],
            owner: owner,
        )
        entries[id] = entry
        return entry
    }

    private func ensurePointEntry(
        id: ObjectIdentifier,
        width: Int,
        height: Int,
        owner: Light?,
    ) throws -> Entry {
        if let entry = entries[id],
            entry.isCubeArray,
            entry.width == width,
            entry.height == height
        {
            entry.owner = owner
            return entry
        }
        let descriptor = MTLTextureDescriptor()
        descriptor.textureType = .type2DArray
        descriptor.pixelFormat = .depth32Float
        descriptor.width = width
        descriptor.height = height
        descriptor.arrayLength = 6
        descriptor.mipmapLevelCount = 1
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        let texture = try context.makeTexture(descriptor: descriptor)
        var passDescriptors: [MTLRenderPassDescriptor] = []
        passDescriptors.reserveCapacity(6)
        for face in 0..<6 {
            let passDescriptor = MTLRenderPassDescriptor()
            passDescriptor.depthAttachment.texture = texture
            passDescriptor.depthAttachment.slice = face
            passDescriptor.depthAttachment.loadAction = .clear
            passDescriptor.depthAttachment.storeAction = .store
            passDescriptor.depthAttachment.clearDepth = 1.0
            passDescriptors.append(passDescriptor)
        }
        let entry = Entry(
            texture: texture,
            width: width,
            height: height,
            isCubeArray: true,
            passDescriptors: passDescriptors,
            owner: owner,
        )
        entries[id] = entry
        return entry
    }

    private func paddingTexture(using encoderFactory: any RenderPassEncoderFactory) throws -> any MTLTexture {
        if let paddingTextureStorage {
            return paddingTextureStorage
        }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .depth32Float,
            width: 1,
            height: 1,
            mipmapped: false,
        )
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        let texture = try context.makeTexture(descriptor: descriptor)
        let passDescriptor = MTLRenderPassDescriptor()
        passDescriptor.depthAttachment.texture = texture
        passDescriptor.depthAttachment.loadAction = .clear
        passDescriptor.depthAttachment.storeAction = .store
        passDescriptor.depthAttachment.clearDepth = 1.0
        let encoder = try encoderFactory.makeRenderCommandEncoder(descriptor: passDescriptor)
        encoder.endEncoding()
        paddingTextureStorage = texture
        return texture
    }

    private static func shadowMapDimensions(_ mapSize: Vector2) -> (width: Int, height: Int) {
        func dimension(_ value: Float) -> Int {
            guard value.isFinite, value >= 1 else { return 1 }
            return Swift.max(1, Swift.min(Int(value.rounded()), maximumShadowMapDimension))
        }
        return (dimension(mapSize.x), dimension(mapSize.y))
    }

    private static func pointShadowMapDimension(_ mapSize: Vector2) -> Int {
        let dimensions = shadowMapDimensions(Vector2(mapSize.x, mapSize.x))
        return dimensions.width
    }

    private static func lightViewProjection(for shadowCamera: Camera) -> Matrix4 {
        let projection = (shadowCamera.projectionMatrix).metalClipProjection(
            coordinateSystem: shadowCamera.coordinateSystem
        )
        var result = Matrix4()
        result.multiplyMatrices(projection, shadowCamera.matrixWorldInverse)
        return result
    }

    private static func pointFaceViewProjections(
        camera: PerspectiveCamera,
        lightPosition: Vector3,
    ) -> [Matrix4] {
        let projection = (camera.projectionMatrix).metalClipProjection(coordinateSystem: camera.coordinateSystem)
        camera.position.copy(lightPosition)
        var projections: [Matrix4] = []
        projections.reserveCapacity(6)
        for face in 0..<6 {
            camera.up.copy(cubeUps[face])
            var target = lightPosition
            target.add(cubeDirections[face])
            camera.lookAt(target)
            camera.updateMatrixWorld(true)
            var viewProjection = Matrix4()
            viewProjection.multiplyMatrices(projection, camera.matrixWorldInverse)
            projections.append(viewProjection)
        }
        return projections
    }

    private func collectCasters(scene: Scene, camera: Camera) throws -> [Caster] {
        var casters: [Caster] = []
        func visit(_ object: Object3D) throws {
            guard object.visible else { return }
            if object.layers.test(camera.layers),
                let mesh = object as? Mesh,
                mesh.castShadow,
                mesh.materialArray == nil,
                !(mesh is SkinnedMesh)
            {
                let material = mesh.material
                let geometry = mesh.geometry
                if SceneRenderer.isSupportedMeshMaterial(material),
                    material.visible,
                    geometry.attributes[.position] != nil
                {
                    if let instanced = mesh as? InstancedMesh {
                        if !(material is ShaderMaterial),
                            let data = try instanceBufferCache.instancedMeshData(instanced)
                        {
                            casters.append(
                                Caster(
                                    mesh: mesh,
                                    geometry: geometry,
                                    material: material,
                                    instancing: data,
                                    batchingMatrix: nil,
                                    batchedRanges: [],
                                )
                            )
                        }
                    } else if let batched = mesh as? BatchedMesh {
                        if !(material is ShaderMaterial),
                            !SceneRenderer.materialIsWireframe(material),
                            let data = try instanceBufferCache.batchedMeshData(batched)
                        {
                            let ranges = Self.batchedShadowRanges(batched)
                            if !ranges.isEmpty {
                                casters.append(
                                    Caster(
                                        mesh: mesh,
                                        geometry: geometry,
                                        material: material,
                                        instancing: nil,
                                        batchingMatrix: data.matrixBuffer,
                                        batchedRanges: ranges,
                                    )
                                )
                            }
                        }
                    } else {
                        casters.append(
                            Caster(
                                mesh: mesh,
                                geometry: geometry,
                                material: material,
                                instancing: nil,
                                batchingMatrix: nil,
                                batchedRanges: [],
                            )
                        )
                    }
                }
            }
            for child in object.children {
                try visit(child)
            }
        }
        try visit(scene)
        return casters
    }

    private static func batchedShadowRanges(_ batched: BatchedMesh) -> [BatchedShadowRange] {
        var ranges: [BatchedShadowRange] = []
        for instanceId in 0..<batched.renderData.instanceSlotCount {
            guard let visible = try? batched.getVisibleAt(instanceId), visible,
                let geometryId = try? batched.getGeometryIdAt(instanceId),
                let range = try? batched.getGeometryRangeAt(geometryId),
                range.count > 0,
                range.start >= 0
            else { continue }
            ranges.append(
                BatchedShadowRange(
                    instanceId: instanceId,
                    start: range.start,
                    count: range.count,
                )
            )
        }
        return ranges
    }

    private func encodePass(
        _ pass: ShadowPass,
        casters: [Caster],
        encoderFactory: any RenderPassEncoderFactory,
        hookRenderer: (any RenderHookRenderer)?,
        sceneCamera: Camera,
    ) throws {
        let encoder = try encoderFactory.makeRenderCommandEncoder(descriptor: pass.passDescriptor)
        if let viewport = pass.viewport {
            encoder.setViewport(viewport)
        }
        if let scissor = pass.scissor {
            encoder.setScissorRect(scissor)
        }
        let depthState = try shadowDepthState()
        encoder.setDepthStencilState(depthState)
        encoder.setFrontFacing(.counterClockwise)
        let regularPipeline = try shadowDepthPipeline(instanced: false)
        let instancedPipeline = try shadowDepthPipeline(instanced: true)

        for caster in casters {
            caster.mesh.onBeforeShadow?(
                hookRenderer,
                caster.mesh,
                sceneCamera,
                pass.shadowCamera,
                caster.geometry,
                caster.material,
                nil,
            )
            guard let gpu = try geometryUploader.upload(caster.geometry) else { continue }
            var viewProjection = Matrix4()
            viewProjection.multiplyMatrices(pass.lightViewProjection, caster.mesh.matrixWorld)
            let uniforms = ShadowDrawUniforms(
                viewProjection: SceneRenderer.simdMatrix(viewProjection)
            )
            withUnsafeBytes(of: uniforms) { raw in
                guard let baseAddress = raw.baseAddress else { return }
                encoder.setVertexBytes(baseAddress, length: raw.count, index: 0)
            }
            encoder.setVertexBuffer(gpu.vertexBuffer.buffer, offset: 0, index: 1)
            encoder.setCullMode(SceneRenderer.cullMode(Self.shadowSide(for: caster.material)))
            if let instancing = caster.instancing {
                encoder.setRenderPipelineState(instancedPipeline)
                encoder.setVertexBuffer(instancing.matrixBuffer.buffer, offset: 0, index: 2)
                drawCaster(
                    gpu,
                    geometry: caster.geometry,
                    instanceCount: instancing.count,
                    encoder: encoder,
                )
            } else if let matrixBuffer = caster.batchingMatrix, !caster.batchedRanges.isEmpty {
                encoder.setRenderPipelineState(instancedPipeline)
                for range in caster.batchedRanges {
                    encoder.setVertexBuffer(
                        matrixBuffer.buffer,
                        offset: range.instanceId * 64,
                        index: 2,
                    )
                    drawBatchedCaster(gpu, range: range, encoder: encoder)
                }
            } else {
                encoder.setRenderPipelineState(regularPipeline)
                drawCaster(gpu, geometry: caster.geometry, encoder: encoder)
            }
            caster.mesh.onAfterShadow?(
                hookRenderer,
                caster.mesh,
                sceneCamera,
                pass.shadowCamera,
                caster.geometry,
                caster.material,
                nil,
            )
        }
        encoder.endEncoding()
    }

    private func drawCaster(
        _ gpu: GeometryGPUData,
        geometry: BufferGeometry,
        instanceCount: Int = 1,
        encoder: any MetalRenderCommandEncoding,
    ) {
        let drawRangeStart = Swift.max(0, geometry.drawRange.start)
        let drawRangeCount = geometry.drawRange.count
        if let indexBuffer = gpu.indexBuffer,
            let indexFormat = gpu.indexFormat,
            let indexCount = gpu.indexCount
        {
            let available = Swift.max(0, indexCount - drawRangeStart)
            let count =
                drawRangeCount.isFinite
                ? Swift.min(available, Swift.max(0, Int(drawRangeCount)))
                : available
            guard count > 0 else { return }
            let elementSize = indexFormat == .uint16 ? 2 : 4
            encoder.drawIndexedPrimitives(
                type: .triangle,
                indexCount: count,
                indexType: indexFormat,
                indexBuffer: indexBuffer.buffer,
                indexBufferOffset: drawRangeStart * elementSize,
                instanceCount: instanceCount,
            )
        } else {
            let available = Swift.max(0, gpu.vertexCount - drawRangeStart)
            let count =
                drawRangeCount.isFinite
                ? Swift.min(available, Swift.max(0, Int(drawRangeCount)))
                : available
            guard count > 0 else { return }
            encoder.drawPrimitives(
                type: .triangle,
                vertexStart: drawRangeStart,
                vertexCount: count,
                instanceCount: instanceCount,
            )
        }
    }

    private func drawBatchedCaster(
        _ gpu: GeometryGPUData,
        range: BatchedShadowRange,
        encoder: any MetalRenderCommandEncoding,
    ) {
        if let indexBuffer = gpu.indexBuffer,
            let indexFormat = gpu.indexFormat,
            let indexCount = gpu.indexCount
        {
            let elementSize = indexFormat == .uint16 ? 2 : 4
            let available = Swift.max(0, indexCount - range.start)
            let count = Swift.min(range.count, available)
            guard count > 0 else { return }
            encoder.drawIndexedPrimitives(
                type: .triangle,
                indexCount: count,
                indexType: indexFormat,
                indexBuffer: indexBuffer.buffer,
                indexBufferOffset: range.start * elementSize,
                instanceCount: 1,
            )
        } else {
            let available = Swift.max(0, gpu.vertexCount - range.start)
            let count = Swift.min(range.count, available)
            guard count > 0 else { return }
            encoder.drawPrimitives(
                type: .triangle,
                vertexStart: range.start,
                vertexCount: count,
            )
        }
    }

    private static func shadowSide(for material: Material) -> Side {
        if let shadowSide = material.shadowSide {
            return shadowSide
        }
        switch material.side {
        case .front:
            return .back
        case .back:
            return .front
        case .double:
            return .double
        }
    }

    private func shadowDepthPipeline(instanced: Bool) throws -> any MTLRenderPipelineState {
        if instanced, let instancedDepthPipeline {
            return instancedDepthPipeline
        }
        if !instanced, let depthPipeline {
            return depthPipeline
        }
        let defines = instanced ? ["USE_INSTANCING": ""] : [:]
        let source = try ShadowDepthShader.make(defines: defines)
        let pipeline = try pipelineCache.depthPipelineState(
            source: source,
            vertexFunction: "shadow_depth_vert",
            depthPixelFormat: .depth32Float,
            sampleCount: 1,
            material: instanced ? "ShadowDepthInstanced" : "ShadowDepth",
            vertexDescriptor: SceneRenderer.vertexDescriptor(
                useColor: false,
                useColorAlpha: false,
                instanceMatrix: instanced,
            ),
        )
        if instanced {
            instancedDepthPipeline = pipeline
        } else {
            depthPipeline = pipeline
        }
        return pipeline
    }

    private func shadowDepthState() throws -> any MTLDepthStencilState {
        if let depthState {
            return depthState
        }
        let descriptor = MTLDepthStencilDescriptor()
        descriptor.depthCompareFunction = .less
        descriptor.isDepthWriteEnabled = true
        guard let state = context.device.makeDepthStencilState(descriptor: descriptor) else {
            throw MetalRenderError.pipelineCreation(
                "material: ShadowDepth\nmessage: depth stencil state creation failed"
            )
        }
        depthState = state
        return state
    }

    private func shadowSampler() throws -> any MTLSamplerState {
        if let samplerState {
            return samplerState
        }
        let descriptor = MTLSamplerDescriptor()
        descriptor.minFilter = .nearest
        descriptor.magFilter = .nearest
        descriptor.mipFilter = .notMipmapped
        descriptor.sAddressMode = .clampToEdge
        descriptor.tAddressMode = .clampToEdge
        guard let state = context.device.makeSamplerState(descriptor: descriptor) else {
            throw MetalRenderError.pipelineCreation(
                "material: ShadowMap\nmessage: sampler state creation failed"
            )
        }
        samplerState = state
        return state
    }
}
