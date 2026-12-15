import CoreGraphics
import Foundation

/// Optimized AABB clipping for temporal anti-aliasing.
nonisolated(unsafe) public let clipAABB: FunctionNode = FunctionNode.native(
    "clipAABB",
    inputs: [("currentColor", "vec4"), ("historyColor", "vec4"), ("minColor", "vec4"), ("maxColor", "vec4")],
    returnType: "vec4",
    code: """
        float4 {name}(float4 currentColor, float4 historyColor, float4 minColor, float4 maxColor) {
            float3 pClip = (maxColor.rgb + minColor.rgb) * 0.5;
            float3 eClip = (maxColor.rgb - minColor.rgb) * 0.5 + 1e-7;
            float4 vClip = historyColor - float4(pClip, currentColor.a);
            float3 vUnit = vClip.xyz / eClip;
            float3 absUnit = abs(vUnit);
            float maxUnit = max(absUnit.x, max(absUnit.y, absUnit.z));
            return maxUnit > 1.0 ? float4(pClip, currentColor.a) + vClip / maxUnit : historyColor;
        }
        """,
)

/// Blends current and history color with luminance-weighted flicker reduction.
nonisolated(unsafe) public let flickerReduction: FunctionNode = FunctionNode.native(
    "flickerReduction",
    inputs: [("currentColor", "vec4"), ("historyColor", "vec4"), ("currentWeight", "float")],
    returnType: "vec4",
    code: """
        float fr_luminance_(float3 c) { return dot(c, float3(0.2126, 0.7152, 0.0722)); }
        float4 {name}(float4 currentColor, float4 historyColor, float currentWeight) {
            float3 compressedCurrent = currentColor.rgb / (max(currentColor.r, max(currentColor.g, currentColor.b)) + 1.0);
            float3 compressedHistory = historyColor.rgb / (max(historyColor.r, max(historyColor.g, historyColor.b)) + 1.0);
            float luminanceCurrent = fr_luminance_(compressedCurrent);
            float luminanceHistory = fr_luminance_(compressedHistory);
            float weightCurrent = currentWeight / (luminanceCurrent + 1.0);
            float weightHistory = (1.0 - currentWeight) / (luminanceHistory + 1.0);
            return (currentColor * weightCurrent + historyColor * weightHistory) / max(weightCurrent + weightHistory, 0.00001);
        }
        """,
)

extension Int {
    /// Computes Halton(2, 3) jitter offsets for this sample count.
    public func computeHaltonOffsets() -> [[Float]] {
        guard self > 0 else { return [] }
        return (0..<self).map { index in
            [(index + 1).halton(base: 2), (index + 1).halton(base: 3)]
        }
    }

    private func halton(base: Int) -> Float {
        var i = self
        var fraction: Float = 1
        var result: Float = 0
        while i > 0 {
            fraction /= Float(base)
            result += fraction * Float(i % base)
            i /= base
        }
        return result
    }
}
