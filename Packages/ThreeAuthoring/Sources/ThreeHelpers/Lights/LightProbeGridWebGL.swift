import CoreGraphics
import Foundation
import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Errors thrown by `LightProbeGridWebGL` baking.
public enum LightProbeGridWebGLError: Error, Sendable {
    /// Probe start, count, or range is outside the grid.
    case invalidProbeRange
    /// Pass or bounce counts are not non-negative integers.
    case invalidPassCount
    /// A ranged bake uses bounces instead of the pass parameter.
    case rangedBounce
    /// An indirect pass did not begin at probe zero.
    case indirectPassStart
    /// Cubemap render failed.
    case renderFailed
}

/// A volumetric grid of L2 spherical-harmonic irradiance probes.
///
/// ```js
/// const grid = new LightProbeGridWebGL( 4, 4, 4 );
/// await grid.bake( renderer, scene );
/// ```
///
/// ```swift
/// let grid = LightProbeGridWebGL(width: 4, height: 4, depth: 4)
/// try grid.bake(renderer: renderer, scene: scene)
/// ```
public final class LightProbeGridWebGL: LightProbeGrid {
    public static let atlasPadding = 1
    public static let atlasSubVolumes = 7

    private var bouncePass = -1
    private var bakeScale: Float = 1
    private var atlasValues: [Float] = []
    private var atlasWidth = 0
    private var atlasHeight = 0
    private var atlasDepth = 0

    public required init() {
        super.init()
        type = "LightProbeGridWebGL"
    }

    public override init(
        width: Float = 1,
        height: Float = 1,
        depth: Float = 1,
        widthProbes: Int? = nil,
        heightProbes: Int? = nil,
        depthProbes: Int? = nil,
    ) {
        super.init(
            width: width,
            height: height,
            depth: depth,
            widthProbes: widthProbes,
            heightProbes: heightProbes,
            depthProbes: depthProbes,
        )
        type = "LightProbeGridWebGL"
    }

    /// Bakes probes by rendering cubemaps at probe positions and projecting them to L2 SH.
    @discardableResult
    public func bake(
        renderer: MetalRenderer,
        scene: Scene,
        options: LightProbeGridWebGLBakeOptions = LightProbeGridWebGLBakeOptions(),
    ) throws -> LightProbeGridWebGL {
        let nx = Swift.max(1, Int(resolution.x.rounded()))
        let ny = Swift.max(1, Int(resolution.y.rounded()))
        let nz = Swift.max(1, Int(resolution.z.rounded()))
        let totalProbes = nx * ny * nz
        let bounces = options.bounces
        let start = options.start
        let count = options.count ?? totalProbes - start
        let firstPass = options.pass
        let end = start + count
        guard start >= 0, count >= 0, end <= totalProbes else { throw LightProbeGridWebGLError.invalidProbeRange }
        guard bounces >= 0, firstPass >= 0 else { throw LightProbeGridWebGLError.invalidPassCount }
        guard bounces == 0 || count == totalProbes else { throw LightProbeGridWebGLError.rangedBounce }
        if count == 0 { return self }
        guard !(firstPass > 0 && start > 0 && bouncePass != firstPass) else {
            throw LightProbeGridWebGLError.indirectPassStart
        }

        let cubemapSize = Swift.max(1, options.cubemapSize)
        let near = options.near
        let far = options.far
        ensureTextures(nx: nx, ny: ny, nz: nz)
        updateBoundingBox()

        let previousTarget = renderer.renderTarget
        let previousAutoClear = renderer.autoClear
        let previousVisible = visible
        let previousTexture = texture
        var faceTarget: MetalRenderTarget?
        defer {
            renderer.setRenderTarget(previousTarget)
            renderer.autoClear = previousAutoClear
            visible = previousVisible
            texture = previousTexture
            faceTarget?.dispose()
        }
        let target = try MetalRenderTarget(
            width: cubemapSize,
            height: cubemapSize,
            pixelFormat: .rgba8Unorm,
            depthFormat: .depth32Float,
        )
        faceTarget = target

        visible = true
        scene.updateMatrixWorld(true)
        for pass in firstPass...(firstPass + bounces) {
            let previousAtlas = atlasValues
            if pass == 0 {
                if start == 0 { bouncePass = -1 }
            } else if start == 0 {
                bouncePass = pass
            }
            for probeIndex in start..<end {
                let ix = probeIndex % nx
                let iz = (probeIndex / nx) % nz
                let iy = probeIndex / (nx * nz)
                var position = Vector3()
                getProbePosition(ix, iy, iz, target: &position)
                position.applyMatrix4(matrixWorld)
                let indirectSH =
                    pass > 0
                    ? readProbe(ix: ix, iy: iy, iz: iz, nx: nx, ny: ny, nz: nz, from: previousAtlas)
                    : nil
                let sh = try captureSH(
                    renderer: renderer,
                    scene: scene,
                    position: position,
                    cubemapSize: cubemapSize,
                    near: near,
                    far: far,
                    target: target,
                    indirectSH: indirectSH,
                )
                writeProbe(ix: ix, iy: iy, iz: iz, nx: nx, ny: ny, nz: nz, sh: sh)
            }
            if start == 0 && end == totalProbes {
                fillPadding(nx: nx, ny: ny, nz: nz)
            }
        }
        publishAtlas()
        renderer.setRenderTarget(previousTarget)
        return self
    }

    public override func dispose() {
        super.dispose()
        atlasValues = []
        bouncePass = -1
    }

    private func ensureTextures(nx: Int, ny: Int, nz: Int) {
        let depth = Self.atlasSubVolumes * (nz + 2 * Self.atlasPadding)
        if texture != nil && atlasWidth == nx && atlasHeight == ny && atlasDepth == depth { return }
        atlasWidth = nx
        atlasHeight = ny
        atlasDepth = depth
        atlasValues = [Float](repeating: 0, count: nx * ny * depth * 4)
        let data = TypedArray.float32(atlasValues)
        let created = Data3DTexture(data, nx, ny, depth)
        created.format = RGBAFormat
        created.type = FloatType
        created.minFilter = LinearFilter
        created.magFilter = LinearFilter
        created.generateMipmaps = false
        created.wrapR = ClampToEdgeWrapping
        created.needsUpdate = true
        texture = created
    }

    private func publishAtlas() {
        guard let created = texture as? Data3DTexture else { return }
        created.image = .typedArray(
            TypedArray.float32(atlasValues),
            width: atlasWidth,
            height: atlasHeight,
            depth: atlasDepth,
        )
        created.needsUpdate = true
    }

    private func captureSH(
        renderer: MetalRenderer,
        scene: Scene,
        position: Vector3,
        cubemapSize: Int,
        near: Float,
        far: Float,
        target: MetalRenderTarget,
        indirectSH: [Float]? = nil,
    ) throws -> [Float] {
        var accum = [Float](repeating: 0, count: 27)
        let pixelCount = cubemapSize * cubemapSize
        let faceDirections: [(Vector3, Vector3, Vector3)] = [
            (Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 1, 0)),
            (Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
            (Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(0, 0, -1)),
            (Vector3(0, 0, 1), Vector3(0, -1, 0), Vector3(0, 0, 1)),
            (Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)),
            (Vector3(0, 1, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)),
        ]
        let tanHalf = Foundation.tan(Float.pi / 4)
        for (up, forward, _) in faceDirections {
            let camera = PerspectiveCamera(90, 1, near, far)
            camera.position.copy(position)
            camera.up.copy(up)
            camera.lookAt(position.x + forward.x, position.y + forward.y, position.z + forward.z)
            camera.updateMatrixWorld()
            renderer.setRenderTarget(target)
            renderer.autoClear = true
            renderer.render(scene, camera)
            let readback = try renderer.readRenderTargetPixels(target)
            var right = Vector3(1, 0, 0)
            right.applyQuaternion(camera.quaternion)
            var camUp = Vector3(0, 1, 0)
            camUp.applyQuaternion(camera.quaternion)
            var camForward = Vector3(0, 0, -1)
            camForward.applyQuaternion(camera.quaternion)
            for iy in 0..<cubemapSize {
                let ndcY = 1 - (Float(iy) + 0.5) / Float(cubemapSize) * 2
                for ix in 0..<cubemapSize {
                    let ndcX = (Float(ix) + 0.5) / Float(cubemapSize) * 2 - 1
                    let pixelOffset = (iy * cubemapSize + ix) * 4
                    guard pixelOffset + 2 < readback.pixels.count else { continue }
                    var r = Float(readback.pixels[pixelOffset]) / 255
                    var g = Float(readback.pixels[pixelOffset + 1]) / 255
                    var b = Float(readback.pixels[pixelOffset + 2]) / 255
                    var dir = Vector3(
                        camForward.x + right.x * ndcX * tanHalf + camUp.x * ndcY * tanHalf,
                        camForward.y + right.y * ndcX * tanHalf + camUp.y * ndcY * tanHalf,
                        camForward.z + right.z * ndcX * tanHalf + camUp.z * ndcY * tanHalf,
                    )
                    dir.normalize()
                    let d = dir
                    if let indirectSH {
                        let indirect = evaluateSH(indirectSH, d)
                        r += Swift.max(0, indirect.0)
                        g += Swift.max(0, indirect.1)
                        b += Swift.max(0, indirect.2)
                    }
                    addBasis(&accum, index: 0, r: r * 0.282095, g: g * 0.282095, b: b * 0.282095)
                    addBasis(&accum, index: 1, r: r * 0.488603 * d.y, g: g * 0.488603 * d.y, b: b * 0.488603 * d.y)
                    addBasis(&accum, index: 2, r: r * 0.488603 * d.z, g: g * 0.488603 * d.z, b: b * 0.488603 * d.z)
                    addBasis(&accum, index: 3, r: r * 0.488603 * d.x, g: g * 0.488603 * d.x, b: b * 0.488603 * d.x)
                    addBasis(
                        &accum,
                        index: 4,
                        r: r * 1.092548 * d.x * d.y,
                        g: g * 1.092548 * d.x * d.y,
                        b: b * 1.092548 * d.x * d.y,
                    )
                    addBasis(
                        &accum,
                        index: 5,
                        r: r * 1.092548 * d.y * d.z,
                        g: g * 1.092548 * d.y * d.z,
                        b: b * 1.092548 * d.y * d.z,
                    )
                    addBasis(
                        &accum,
                        index: 6,
                        r: r * 0.315392 * (3 * d.z * d.z - 1),
                        g: g * 0.315392 * (3 * d.z * d.z - 1),
                        b: b * 0.315392 * (3 * d.z * d.z - 1),
                    )
                    addBasis(
                        &accum,
                        index: 7,
                        r: r * 1.092548 * d.x * d.z,
                        g: g * 1.092548 * d.x * d.z,
                        b: b * 1.092548 * d.x * d.z,
                    )
                    addBasis(
                        &accum,
                        index: 8,
                        r: r * 0.546274 * (d.x * d.x - d.y * d.y),
                        g: g * 0.546274 * (d.x * d.x - d.y * d.y),
                        b: b * 0.546274 * (d.x * d.x - d.y * d.y),
                    )
                }
            }
        }
        let totalWeight = Float(6 * pixelCount)
        let norm = 4 * Float.pi / totalWeight
        for i in 0..<accum.count { accum[i] *= norm }
        return accum
    }

    private func readProbe(
        ix: Int,
        iy: Int,
        iz: Int,
        nx: Int,
        ny: Int,
        nz: Int,
        from values: [Float],
    ) -> [Float]? {
        var sh = [Float](repeating: 0, count: 27)
        for subVolume in 0..<Self.atlasSubVolumes {
            let slice = subVolume * (nz + 2 * Self.atlasPadding) + Self.atlasPadding + iz
            let offset = ((slice * ny + iy) * nx + ix) * 4
            guard offset >= 0, offset + 3 < values.count else { return nil }
            if subVolume < 6 {
                let target = subVolume * 4
                sh[target] = values[offset]
                sh[target + 1] = values[offset + 1]
                sh[target + 2] = values[offset + 2]
                sh[target + 3] = values[offset + 3]
            } else {
                sh[24] = values[offset]
                sh[25] = values[offset + 1]
                sh[26] = values[offset + 2]
            }
        }
        return sh
    }

    private func evaluateSH(_ sh: [Float], _ direction: Vector3) -> (Float, Float, Float) {
        guard sh.count >= 27 else { return (0, 0, 0) }
        let d = direction
        let basis: [Float] = [
            0.282095,
            0.488603 * d.y,
            0.488603 * d.z,
            0.488603 * d.x,
            1.092548 * d.x * d.y,
            1.092548 * d.y * d.z,
            0.315392 * (3 * d.z * d.z - 1),
            1.092548 * d.x * d.z,
            0.546274 * (d.x * d.x - d.y * d.y),
        ]
        var r: Float = 0
        var g: Float = 0
        var b: Float = 0
        for index in 0..<9 {
            let weight = basis[index]
            r += sh[index * 3] * weight
            g += sh[index * 3 + 1] * weight
            b += sh[index * 3 + 2] * weight
        }
        return (r, g, b)
    }

    private func addBasis(_ accum: inout [Float], index: Int, r: Float, g: Float, b: Float) {
        let offset = index * 3
        accum[offset] += r
        accum[offset + 1] += g
        accum[offset + 2] += b
    }

    private func writeProbe(ix: Int, iy: Int, iz: Int, nx: Int, ny: Int, nz: Int, sh: [Float]) {
        let values: [(Float, Float, Float, Float)] = [
            (sh[0], sh[1], sh[2], sh[3]),
            (sh[4], sh[5], sh[6], sh[7]),
            (sh[8], sh[9], sh[10], sh[11]),
            (sh[12], sh[13], sh[14], sh[15]),
            (sh[16], sh[17], sh[18], sh[19]),
            (sh[20], sh[21], sh[22], sh[23]),
            (sh[24], sh[25], sh[26], 0),
        ]
        for subVolume in 0..<Self.atlasSubVolumes {
            let slice = subVolume * (nz + 2 * Self.atlasPadding) + Self.atlasPadding + iz
            let offset = ((slice * ny + iy) * nx + ix) * 4
            guard offset + 3 < atlasValues.count else { continue }
            atlasValues[offset] = values[subVolume].0
            atlasValues[offset + 1] = values[subVolume].1
            atlasValues[offset + 2] = values[subVolume].2
            atlasValues[offset + 3] = values[subVolume].3
        }
    }

    private func fillPadding(nx: Int, ny: Int, nz: Int) {
        for subVolume in 0..<Self.atlasSubVolumes {
            let baseSlice = subVolume * (nz + 2 * Self.atlasPadding)
            let firstDataSlice = baseSlice + Self.atlasPadding
            let lastDataSlice = firstDataSlice + nz - 1
            for iy in 0..<ny {
                for ix in 0..<nx {
                    let first = ((firstDataSlice * ny + iy) * nx + ix) * 4
                    let last = ((lastDataSlice * ny + iy) * nx + ix) * 4
                    let low = ((baseSlice * ny + iy) * nx + ix) * 4
                    let high = ((baseSlice + nz + Self.atlasPadding) * ny + iy) * 4
                    for c in 0..<4 {
                        if first + c < atlasValues.count && low + c < atlasValues.count {
                            atlasValues[low + c] = atlasValues[first + c]
                        }
                        if last + c < atlasValues.count && high + c < atlasValues.count {
                            atlasValues[high + c] = atlasValues[last + c]
                        }
                    }
                }
            }
        }
    }
}
