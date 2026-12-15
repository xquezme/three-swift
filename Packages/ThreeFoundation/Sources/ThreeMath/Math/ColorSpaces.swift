import CoreGraphics
import Foundation

/// The Display P3 color space.
public let DisplayP3ColorSpace = ColorSpace.custom("display-p3")

/// The linear Display P3 color space.
public let LinearDisplayP3ColorSpace = ColorSpace.custom("display-p3-linear")

/// The linear Rec. 2020 color space.
public let LinearRec2020ColorSpace = ColorSpace.custom("rec2020-linear")

/// The extended sRGB color space.
public let ExtendedSRGBColorSpace = ColorSpace.custom("extended-srgb")

extension Float {
    fileprivate func colorSpaceMatrix(
        _ b: Float,
        _ c: Float,
        _ d: Float,
        _ e: Float,
        _ f: Float,
        _ g: Float,
        _ h: Float,
        _ i: Float,
    ) -> Matrix3 {
        var matrix = Matrix3()
        matrix.set(self, b, c, d, e, f, g, h, i)
        return matrix
    }
}

private let displayP3Primaries: [Float] = [0.680, 0.320, 0.265, 0.690, 0.150, 0.060]
private let displayP3LuminanceCoefficients: [Float] = [0.2289, 0.6917, 0.0793]
private let rec2020Primaries: [Float] = [0.708, 0.292, 0.170, 0.797, 0.131, 0.046]
private let rec2020LuminanceCoefficients: [Float] = [0.2627, 0.6780, 0.0593]
private let d65WhitePoint: [Float] = [0.3127, 0.3290]

private let linearDisplayP3ToXYZ = (0.4865709 as Float).colorSpaceMatrix(
    0.2656677,
    0.1982173,
    0.2289746,
    0.6917385,
    0.0792869,
    0.0000000,
    0.0451134,
    1.0439444,
)

private let xyzToLinearDisplayP3 = (2.4934969 as Float).colorSpaceMatrix(
    -0.9313836,
    -0.4027108,
    -0.8294890,
    1.7626641,
    0.0236247,
    0.0358458,
    -0.0761724,
    0.9568845,
)

private let linearRec2020ToXYZ = (0.6369580 as Float).colorSpaceMatrix(
    0.1446169,
    0.1688810,
    0.2627002,
    0.6779981,
    0.0593017,
    0.0000000,
    0.0280727,
    1.0609851,
)

private let xyzToLinearRec2020 = (1.7166512 as Float).colorSpaceMatrix(
    -0.3556708,
    -0.2533663,
    -0.6666844,
    1.6164812,
    0.0157685,
    0.0176399,
    -0.0427706,
    0.9421031,
)

/// The Display P3 color-space definition.
public let DisplayP3ColorSpaceImpl = ColorSpaceDefinition(
    primaries: displayP3Primaries,
    whitePoint: d65WhitePoint,
    transfer: SRGBTransfer,
    toXYZ: linearDisplayP3ToXYZ,
    fromXYZ: xyzToLinearDisplayP3,
    luminanceCoefficients: displayP3LuminanceCoefficients,
    outputColorSpaceConfig: .init(drawingBufferColorSpace: DisplayP3ColorSpace),
)

/// The linear Display P3 color-space definition.
public let LinearDisplayP3ColorSpaceImpl = ColorSpaceDefinition(
    primaries: displayP3Primaries,
    whitePoint: d65WhitePoint,
    transfer: LinearTransfer,
    toXYZ: linearDisplayP3ToXYZ,
    fromXYZ: xyzToLinearDisplayP3,
    luminanceCoefficients: displayP3LuminanceCoefficients,
    workingColorSpaceConfig: .init(unpackColorSpace: DisplayP3ColorSpace),
    outputColorSpaceConfig: .init(drawingBufferColorSpace: DisplayP3ColorSpace),
)

/// The linear Rec. 2020 color-space definition.
public let LinearRec2020ColorSpaceImpl = ColorSpaceDefinition(
    primaries: rec2020Primaries,
    whitePoint: d65WhitePoint,
    transfer: LinearTransfer,
    toXYZ: linearRec2020ToXYZ,
    fromXYZ: xyzToLinearRec2020,
    luminanceCoefficients: rec2020LuminanceCoefficients,
)

/// The extended sRGB color-space definition.
public let ExtendedSRGBColorSpaceImpl: ColorSpaceDefinition = {
    var definition =
        ColorManagement.spaces[SRGBColorSpace]
        ?? ColorSpaceDefinition(
            primaries: [0.640, 0.330, 0.300, 0.600, 0.150, 0.060],
            whitePoint: d65WhitePoint,
            transfer: SRGBTransfer,
            toXYZ: linearDisplayP3ToXYZ,
            fromXYZ: xyzToLinearDisplayP3,
            luminanceCoefficients: [0.2126, 0.7152, 0.0722],
        )
    definition.outputColorSpaceConfig = .init(
        drawingBufferColorSpace: SRGBColorSpace,
        toneMappingMode: "extended",
    )
    return definition
}()
