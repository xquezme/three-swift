/// The pixel format of texture data.
///
/// ```js
/// const renderTarget = new THREE.WebGLRenderTarget( 1, 1, { format: THREE.RGBAFormat } );
/// ```
///
/// ```swift
/// let renderTarget = RenderTarget(1, 1, .init(format: RGBAFormat))
/// ```
public enum TextureFormat: Int, Sendable, Hashable {
    case alpha = 1021
    case red = 1028
    case redInteger = 1029
    case rg = 1030
    case rgInteger = 1031
    case rgb = 1022
    case rgbInteger = 1032
    case rgba = 1023
    case rgbaInteger = 1033
    case depth = 1026
    case depthStencil = 1027
    case rgbPVRTC2BPPV1 = 35841
    case rgbaPVRTC2BPPV1 = 35843
    case rgbPVRTC4BPPV1 = 35840
    case rgbaPVRTC4BPPV1 = 35842
}

/// Alpha-only texture format.
public let AlphaFormat: TextureFormat = .alpha

/// Red-only texture format.
public let RedFormat: TextureFormat = .red

/// Red integer texture format.
public let RedIntegerFormat: TextureFormat = .redInteger

/// Two-channel red/green texture format.
public let RGFormat: TextureFormat = .rg

/// Two-channel integer red/green texture format.
public let RGIntegerFormat: TextureFormat = .rgInteger

/// Three-channel red/green/blue texture format.
public let RGBFormat: TextureFormat = .rgb

/// Three-channel integer texture format.
public let RGBIntegerFormat: TextureFormat = .rgbInteger

/// Four-channel RGBA texture format.
public let RGBAFormat: TextureFormat = .rgba

/// Four-channel integer RGBA texture format.
public let RGBAIntegerFormat: TextureFormat = .rgbaInteger

/// Depth-only texture format.
public let DepthFormat: TextureFormat = .depth

/// Combined depth/stencil texture format.
public let DepthStencilFormat: TextureFormat = .depthStencil

/// RGB PVRTC 2-bit-per-pixel texture format.
public let RGB_PVRTC_2BPPV1_Format: TextureFormat = .rgbPVRTC2BPPV1

/// RGBA PVRTC 2-bit-per-pixel texture format.
public let RGBA_PVRTC_2BPPV1_Format: TextureFormat = .rgbaPVRTC2BPPV1

/// RGB PVRTC 4-bit-per-pixel texture format.
public let RGB_PVRTC_4BPPV1_Format: TextureFormat = .rgbPVRTC4BPPV1

/// RGBA PVRTC 4-bit-per-pixel texture format.
public let RGBA_PVRTC_4BPPV1_Format: TextureFormat = .rgbaPVRTC4BPPV1
