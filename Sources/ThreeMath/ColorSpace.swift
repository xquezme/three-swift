/// A color space identifier.
///
/// The built-in cases and top-level constants match the color-space constants in Three.js. Custom spaces registered through `ColorManagement.define(_:)` use the `custom` case.
///
/// ```js
/// color.setRGB( 0.5, 0.5, 0.5, THREE.SRGBColorSpace );
/// ```
///
/// ```swift
/// color.setRGB(0.5, 0.5, 0.5, SRGBColorSpace)
/// ```
public enum ColorSpace: RawRepresentable, Sendable, Hashable {
    case noColorSpace
    case srgb
    case srgbLinear
    case custom(String)

    public init?(rawValue: String) {
        switch rawValue {
        case "":
            self = .noColorSpace
        case "srgb":
            self = .srgb
        case "srgb-linear":
            self = .srgbLinear
        default:
            self = .custom(rawValue)
        }
    }

    public var rawValue: String {
        switch self {
        case .noColorSpace: ""
        case .srgb: "srgb"
        case .srgbLinear: "srgb-linear"
        case .custom(let value): value
        }
    }
}

/// No color space.
public let NoColorSpace: ColorSpace = .noColorSpace

/// The sRGB color space.
public let SRGBColorSpace: ColorSpace = .srgb

/// The linear sRGB working color space.
public let LinearSRGBColorSpace: ColorSpace = .srgbLinear

/// A transfer function identifier.
///
/// ```js
/// const transfer = THREE.ColorManagement.getTransfer( THREE.LinearSRGBColorSpace );
/// ```
///
/// ```swift
/// let transfer = ColorManagement.getTransfer(LinearSRGBColorSpace)
/// ```
public enum ColorTransfer: String, Sendable, Hashable {
    case linear = "linear"
    case srgb = "srgb"
}

/// The linear transfer function.
public let LinearTransfer: ColorTransfer = .linear

/// The sRGB transfer function.
public let SRGBTransfer: ColorTransfer = .srgb

/// The description of a registered color space.
///
/// ```js
/// THREE.ColorManagement.define( {
///   custom: { primaries: [ 0.64, 0.33, 0.3, 0.6, 0.15, 0.06 ], whitePoint: [ 0.3127, 0.329 ], transfer: THREE.SRGBTransfer,
///     toXYZ: new THREE.Matrix3(), fromXYZ: new THREE.Matrix3(), luminanceCoefficients: [ 0.2126, 0.7152, 0.0722 ] }
/// } );
/// ```
///
/// ```swift
/// ColorManagement.define([
///     .custom("custom"): ColorSpaceDefinition(
///         primaries: [0.64, 0.33, 0.3, 0.6, 0.15, 0.06],
///         whitePoint: [0.3127, 0.329],
///         transfer: SRGBTransfer,
///         toXYZ: Matrix3(),
///         fromXYZ: Matrix3(),
///         luminanceCoefficients: [0.2126, 0.7152, 0.0722]
///     )
/// ])
/// ```
public struct ColorSpaceDefinition: Sendable, Equatable, Hashable {
    /// The unpack color space used when a texture in this space is decoded.
    ///
    /// ```js
    /// const config = { unpackColorSpace: THREE.SRGBColorSpace };
    /// ```
    ///
    /// ```swift
    /// let config = ColorSpaceDefinition.WorkingColorSpaceConfig(unpackColorSpace: SRGBColorSpace)
    /// ```
    public struct WorkingColorSpaceConfig: Sendable, Equatable, Hashable {
        public var unpackColorSpace: ColorSpace

        public init(unpackColorSpace: ColorSpace) {
            self.unpackColorSpace = unpackColorSpace
        }
    }

    /// The drawing-buffer and tone-mapping settings for a color space.
    ///
    /// ```js
    /// const config = { drawingBufferColorSpace: THREE.SRGBColorSpace, toneMappingMode: 'standard' };
    /// ```
    ///
    /// ```swift
    /// let config = ColorSpaceDefinition.OutputColorSpaceConfig(drawingBufferColorSpace: SRGBColorSpace)
    /// ```
    public struct OutputColorSpaceConfig: Sendable, Equatable, Hashable {
        public var drawingBufferColorSpace: ColorSpace
        public var toneMappingMode: String

        public init(drawingBufferColorSpace: ColorSpace, toneMappingMode: String = "standard") {
            self.drawingBufferColorSpace = drawingBufferColorSpace
            self.toneMappingMode = toneMappingMode
        }
    }

    public var primaries: [Float]
    public var whitePoint: [Float]
    public var transfer: ColorTransfer
    public var toXYZ: Matrix3
    public var fromXYZ: Matrix3
    public var luminanceCoefficients: [Float]
    public var workingColorSpaceConfig: WorkingColorSpaceConfig?
    public var outputColorSpaceConfig: OutputColorSpaceConfig?

    public init(
        primaries: [Float],
        whitePoint: [Float],
        transfer: ColorTransfer,
        toXYZ: Matrix3,
        fromXYZ: Matrix3,
        luminanceCoefficients: [Float],
        workingColorSpaceConfig: WorkingColorSpaceConfig? = nil,
        outputColorSpaceConfig: OutputColorSpaceConfig? = nil
    ) {
        self.primaries = primaries
        self.whitePoint = whitePoint
        self.transfer = transfer
        self.toXYZ = toXYZ
        self.fromXYZ = fromXYZ
        self.luminanceCoefficients = luminanceCoefficients
        self.workingColorSpaceConfig = workingColorSpaceConfig
        self.outputColorSpaceConfig = outputColorSpaceConfig
    }
}
