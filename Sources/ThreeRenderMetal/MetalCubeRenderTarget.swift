import Metal
import ThreeCore
import ThreeTextures
import ThreeMath

/// A cube texture target produced by `PMREMGenerator`.
///
/// The target owns a six-face `rgba16Float` Metal cube texture with prefiltered mip levels.
/// `texture` is a linear half-float `CubeTexture` with `isPMREMTexture` and
/// `isRenderTargetTexture` set, ready to assign to `Scene.environment` or `Material.envMap`.
///
/// ```js
/// const pmremGenerator = new THREE.PMREMGenerator( renderer );
/// const envMap = pmremGenerator.fromEquirectangular( equirectTexture ).texture;
/// scene.environment = envMap;
/// ```
///
/// ```swift
/// let pmremGenerator = PMREMGenerator(renderer: renderer)
/// let envMap = try pmremGenerator.fromEquirectangular(equirectTexture).texture
/// scene.environment = envMap
/// ```
@MainActor
public final class MetalCubeRenderTarget {
    /// The cube face size in pixels.
    public let width: Int

    /// The cube face size in pixels.
    public var height: Int { width }

    /// The pixel format of every cube face and mip level.
    public let pixelFormat: MTLPixelFormat

    /// The cube texture wrapper that samples the rendered faces.
    public let texture: CubeTexture

    /// The number of mip levels owned by the cube texture.
    public let mipLevelCount: Int

    let device: any MTLDevice
    private var cubeTextureStorage: (any MTLTexture)?

    init(
        device: any MTLDevice,
        width: Int,
        mipLevelCount: Int,
        pixelFormat: MTLPixelFormat = .rgba16Float
    ) throws(MetalRenderError) {
        guard width > 0, mipLevelCount > 0 else {
            throw MetalRenderError.invalidRenderTarget("cube target dimensions must be positive")
        }
        let descriptor = MTLTextureDescriptor.textureCubeDescriptor(
            pixelFormat: pixelFormat,
            size: width,
            mipmapped: mipLevelCount > 1
        )
        descriptor.mipmapLevelCount = mipLevelCount
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        guard let storage = device.makeTexture(descriptor: descriptor) else {
            throw MetalRenderError.textureCreation
        }

        let images = (0..<6).map { _ in
            ImageSource.dimensions(ImageDimensions(width: width, height: width, depth: 0))
        }
        let cubeTexture = CubeTexture(
            images,
            CubeReflectionMapping,
            .clampToEdge,
            .clampToEdge,
            .linear,
            .linearMipmapLinear,
            .rgba,
            HalfFloatType,
            1,
            LinearSRGBColorSpace
        )
        cubeTexture.name = "PMREM"
        cubeTexture.generateMipmaps = false
        cubeTexture.mipmapsAutoUpdate = false
        cubeTexture.isRenderTargetTexture = true
        cubeTexture.isPMREMTexture = true
        cubeTexture.mipmaps = (0..<mipLevelCount).map { level in
            TextureMipmap(data: nil, width: width >> level, height: width >> level, depth: 0)
        }

        self.device = device
        self.width = width
        self.pixelFormat = pixelFormat
        self.mipLevelCount = mipLevelCount
        self.texture = cubeTexture
        self.cubeTextureStorage = storage
    }

    var cubeTexture: (any MTLTexture)? {
        cubeTextureStorage
    }

    /// Whether the target's Metal texture has been released.
    public var isDisposed: Bool {
        cubeTextureStorage == nil
    }

    /// Releases the cube texture owned by this target.
    ///
    /// The returned PMREM targets belong to the caller and are not disposed by
    /// `PMREMGenerator.dispose()`. Disposing a target makes subsequent renders skip it.
    ///
    /// ```js
    /// cubeRenderTarget.dispose();
    /// ```
    ///
    /// ```swift
    /// cubeRenderTarget.dispose()
    /// ```
    public func dispose() {
        cubeTextureStorage = nil
    }
}
