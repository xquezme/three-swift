import CoreGraphics
import Foundation

/// Sentinel ray length used for environment misses.
public let ENV_RAY_LENGTH: Float = 1e4
/// Classification threshold for `ENV_RAY_LENGTH`.
public let ENV_RAY_LENGTH_THRESHOLD: Float = 1e3

/// Generalized Trowbridge-Reitz normal distribution.
nonisolated(unsafe) public let D_GTR: FunctionNode = FunctionNode.native(
    "D_GTR",
    inputs: [("roughness", "float"), ("NoH", "float"), ("k", "float")],
    returnType: "float",
    code: """
        float {name}(float roughness, float NoH, float k) {
            float a2 = roughness * roughness;
            float NoH2 = NoH * NoH;
            float base = NoH2 * (a2 - 1.0) + 1.0;
            return a2 / (3.141592653589793 * pow(base, k));
        }
        """,
)

/// Smith G1 geometric shadowing term.
nonisolated(unsafe) public let SmithG: FunctionNode = FunctionNode.native(
    "SmithG",
    inputs: [("NDotX", "float"), ("alpha", "float")],
    returnType: "float",
    code: """
        float {name}(float NDotX, float alpha) {
            float a2 = alpha * alpha;
            float NDotX2 = NDotX * NDotX;
            return (2.0 * NDotX) / (NDotX + sqrt(a2 + (1.0 - a2) * NDotX2));
        }
        """,
)

/// Combined Smith geometry term.
nonisolated(unsafe) public let GeometryTerm: FunctionNode = FunctionNode.native(
    "GeometryTerm",
    inputs: [("NoL", "float"), ("NoV", "float"), ("alphaG", "float")],
    returnType: "float",
    code: """
        float gt_smith_(float NDotX, float alpha) {
            float a2 = alpha * alpha;
            float NDotX2 = NDotX * NDotX;
            return (2.0 * NDotX) / (NDotX + sqrt(a2 + (1.0 - a2) * NDotX2));
        }
        float {name}(float NoL, float NoV, float alphaG) {
            return gt_smith_(NoV, alphaG) * gt_smith_(NoL, alphaG);
        }
        """,
)

/// Schlick Fresnel reflectance.
nonisolated(unsafe) public let F_Schlick: FunctionNode = FunctionNode.native(
    "F_Schlick",
    inputs: [("f0", "vec3"), ("theta", "float"), ("f90", "float")],
    returnType: "vec3",
    code: """
        float3 {name}(float3 f0, float theta, float f90) {
            float oneMinus = 1.0 - theta;
            float oneMinus2 = oneMinus * oneMinus;
            float oneMinus5 = oneMinus2 * oneMinus2 * oneMinus;
            return f0 + (float3(f90) - f0) * oneMinus5;
        }
        """,
)

/// Specular dominant factor for parallax-corrected ray length.
nonisolated(unsafe) public let getSpecularDominantFactor: FunctionNode = FunctionNode.native(
    "getSpecularDominantFactor",
    inputs: [("NoV", "float"), ("roughness", "float")],
    returnType: "float",
    code: """
        float {name}(float NoV, float roughness) {
            float a = 0.298475 * log(39.4115 - 39.0029 * roughness);
            float f = pow(1.0 - NoV, 10.8649) * (1.0 - a) + a;
            return clamp(f, 0.0, 1.0);
        }
        """,
)

/// Equirectangular UV to direction conversion.
nonisolated(unsafe) public let equirectUvToDir: FunctionNode = FunctionNode.native(
    "equirectUvToDir",
    inputs: [("uvIn", "vec2")],
    returnType: "vec3",
    code: """
        float3 {name}(float2 uvIn) {
            float phi = uvIn.x * 6.283185307179586 - 3.141592653589793;
            float lat = (uvIn.y - 0.5) * 3.141592653589793;
            float cosLat = cos(lat);
            return normalize(float3(cosLat * cos(phi), sin(lat), cosLat * sin(phi)));
        }
        """,
)

/// Solid-angle PDF of a direction under equirectangular mapping.
nonisolated(unsafe) public let equirectDirPdf: FunctionNode = FunctionNode.native(
    "equirectDirPdf",
    inputs: [("direction", "vec3")],
    returnType: "float",
    code: """
        float {name}(float3 direction) {
            float u = 0.5 + atan2(direction.z, direction.x) / 6.283185307179586;
            float v = 0.5 + asin(clamp(direction.y, -1.0, 1.0)) / 3.141592653589793;
            float sinTheta = sin(v * 3.141592653589793);
            if (abs(sinTheta) < 1e-6) return 0.0;
            return 1.0 / (2.0 * 3.141592653589793 * 3.141592653589793 * sinTheta);
        }
        """,
)

/// MIS power heuristic with beta = 2.
nonisolated(unsafe) public let misPowerHeuristic: FunctionNode = FunctionNode.native(
    "misPowerHeuristic",
    inputs: [("pdfA", "float"), ("pdfB", "float")],
    returnType: "float",
    code: """
        float {name}(float pdfA, float pdfB) {
            float a2 = pdfA * pdfA;
            float b2 = pdfB * pdfB;
            return a2 / (a2 + b2);
        }
        """,
)
nonisolated(unsafe) private let sampleGGXVNDF: FunctionNode = FunctionNode.native(
    "SampleGGXVNDF",
    inputs: [("V", "vec3"), ("ax", "float"), ("ay", "float"), ("r1", "float"), ("r2", "float")],
    returnType: "vec3",
    code: """
        float3 {name}(float3 V, float ax, float ay, float r1, float r2) {
            float3 wiStd = normalize(float3(ax * V.x, ay * V.y, V.z));
            float a = min(ax, ay);
            float s = 1.0 + length(V.xy);
            float a2 = a * a;
            float s2 = s * s;
            float k = (1.0 - a2) * s2 / (s2 + a2 * V.z * V.z);
            float b = wiStd.z * k;
            float phi = 6.283185307179586 * r1;
            float z = (1.0 - r2) * (1.0 + b) - b;
            float sinTheta = sqrt(max(0.0, 1.0 - z * z));
            float3 c = float3(sinTheta * cos(phi), sinTheta * sin(phi), z);
            float3 wmStd = c + wiStd;
            return normalize(float3(ax * wmStd.x, ay * wmStd.y, max(0.0, wmStd.z)));
        }
        """,
)
nonisolated(unsafe) private let ggxPdfNode: FunctionNode = FunctionNode.native(
    "GGXVNDFPdf",
    inputs: [("NoH", "float"), ("NoV", "float"), ("roughness", "float")],
    returnType: "float",
    code: """
        float {name}(float NoH, float NoV, float roughness) {
            float a2 = roughness * roughness;
            float NoH2 = NoH * NoH;
            float base = NoH2 * (a2 - 1.0) + 1.0;
            float D = a2 / (3.141592653589793 * base * base);
            float sinV2 = max(0.0, 1.0 - NoV * NoV);
            float s = 1.0 + sqrt(sinV2);
            float s2 = s * s;
            float k = (1.0 - a2) * s2 / (s2 + a2 * NoV * NoV);
            float t = sqrt(a2 * sinV2 + NoV * NoV);
            return D / max(1e-6, 2.0 * (k * NoV + t));
        }
        """,
)

/// Structure returned by `ggxReflectionSample`.
nonisolated(unsafe) public let ggxReflectionStructType: StructTypeNode = StructTypeNode(
    [
        StructType.StructMember(name: "reflectDir", type: "vec3"),
        StructType.StructMember(name: "sampleWeight", type: "vec3"),
        StructType.StructMember(name: "pdf", type: "float"),
        StructType.StructMember(name: "NdotV", type: "float"),
        StructType.StructMember(name: "alpha", type: "float"),
        StructType.StructMember(name: "f90", type: "float"),
        StructType.StructMember(name: "f0", type: "vec3"),
    ],
    name: "GGXReflectionStruct",
)
extension Node {
    /// Importance-samples the GGX/VNDF specular lobe.
    public func ggxReflectionSample(
        _ V: Node,
        _ roughness: Node,
        _ metalness: Node,
        _ albedo: Node,
        _ Xi: Node,
        f0: Node? = nil,
        f90: Node? = nil,
    ) -> StructNode {
        let f0Node = f0 ?? ConstNode(float: 0.04).vec3().mix(albedo, metalness)
        let f90Node = f90 ?? ConstNode(float: 1)
        let a = roughness.mul(roughness).max(0.001)
        let up = self.z.abs().lessThan(0.999).select(
            ConstNode(float: 0).vec3(ConstNode(float: 0), ConstNode(float: 1)),
            ConstNode(float: 1).vec3(ConstNode(float: 0), ConstNode(float: 0)),
        )
        let T = up.cross(self).normalize()
        let B = self.cross(T).normalize()
        let Vlocal = T.dot(V).vec3(B.dot(V), self.dot(V))
        let sampledH = sampleGGXVNDF.call([Vlocal, a, a, Xi.x, Xi.y])
        let Hlocal = sampledH.z.lessThan(0).select(sampledH.negate(), sampledH)
        let h = T.mul(Hlocal.x).add(B.mul(Hlocal.y)).add(self.mul(Hlocal.z)).normalize()
        let L = V.negate().reflect(h).normalize()
        let H = V.add(L).normalize()
        let NdotV = ConstNode(float: 0).max(self.dot(V))
        let NdotL = ConstNode(float: 0).max(self.dot(L))
        let NdotH = ConstNode(float: 0).max(self.dot(H))
        let VdotH = ConstNode(float: 0).max(V.dot(H))
        let fresnel = ThreeNodes.F_Schlick.call([f0Node, VdotH, f90Node])
        let pdf = ggxPdfNode.call([NdotH, NdotV, a])
        let a2 = a.mul(a)
        let sinV2 = ConstNode(float: 0).max(NdotV.mul(NdotV).oneMinus())
        let sB = ConstNode(float: 1).add(sinV2.sqrt())
        let s2B = sB.mul(sB)
        let kB = a2.oneMinus().mul(s2B).div(s2B.add(a2.mul(NdotV).mul(NdotV)))
        let tB = a2.mul(sinV2).add(NdotV.mul(NdotV)).sqrt()
        let glossyWeight = fresnel.mul(GeometryTerm.call([NdotL, NdotV, a])).mul(kB.mul(NdotV).add(tB)).div(
            ConstNode(float: 2).mul(NdotV).max(ConstNode(float: 1e-4))
        )
        return StructNode(
            ggxReflectionStructType,
            values: [
                "reflectDir": L,
                "sampleWeight": glossyWeight,
                "pdf": pdf,
                "NdotV": NdotV,
                "alpha": a,
                "f90": f90Node,
                "f0": f0Node,
            ],
        )
    }
}
