import Foundation

public struct SnapshotTolerance: Sendable, Equatable {
    public var maxChannelDelta: UInt8
    public var maxMismatchedPixelFraction: Double
    public var maxMeanAbsoluteError: Double

    public init(
        maxChannelDelta: UInt8 = 2,
        maxMismatchedPixelFraction: Double = 0.005,
        maxMeanAbsoluteError: Double = 0.002
    ) {
        self.maxChannelDelta = maxChannelDelta
        self.maxMismatchedPixelFraction = maxMismatchedPixelFraction
        self.maxMeanAbsoluteError = maxMeanAbsoluteError
    }
}
