import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath

/// Utilities for packing geometry attributes into compact integer encodings.
///
/// ```js
/// import * as GeometryCompressionUtils from 'three/addons/utils/GeometryCompressionUtils.js';
/// GeometryCompressionUtils.compressNormals( geometry, 'OCT1Byte' );
/// ```
///
/// ```swift
/// GeometryCompressionUtils.compressNormals(geometry, "OCT1Byte")
/// ```
public enum GeometryCompressionUtils: Sendable {
    private static func defaultEncode(_ x: Float, _ y: Float, _ z: Float, bytes: Int) -> [Int] {
        if bytes == 1 {
            return [
                Int(((x + 1) * 0.5 * 255).rounded()),
                Int(((y + 1) * 0.5 * 255).rounded()),
                Int(((z + 1) * 0.5 * 255).rounded()),
            ]
        }
        if bytes == 2 {
            return [
                Int(((x + 1) * 0.5 * 65535).rounded()),
                Int(((y + 1) * 0.5 * 65535).rounded()),
                Int(((z + 1) * 0.5 * 65535).rounded()),
            ]
        }
        ThreeCore.ConsoleOutput.error("number of bytes must be 1 or 2")
        return [0, 0, 0]
    }

    private static func anglesEncode(_ x: Float, _ y: Float, _ z: Float) -> [UInt16] {
        let normal0 = UInt16(0.5 * (1.0 + Foundation.atan2(y, x) / Float.pi) * 65535)
        let normal1 = UInt16(0.5 * (1.0 + z) * 65535)
        return [normal0, normal1]
    }

    private static func octEncodeBest(_ x0: Float, _ y0: Float, _ z0: Float, bytes: Int) -> [Int] {
        func octDecode(_ oct: [Int]) -> (Float, Float, Float) {
            var x = Float(oct[0])
            var y = Float(oct[1])
            if bytes == 1 {
                x /= x < 0 ? 127 : 128
                y /= y < 0 ? 127 : 128
            } else if bytes == 2 {
                x /= x < 0 ? 32767 : 32768
                y /= y < 0 ? 32767 : 32768
            }
            let z = 1 - Swift.abs(x) - Swift.abs(y)
            if z < 0 {
                let tmpX = x
                x = (1 - Swift.abs(y)) * (x >= 0 ? 1 : -1)
                y = (1 - Swift.abs(tmpX)) * (y >= 0 ? 1 : -1)
            }
            let length = Foundation.sqrt(x * x + y * y + z * z)
            return (x / length, y / length, z / length)
        }

        func octEncode(_ x0: Float, _ y0: Float, _ z0: Float, xCeil: Bool, yCeil: Bool) -> [Int] {
            let denominator = Swift.abs(x0) + Swift.abs(y0) + Swift.abs(z0)
            var x = denominator == 0 ? 0 : x0 / denominator
            var y = denominator == 0 ? 0 : y0 / denominator
            let z = denominator == 0 ? 0 : z0 / denominator
            if z < 0 {
                let tempX = (1 - Swift.abs(y)) * (x >= 0 ? 1 : -1)
                let tempY = (1 - Swift.abs(x)) * (y >= 0 ? 1 : -1)
                x = tempX
                y = tempY
                var diff = 1 - Swift.abs(x) - Swift.abs(y)
                if diff > 0 {
                    diff += 0.001
                    x += x > 0 ? diff / 2 : -diff / 2
                    y += y > 0 ? diff / 2 : -diff / 2
                }
            }
            let xRound: (Float) -> Float = xCeil ? { Foundation.ceil($0) } : { Foundation.floor($0) }
            let yRound: (Float) -> Float = yCeil ? { Foundation.ceil($0) } : { Foundation.floor($0) }
            if bytes == 1 {
                return [
                    Int(xRound(x * 127.5 + (x < 0 ? 1 : 0))),
                    Int(yRound(y * 127.5 + (y < 0 ? 1 : 0))),
                ]
            }
            return [
                Int(xRound(x * 32767.5 + (x < 0 ? 1 : 0))),
                Int(yRound(y * 32767.5 + (y < 0 ? 1 : 0))),
            ]
        }

        var best = octEncode(x0, y0, z0, xCeil: false, yCeil: false)
        var dec = octDecode(best)
        var bestCos = x0 * dec.0 + y0 * dec.1 + z0 * dec.2

        var oct = octEncode(x0, y0, z0, xCeil: true, yCeil: false)
        dec = octDecode(oct)
        var currentCos = x0 * dec.0 + y0 * dec.1 + z0 * dec.2
        if currentCos > bestCos {
            best = oct
            bestCos = currentCos
        }

        oct = octEncode(x0, y0, z0, xCeil: false, yCeil: true)
        dec = octDecode(oct)
        currentCos = x0 * dec.0 + y0 * dec.1 + z0 * dec.2
        if currentCos > bestCos {
            best = oct
            bestCos = currentCos
        }

        oct = octEncode(x0, y0, z0, xCeil: true, yCeil: true)
        dec = octDecode(oct)
        currentCos = x0 * dec.0 + y0 * dec.1 + z0 * dec.2
        if currentCos > bestCos {
            best = oct
        }
        return best
    }

    private static func quantizedEncode(_ array: [Float], bytes: Int) -> (quantized: [UInt16], decodeMat: Matrix4) {
        let segments: Float = bytes == 1 ? 255 : 65535
        var decodeMat = Matrix4()
        var minValues = [Float](repeating: Float.greatestFiniteMagnitude, count: 3)
        var maxValues = [Float](repeating: -Float.greatestFiniteMagnitude, count: 3)
        var i = 0
        while i < array.count {
            for c in 0..<3 {
                minValues[c] = Swift.min(minValues[c], array[i + c])
                maxValues[c] = Swift.max(maxValues[c], array[i + c])
            }
            i += 3
        }
        decodeMat.scale(
            Vector3(
                (maxValues[0] - minValues[0]) / segments,
                (maxValues[1] - minValues[1]) / segments,
                (maxValues[2] - minValues[2]) / segments,
            )
        )
        decodeMat.elements[12] = minValues[0]
        decodeMat.elements[13] = minValues[1]
        decodeMat.elements[14] = minValues[2]
        decodeMat.transpose()
        let multiplier = (0..<3).map { c in
            maxValues[c] != minValues[c] ? segments / (maxValues[c] - minValues[c]) : 0
        }
        var quantized = [UInt16](repeating: 0, count: array.count)
        i = 0
        while i < array.count {
            for c in 0..<3 {
                let value = Foundation.floor((array[i + c] - minValues[c]) * multiplier[c])
                quantized[i + c] = UInt16(Swift.max(0, Swift.min(segments, value)))
            }
            i += 3
        }
        return (quantized, decodeMat)
    }

    private static func quantizedEncodeUV(_ array: [Float], bytes: Int) -> (quantized: [UInt16], decodeMat: Matrix3) {
        let segments: Float = bytes == 1 ? 255 : 65535
        var decodeMat = Matrix3()
        var minValues = [Float](repeating: Float.greatestFiniteMagnitude, count: 2)
        var maxValues = [Float](repeating: -Float.greatestFiniteMagnitude, count: 2)
        var i = 0
        while i < array.count {
            for c in 0..<2 {
                minValues[c] = Swift.min(minValues[c], array[i + c])
                maxValues[c] = Swift.max(maxValues[c], array[i + c])
            }
            i += 2
        }
        decodeMat.makeScale(
            (maxValues[0] - minValues[0]) / segments,
            (maxValues[1] - minValues[1]) / segments,
        )
        decodeMat.elements[6] = minValues[0]
        decodeMat.elements[7] = minValues[1]
        decodeMat.transpose()
        let multiplier = (0..<2).map { c in
            maxValues[c] != minValues[c] ? segments / (maxValues[c] - minValues[c]) : 0
        }
        var quantized = [UInt16](repeating: 0, count: array.count)
        i = 0
        while i < array.count {
            for c in 0..<2 {
                let value = Foundation.floor((array[i + c] - minValues[c]) * multiplier[c])
                quantized[i + c] = UInt16(Swift.max(0, Swift.min(segments, value)))
            }
            i += 2
        }
        return (quantized, decodeMat)
    }

    /// Compresses the normal attribute with the selected encoding method.
    public static func compressNormals(_ geometry: BufferGeometry, _ encodeMethod: AttributePackingMethod) {
        guard let normal = geometry.getAttribute(.normal, as: BufferAttribute.self) else {
            ThreeCore.ConsoleOutput.error(
                "THREE.GeometryCompressionUtils.compressNormals(): Geometry must contain normal attribute."
            )
            return
        }
        if normal.isPacked { return }
        if normal.itemSize != 3 {
            ThreeCore.ConsoleOutput.error(
                "THREE.GeometryCompressionUtils.compressNormals(): normal.itemSize is not 3, which cannot be encoded."
            )
            return
        }
        let array = normal.toArray()
        let count = normal.count
        var replacement: BufferAttribute?
        switch encodeMethod {
        case .default:
            var result = [UInt8](repeating: 0, count: count * 3)
            var idx = 0
            while idx < array.count {
                let encoded = defaultEncode(array[idx], array[idx + 1], array[idx + 2], bytes: 1)
                result[idx] = UInt8(clamping: encoded[0])
                result[idx + 1] = UInt8(clamping: encoded[1])
                result[idx + 2] = UInt8(clamping: encoded[2])
                idx += 3
            }
            replacement = Uint8BufferAttribute(result, 3, true)
            replacement?.bytes = result.count
        case .oct1Byte:
            var result = [Int8](repeating: 0, count: count * 2)
            var idx = 0
            while idx < array.count {
                let encoded = octEncodeBest(array[idx], array[idx + 1], array[idx + 2], bytes: 1)
                result[idx / 3 * 2] = Int8(clamping: encoded[0])
                result[idx / 3 * 2 + 1] = Int8(clamping: encoded[1])
                idx += 3
            }
            replacement = Int8BufferAttribute(result, 2, true)
            replacement?.bytes = result.count
        case .oct2Byte:
            var result = [Int16](repeating: 0, count: count * 2)
            var idx = 0
            while idx < array.count {
                let encoded = octEncodeBest(array[idx], array[idx + 1], array[idx + 2], bytes: 2)
                result[idx / 3 * 2] = Int16(clamping: encoded[0])
                result[idx / 3 * 2 + 1] = Int16(clamping: encoded[1])
                idx += 3
            }
            replacement = Int16BufferAttribute(result, 2, true)
            replacement?.bytes = result.count * 2
        case .angles:
            var result = [UInt16](repeating: 0, count: count * 2)
            var idx = 0
            while idx < array.count {
                let encoded = anglesEncode(array[idx], array[idx + 1], array[idx + 2])
                result[idx / 3 * 2] = encoded[0]
                result[idx / 3 * 2 + 1] = encoded[1]
                idx += 3
            }
            replacement = Uint16BufferAttribute(result, 2, true)
            replacement?.bytes = result.count * 2
        }
        guard let replacement else { return }
        replacement.needsUpdate = true
        replacement.isPacked = true
        replacement.packingMethod = encodeMethod
        geometry.setAttribute(.normal, replacement)
    }

    /// Compresses the position attribute with 16-bit quantized coordinates.
    public static func compressPositions(_ geometry: BufferGeometry) {
        guard let position = geometry.getAttribute(.position, as: BufferAttribute.self) else {
            ThreeCore.ConsoleOutput.error(
                "THREE.GeometryCompressionUtils.compressPositions(): Geometry must contain position attribute."
            )
            return
        }
        if position.isPacked { return }
        if position.itemSize != 3 {
            ThreeCore.ConsoleOutput.error(
                "THREE.GeometryCompressionUtils.compressPositions(): position.itemSize is not 3, which cannot be packed."
            )
            return
        }
        if geometry.boundingBox == nil { geometry.computeBoundingBox() }
        if geometry.boundingSphere == nil { geometry.computeBoundingSphere() }
        let result = quantizedEncode(position.toArray(), bytes: 2)
        let attribute = Uint16BufferAttribute(result.quantized, 3)
        attribute.isPacked = true
        attribute.needsUpdate = true
        attribute.bytes = result.quantized.count * 2
        geometry.setAttribute(.position, attribute)
    }

    /// Compresses the uv attribute with normalized or quantized 16-bit values.
    public static func compressUvs(_ geometry: BufferGeometry) {
        guard let uvs = geometry.getAttribute(.uv, as: BufferAttribute.self) else {
            ThreeCore.ConsoleOutput.error(
                "THREE.GeometryCompressionUtils.compressUvs(): Geometry must contain uv attribute."
            )
            return
        }
        if uvs.isPacked { return }
        let array = uvs.toArray()
        var minimum = Float.greatestFiniteMagnitude
        var maximum = -Float.greatestFiniteMagnitude
        for value in array {
            minimum = Swift.min(minimum, value)
            maximum = Swift.max(maximum, value)
        }
        let attribute: BufferAttribute
        if minimum >= -1.0 && maximum <= 1.0 {
            var result = [UInt16](repeating: 0, count: array.count)
            var i = 0
            while i < array.count {
                let encoded = defaultEncode(array[i], array[i + 1], 0, bytes: 2)
                result[i] = UInt16(clamping: encoded[0])
                result[i + 1] = UInt16(clamping: encoded[1])
                i += 2
            }
            attribute = Uint16BufferAttribute(result, 2, true)
            attribute.bytes = result.count * 2
        } else {
            let result = quantizedEncodeUV(array, bytes: 2)
            attribute = Uint16BufferAttribute(result.quantized, 2)
            attribute.bytes = result.quantized.count * 2
        }
        attribute.isPacked = true
        attribute.needsUpdate = true
        geometry.setAttribute(.uv, attribute)
    }
}
