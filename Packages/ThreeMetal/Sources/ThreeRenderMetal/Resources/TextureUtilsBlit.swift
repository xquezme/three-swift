import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

/// Converts a compressed or GPU-only texture into a readable texture.
public protocol TextureDecompressing: Sendable {
    /// Renders a source texture into an offscreen Metal target and returns readable pixels.
    func decompress(
        _ texture: Texture,
        maxTextureSize: Int,
        renderer: MetalRenderer?,
    ) throws -> Texture
}

extension TextureDecompressing {
    /// Renders a source texture with the default size limit and a temporary renderer.
    public func decompress(_ texture: Texture, maxTextureSize: Int = .max) throws -> Texture {
        try decompress(texture, maxTextureSize: maxTextureSize, renderer: nil)
    }
}

/// Native Metal texture decompression by offscreen rendering and readback.
///
/// ```js
/// import * as WebGPUTextureUtils from 'three/addons/utils/WebGPUTextureUtils.js';
/// const readable = await WebGPUTextureUtils.decompress( compressedTexture );
/// ```
///
/// ```swift
/// let readable = try MetalTextureDecompressor().decompress(compressedTexture)
/// ```
public struct MetalTextureDecompressor: TextureDecompressing, Sendable {
    private static let vertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        }
        """

    private static let fragmentShader = """
        uniform sampler2D blitTexture;
        varying vec2 vUv;
        void main() {
            gl_FragColor = texture2D( blitTexture, vUv );
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """

    /// Creates a texture decompressor.
    public init() {}

    /// Renders a source texture into an offscreen Metal target and returns readable pixels.
    public func decompress(
        _ texture: Texture,
        maxTextureSize: Int = .max,
        renderer: MetalRenderer? = nil,
    ) throws -> Texture {
        let width = Swift.min(Swift.max(1, texture.width), Swift.max(1, maxTextureSize))
        let height = Swift.min(Swift.max(1, texture.height), Swift.max(1, maxTextureSize))
        let material = ShaderMaterial(
            parameters: .init(
                name: "TextureDecompressor",
                uniforms: ["blitTexture": Uniform(texture)],
                vertexShader: Self.vertexShader,
                fragmentShader: Self.fragmentShader,
            )
        )
        material.depthTest = false
        material.depthWrite = false
        let quad = Mesh(PlaneGeometry(2, 2), material)
        quad.frustumCulled = false
        let scene = Scene()
        scene.add(quad)
        let camera = OrthographicCamera(-1, 1, 1, -1, 0, 1)

        let target = try MetalRenderTarget(width: width, height: height)
        let activeRenderer: MetalRenderer
        let previousTarget: MetalRenderTarget?
        if let renderer {
            activeRenderer = renderer
            previousTarget = renderer.renderTarget
        } else {
            activeRenderer = try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
            previousTarget = nil
        }
        activeRenderer.setRenderTarget(target)
        scene.updateMatrixWorld(true)
        activeRenderer.render(scene, camera)
        let readback = try activeRenderer.readRenderTargetPixels()
        activeRenderer.setRenderTarget(previousTarget)

        let pixels = TypedArray(readback.pixels.map { Float($0) }, kind: .uint8)
        let readable = DataTexture(pixels, width, height, RGBAFormat, UnsignedByteType)
        readable.minFilter = texture.minFilter
        readable.magFilter = texture.magFilter
        readable.wrapS = texture.wrapS
        readable.wrapT = texture.wrapT
        readable.colorSpace = texture.colorSpace
        readable.name = texture.name
        readable.needsUpdate = true
        return readable
    }
}
