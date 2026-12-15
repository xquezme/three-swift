import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// Utility helpers for animation clips and keyframe tracks.
///
/// ```js
/// const subclip = THREE.AnimationUtils.subclip( clip, 'clip_0_10', 0, 10, 30 );
/// ```
///
/// ```swift
/// let subclip = AnimationUtils.subclip(clip, "clip_0_10", 0, 10, 30)
/// ```
public enum AnimationUtils: Sendable {
    /// Converts an array to the requested array type.
    public static func convertArray<Element>(_ array: [Element], to _: [Element].Type) -> [Element] {
        Array(array)
    }

    /// Returns `true` when the settings carry both tangent arrays.
    public static func hasTangents(_ settings: KeyframeTrackSettings?) -> Bool {
        guard let settings else { return false }
        return settings.inTangents != nil && settings.outTangents != nil
    }

    /// Returns the indices that sort keyframe times in ascending order.
    public static func getKeyframeOrder(_ times: [Float]) -> [Int] {
        Array(times.indices).sorted { lhs, rhs in
            let difference = times[lhs] - times[rhs]
            if difference == 0 { return lhs < rhs }
            return difference < 0
        }
    }

    /// Sorts the given flat value array using a previously computed order.
    public static func sortedArray<T>(_ values: [T], _ stride: Int, _ order: [Int]) -> [T] {
        var result: [T] = []
        result.reserveCapacity(values.count)
        for sourceIndex in order {
            let offset = sourceIndex * stride
            for component in 0..<stride {
                result.append(values[offset + component])
            }
        }
        return result
    }

    /// Flattens array-of-structures keyframe data into times and values.
    public static func flattenJSON(
        _ jsonKeys: [[String: Any]],
        _ times: inout [Float],
        _ values: inout [Float],
        _ valuePropertyName: String,
    ) {
        var index = 1
        var key: [String: Any]? = jsonKeys.first

        while let current = key, current[valuePropertyName] == nil {
            key = index < jsonKeys.count ? jsonKeys[index] : nil
            index += 1
        }

        guard let firstKey = key, let firstValue = firstKey[valuePropertyName] else { return }

        if AnimationUtilsPrivateSupport.arrayOfFloats(firstValue) != nil || firstValue is [Any] {
            var currentKey: [String: Any]? = firstKey
            var currentIndex = index
            while let keyValue = currentKey {
                if let value = keyValue[valuePropertyName] {
                    if let time = AnimationUtilsPrivateSupport.floatValue(keyValue["time"]) {
                        times.append(time)
                    }
                    if let array = AnimationUtilsPrivateSupport.arrayOfFloats(value) {
                        values.append(contentsOf: array)
                    } else if let scalar = AnimationUtilsPrivateSupport.floatValue(value) {
                        values.append(scalar)
                    }
                }
                currentKey = currentIndex < jsonKeys.count ? jsonKeys[currentIndex] : nil
                currentIndex += 1
            }
        } else if firstValue is Vector3 || firstValue is Vector2 || firstValue is Vector4
            || firstValue is Color || firstValue is Quaternion || firstValue is Euler
        {
            var currentKey: [String: Any]? = firstKey
            var currentIndex = index
            while let keyValue = currentKey {
                if let value = keyValue[valuePropertyName] {
                    if let time = AnimationUtilsPrivateSupport.floatValue(keyValue["time"]) {
                        times.append(time)
                    }
                    if let vector = value as? Vector3 {
                        values.append(contentsOf: vector.toArray())
                    } else if let vector = value as? Vector2 {
                        values.append(contentsOf: vector.toArray())
                    } else if let vector = value as? Vector4 {
                        values.append(contentsOf: vector.toArray())
                    } else if let color = value as? Color {
                        values.append(contentsOf: color.toArray())
                    } else if let quaternion = value as? Quaternion {
                        values.append(contentsOf: quaternion.toArray())
                    } else if let euler = value as? Euler {
                        values.append(contentsOf: euler.toArray())
                    }
                }
                currentKey = currentIndex < jsonKeys.count ? jsonKeys[currentIndex] : nil
                currentIndex += 1
            }
        } else {
            var currentKey: [String: Any]? = firstKey
            var currentIndex = index
            while let keyValue = currentKey {
                if let value = keyValue[valuePropertyName], let scalar = AnimationUtilsPrivateSupport.floatValue(value)
                {
                    if let time = AnimationUtilsPrivateSupport.floatValue(keyValue["time"]) {
                        times.append(time)
                    }
                    values.append(scalar)
                }
                currentKey = currentIndex < jsonKeys.count ? jsonKeys[currentIndex] : nil
                currentIndex += 1
            }
        }
    }

    /// Returns a slice of the array, following JavaScript `Array#slice` bounds.
    public static func arraySlice<T>(_ array: [T], _ from: Int, _ to: Int) -> [T] {
        let count = array.count
        let start = from < 0 ? Swift.max(count + from, 0) : Swift.min(from, count)
        var end = to < 0 ? Swift.max(count + to, 0) : Swift.min(to, count)
        if end < start { end = start }
        if start >= count || end <= start { return [] }
        return Array(array[start..<end])
    }

    /// Creates a new clip containing only the segment between the given frames.
    public static func subclip(
        _ sourceClip: AnimationClip,
        _ name: String,
        _ startFrame: Float,
        _ endFrame: Float,
        _ fps: Float = 30,
    ) -> AnimationClip {
        let clip = sourceClip.clone()
        clip.name = name

        var tracks: [KeyframeTrack] = []
        for track in clip.tracks where track.sliceFrames(startFrame, endFrame, fps) {
            tracks.append(track)
        }
        clip.tracks = tracks

        var minStartTime = Float.infinity
        for track in clip.tracks {
            if let first = track.times.first, minStartTime > first {
                minStartTime = first
            }
        }

        if minStartTime.isFinite {
            for track in clip.tracks {
                track.shift(-minStartTime)
            }
        }

        clip.resetDuration()
        return clip
    }

    /// Converts the keyframes of a clip to an additive format.
    public static func makeClipAdditive(
        _ targetClip: AnimationClip,
        _ referenceFrame: Float = 0,
        _ referenceClip: AnimationClip? = nil,
        _ fps: Float = 30,
    ) -> AnimationClip {
        let referenceClip = referenceClip ?? targetClip
        let fps = fps <= 0 ? 30 : fps
        let referenceTime = referenceFrame / fps

        for referenceTrack in referenceClip.tracks {
            let referenceTrackType = referenceTrack.ValueTypeName
            if referenceTrackType == .bool || referenceTrackType == .string { continue }

            guard
                let targetTrack = targetClip.tracks.first(where: {
                    $0.name == referenceTrack.name && $0.ValueTypeName == referenceTrackType
                })
            else { continue }

            let referenceValueSize = referenceTrack.getValueSize()
            let referenceOffset = referenceTrack.isCubicSplineTrack ? referenceValueSize / 3 : 0
            var referenceValue: [Float]

            let lastIndex = referenceTrack.times.count - 1
            if referenceTime <= referenceTrack.times[0] {
                let floats = referenceTrack.floatValuesSnapshot ?? []
                referenceValue = Array(floats[referenceOffset..<(referenceValueSize - referenceOffset)])
            } else if referenceTime >= referenceTrack.times[lastIndex] {
                let floats = referenceTrack.floatValuesSnapshot ?? []
                let start = lastIndex * referenceValueSize + referenceOffset
                let end = Swift.min(floats.count, start + referenceValueSize - referenceOffset)
                referenceValue = Array(floats[start..<end])
            } else {
                var interpolant = referenceTrack.createInterpolant()
                let evaluated = interpolant.evaluate(referenceTime)
                referenceValue = Array(evaluated.prefix(referenceValueSize))
            }

            if referenceTrackType == .quaternion {
                var quaternion = Quaternion()
                quaternion.fromArray(referenceValue)
                quaternion.normalize()
                quaternion.conjugate()
                referenceValue = quaternion.toArray()
            }

            guard var targetValues = targetTrack.floatValuesSnapshot else { continue }
            let targetValueSize = targetTrack.getValueSize()
            let targetOffset = targetTrack.isCubicSplineTrack ? targetValueSize / 3 : 0
            let numTimes = targetTrack.times.count
            for j in 0..<numTimes {
                let valueStart = j * targetValueSize + targetOffset
                if referenceTrackType == .quaternion {
                    let source = targetValues
                    var destination = targetValues
                    Quaternion.multiplyQuaternionsFlat(
                        &destination,
                        valueStart,
                        referenceValue,
                        0,
                        source,
                        valueStart,
                    )
                    targetValues = destination
                } else {
                    let valueEnd = targetValueSize - targetOffset * 2
                    for k in 0..<valueEnd {
                        targetValues[valueStart + k] -= referenceValue[k]
                    }
                }
            }
            targetTrack.replaceFloatValues(targetValues)
        }

        targetClip.blendMode = AdditiveAnimationBlendMode
        return targetClip
    }
}

private enum AnimationUtilsPrivateSupport: Sendable {
    fileprivate static func arrayOfFloats(_ value: Any) -> [Float]? {
        if let values = value as? [Float] { return values }
        if let values = value as? [Double] { return values.map { Float($0) } }
        if let values = value as? [Int] { return values.map { Float($0) } }
        if let values = value as? [Any] {
            var result: [Float] = []
            for element in values {
                guard let converted = AnimationUtilsPrivateSupport.floatValue(element) else { return nil }
                result.append(converted)
            }
            return result
        }
        return nil
    }

    fileprivate static func floatValue(_ value: Any?) -> Float? {
        if let value = value as? Float { return value }
        if let value = value as? Double { return Float(value) }
        if let value = value as? Int { return Float(value) }
        if let value = value as? NSNumber { return value.floatValue }
        return nil
    }
}
