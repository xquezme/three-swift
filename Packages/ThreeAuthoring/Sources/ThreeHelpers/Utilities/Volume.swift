import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// Holds a 3D volume of scalar voxel data.
///
/// ```js
/// const volume = new Volume( xLength, yLength, zLength, 'uint8', buffer );
/// ```
///
/// ```swift
/// let volume = try Volume(xLength: 2, yLength: 2, zLength: 2, type: .uint8, data: TypedArray.uint8([0, 1, 2, 3, 4, 5, 6, 7]))
/// ```
public final class Volume {
    public let xLength: Int
    public let yLength: Int
    public let zLength: Int
    /// The voxel data type.
    public let type: MathUtils.TypedArrayKind
    /// The voxel data.
    public var data: TypedArray
    public var spacing: [Float] = [1, 1, 1]
    public var offset: [Float] = [0, 0, 0]
    public var matrix = Matrix3()
    public var inverseMatrix = Matrix3()
    public var sliceList: [VolumeSlice] = []
    public var segmentation = false
    public var RASDimensions: [Float] = []
    public var min: Float = 0
    public var max: Float = 0

    public var lowerThreshold: Float = -Float.infinity {
        didSet { for slice in sliceList { slice.geometryNeedsUpdate = true } }
    }

    public var upperThreshold: Float = Float.infinity {
        didSet { for slice in sliceList { slice.geometryNeedsUpdate = true } }
    }

    public init(
        xLength: Int,
        yLength: Int,
        zLength: Int,
        type: MathUtils.TypedArrayKind = .uint8,
        data: TypedArray,
    ) throws {
        guard xLength > 0, yLength > 0, zLength > 0,
            data.length == xLength * yLength * zLength
        else {
            throw VolumeError.invalidDimensions
        }
        guard type == data.kind else {
            throw VolumeError.invalidDataType
        }
        self.xLength = xLength
        self.yLength = yLength
        self.zLength = zLength
        self.type = type
        self.data = data
        matrix.identity()
        inverseMatrix.identity()
        RASDimensions = [Float(xLength), Float(yLength), Float(zLength)]
    }

    public func getData(_ i: Int, _ j: Int, _ k: Int) -> Float {
        data[access(i, j, k)]
    }

    public func access(_ i: Int, _ j: Int, _ k: Int) -> Int {
        k * xLength * yLength + j * xLength + i
    }

    public func reverseAccess(_ index: Int) -> [Int] {
        let plane = xLength * yLength
        let z = index / plane
        let remainder = index - z * plane
        let y = remainder / xLength
        let x = remainder - y * xLength
        return [x, y, z]
    }

    @discardableResult
    public func map(_ transform: (Float, Int) -> Float) -> Volume {
        for index in 0..<data.length {
            data[index] = transform(data[index], index)
        }
        return self
    }

    public func computeMinMax() -> [Float] {
        var minimum = Float.infinity
        var maximum = -Float.infinity
        for index in 0..<data.length {
            let value = data[index]
            if !value.isNaN {
                minimum = Swift.min(minimum, value)
                maximum = Swift.max(maximum, value)
            }
        }
        min = minimum
        max = maximum
        return [minimum, maximum]
    }

    public func extractSlice(axis: VolumeAxis, index: Int) -> VolumeSlice {
        let slice = VolumeSlice(volume: self, index: index, axis: axis)
        sliceList.append(slice)
        return slice
    }

    public func repaintAllSlices() {
        for slice in sliceList {
            slice.repaint()
        }
    }
}

public enum VolumeError: Error, Equatable, Sendable {
    case invalidDimensions
    case invalidDataType
}
