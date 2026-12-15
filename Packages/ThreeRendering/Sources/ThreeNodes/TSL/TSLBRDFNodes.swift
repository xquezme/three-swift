import CoreGraphics
import Foundation

// MARK: - Fresnel and normal distribution
extension Node {
    /// Evaluates the Epic optimized Schlick Fresnel approximation.
    ///
    /// ```js
    /// const fresnel = F_Schlick( { f0: float( 0.04 ), f90: float( 1 ), dotVH: float( 0.6 ) } );
    /// ```
    ///
    /// ```swift
    /// let fresnel = F_Schlick(f0: float(0.04), f90: float(1), dotVH: float(0.6))
    /// ```
    public func F_Schlick(f90: Node, dotVH: Node) -> Node {
        let fresnel = dotVH.mul(-5.55473).sub(6.98316).mul(dotVH).exp2()
        return self.mul(fresnel.oneMinus()).add(f90.mul(fresnel))
    }
}
extension Node {
    /// Evaluates the GGX normal distribution function.
    ///
    /// ```js
    /// const D = D_GGX( { alpha: float( 0.5 ), dotNH: float( 0.9 ) } );
    /// ```
    ///
    /// ```swift
    /// let D = D_GGX(alpha: float(0.5), dotNH: float(0.9))
    /// ```
    public func D_GGX(dotNH: Node) -> Node {
        dGGXFunction.call([self, dotNH])
    }
}
extension Node {
    /// Evaluates the anisotropic GGX normal distribution function.
    ///
    /// ```js
    /// const D = D_GGX_Anisotropic( { alphaT: float( 0.3 ), alphaB: float( 0.6 ), dotNH: float( 0.8 ), dotTH: float( 0.2 ), dotBH: float( 0.1 ) } );
    /// ```
    ///
    /// ```swift
    /// let D = D_GGX_Anisotropic(alphaT: float(0.3), alphaB: float(0.6), dotNH: float(0.8), dotTH: float(0.2), dotBH: float(0.1))
    /// ```
    public func D_GGX_Anisotropic(
        alphaB: Node,
        dotNH: Node,
        dotTH: Node,
        dotBH: Node,
    ) -> Node {
        dGGXAnisotropicFunction.call([self, alphaB, dotNH, dotTH, dotBH])
    }
}
extension Node {
    /// Inverts the classic Schlick Fresnel approximation to recover `f0`.
    ///
    /// ```js
    /// const f0 = Schlick_to_F0( { f: vec3( 0.5 ), f90: float( 1 ), dotVH: float( 0.7 ) } );
    /// ```
    ///
    /// ```swift
    /// let f0 = Schlick_to_F0(f: vec3(0.5, 0.5, 0.5), f90: float(1), dotVH: float(0.7))
    /// ```
    public func Schlick_to_F0(f90: Node, dotVH: Node) -> Node {
        schlickToF0Function.call([self, f90, dotVH])
    }
}
extension Node {
    /// Evaluates the Smith-correlated GGX visibility term.
    ///
    /// ```js
    /// const V = V_GGX_SmithCorrelated( { alpha: float( 0.5 ), dotNL: float( 0.8 ), dotNV: float( 0.6 ) } );
    /// ```
    ///
    /// ```swift
    /// let V = V_GGX_SmithCorrelated(alpha: float(0.5), dotNL: float(0.8), dotNV: float(0.6))
    /// ```
    public func V_GGX_SmithCorrelated(dotNL: Node, dotNV: Node) -> Node {
        vGGXSmithCorrelatedFunction.call([self, dotNL, dotNV])
    }
}
extension Node {
    /// Evaluates the anisotropic Smith-correlated GGX visibility term.
    ///
    /// ```js
    /// const V = V_GGX_SmithCorrelated_Anisotropic( { alphaT: float( 0.3 ), alphaB: float( 0.6 ), dotTV: float( 0.2 ), dotBV: float( 0.4 ), dotTL: float( 0.1 ), dotBL: float( 0.3 ), dotNV: float( 0.5 ), dotNL: float( 0.7 ) } );
    /// ```
    ///
    /// ```swift
    /// let V = V_GGX_SmithCorrelated_Anisotropic(alphaT: float(0.3), alphaB: float(0.6), dotTV: float(0.2), dotBV: float(0.4), dotTL: float(0.1), dotBL: float(0.3), dotNV: float(0.5), dotNL: float(0.7))
    /// ```
    public func V_GGX_SmithCorrelated_Anisotropic(
        alphaB: Node,
        dotTV: Node,
        dotBV: Node,
        dotTL: Node,
        dotBL: Node,
        dotNV: Node,
        dotNL: Node,
    ) -> Node {
        vGGXSmithCorrelatedAnisotropicFunction.call([
            self, alphaB, dotTV, dotBV, dotTL, dotBL, dotNV, dotNL,
        ])
    }
}

// MARK: - Diffuse BRDF
extension Node {
    /// Evaluates the Lambertian diffuse BRDF.
    ///
    /// ```js
    /// const color = BRDF_Lambert( { diffuseColor: vec3( 0.8, 0.4, 0.2 ) } );
    /// ```
    ///
    /// ```swift
    /// let color = BRDF_Lambert(diffuseColor: vec3(0.8, 0.4, 0.2))
    /// ```
    public func BRDF_Lambert() -> Node {
        brdfLambertFunction.call([self])
    }
}
extension Node {
    /// Evaluates the EON energy-preserving rough diffuse BRDF.
    ///
    /// ```js
    /// const color = BRDF_EON( { lightDirection, diffuseColor: vec3( 0.8, 0.4, 0.2 ), roughness: float( 0.7 ), normalView, viewDirection } );
    /// ```
    ///
    /// ```swift
    /// let color = BRDF_EON(lightDirection: lightDirection, diffuseColor: vec3(0.8, 0.4, 0.2), roughness: float(0.7), normalView: normalView, viewDirection: viewDirection)
    /// ```
    public func BRDF_EON(
        diffuseColor: Node,
        roughness: Node,
        normalView: Node? = nil,
        viewDirection: Node? = nil,
    ) -> Node {
        let normal = normalView ?? NormalNode(.view)
        let view = viewDirection ?? PositionNode(.viewDirection)
        let rho = diffuseColor.clamp(0, 1)
        let dotNL = normal.dot(self).clamp(0, 1)
        let dotNV = normal.dot(view).clamp(0, 1)
        let s = self.dot(view).sub(dotNL.mul(dotNV))
        let sOverT = s.greaterThan(0).select(s.div(dotNL.max(dotNV).max(eonEpsilon)), s)
        let A = roughness.mul(eonACoefficient).add(1).reciprocal()
        let singleScatter =
            rho
            .mul(1 / Float.pi)
            .mul(A)
            .mul(roughness.mul(sOverT).add(1))

        let averageAlbedo = A.mul(roughness.mul(eonAverageAlbedoCoefficient).add(1))
        let albedoV = (dotNV).eonDirectionalAlbedo(roughness: roughness, A: A)
        let albedoL = (dotNL).eonDirectionalAlbedo(roughness: roughness, A: A)
        let rhoMultiScatter =
            rho
            .mul(rho)
            .mul(averageAlbedo)
            .div(rho.mul(averageAlbedo.oneMinus()).oneMinus().max(eonEpsilon))
        let multiScatter =
            rhoMultiScatter
            .mul(1 / Float.pi)
            .mul(albedoV.oneMinus().max(eonEpsilon))
            .mul(albedoL.oneMinus().max(eonEpsilon))
            .div(averageAlbedo.oneMinus().max(eonEpsilon))
        let eon = singleScatter.add(multiScatter)
        return roughness.lessThanEqual(eonEpsilon).select(rho.mul(1 / Float.pi), eon)
    }
}
extension Node {
    /// Returns the directional albedo of the EON diffuse BRDF.
    ///
    /// ```js
    /// const albedo = EON_DirectionalAlbedo( { diffuseColor: vec3( 0.8, 0.4, 0.2 ), roughness: float( 0.7 ), dotNV: float( 0.3 ) } );
    /// ```
    ///
    /// ```swift
    /// let albedo = EON_DirectionalAlbedo(diffuseColor: vec3(0.8, 0.4, 0.2), roughness: float(0.7), dotNV: float(0.3))
    /// ```
    public func EON_DirectionalAlbedo(
        roughness: Node,
        dotNV: Node,
    ) -> Node {
        let rho = self.clamp(0, 1)
        let A = roughness.mul(eonACoefficient).add(1).reciprocal()
        let directionalAlbedo = (dotNV.clamp(0, 1)).eonDirectionalAlbedo(roughness: roughness, A: A)
        let averageAlbedo = A.mul(roughness.mul(eonAverageAlbedoCoefficient).add(1))
        let rhoMultiScatter =
            rho
            .mul(rho)
            .mul(averageAlbedo)
            .div(rho.mul(averageAlbedo.oneMinus()).oneMinus().max(eonEpsilon))
        let eonAlbedo =
            rho
            .mul(directionalAlbedo)
            .add(rhoMultiScatter.mul(directionalAlbedo.oneMinus()))
        return roughness.lessThanEqual(eonEpsilon).select(rho, eonAlbedo)
    }
}

// MARK: - Specular BRDF
extension Node {
    /// Evaluates the GGX specular BRDF.
    ///
    /// ```js
    /// const brdf = BRDF_GGX( { lightDirection, f0: float( 0.04 ), f90: float( 1 ), roughness: float( 0.5 ), normalView, viewDirection } );
    /// ```
    ///
    /// ```swift
    /// let brdf = BRDF_GGX(lightDirection: lightDirection, f0: float(0.04), f90: float(1), roughness: float(0.5), normalView: normalView, viewDirection: viewDirection)
    /// ```
    public func BRDF_GGX(
        f0: Node,
        f90: Node,
        roughness: Node,
        f: Node? = nil,
        normalView: Node? = nil,
        viewDirection: Node? = nil,
        iridescence: Node? = nil,
        anisotropyT: Node? = nil,
        anisotropyB: Node? = nil,
        alphaT: Node? = nil,
        useIridescence: Bool = false,
        useAnisotropy: Bool = false,
    ) -> Node {
        let normal = normalView ?? NormalNode(.view)
        let view = viewDirection ?? PositionNode(.viewDirection)
        let alpha = roughness.max(0.045).pow2()
        let halfDir = self.add(view).normalize()

        let dotNL = normal.dot(self).clamp(0, 1)
        let dotNV = normal.dot(view).clamp(0, 1)
        let dotNH = normal.dot(halfDir).clamp(0, 1)
        let dotVH = view.dot(halfDir).clamp(0, 1)

        var fresnel = f0.F_Schlick(f90: f90, dotVH: dotVH)
        if useIridescence, let f, let iridescence {
            fresnel = fresnel.mix(f, iridescence)
        }

        let visibility: Node
        let distribution: Node
        if useAnisotropy,
            let anisotropyT,
            let anisotropyB,
            let alphaT
        {
            let dotTL = anisotropyT.dot(self)
            let dotTV = anisotropyT.dot(view)
            let dotTH = anisotropyT.dot(halfDir)
            let dotBL = anisotropyB.dot(self)
            let dotBV = anisotropyB.dot(view)
            let dotBH = anisotropyB.dot(halfDir)
            let clampedAlphaT = alphaT.max(alpha)
            visibility = clampedAlphaT.V_GGX_SmithCorrelated_Anisotropic(
                alphaB: alpha,
                dotTV: dotTV,
                dotBV: dotBV,
                dotTL: dotTL,
                dotBL: dotBL,
                dotNV: dotNV,
                dotNL: dotNL,
            )
            distribution = clampedAlphaT.D_GGX_Anisotropic(alphaB: alpha, dotNH: dotNH, dotTH: dotTH, dotBH: dotBH)
        } else {
            visibility = alpha.V_GGX_SmithCorrelated(dotNL: dotNL, dotNV: dotNV)
            distribution = alpha.D_GGX(dotNH: dotNH)
        }

        return fresnel.mul(visibility).mul(distribution)
    }
}

// MARK: - Distance attenuation
extension Node {
    /// Returns the distance falloff of a point or spot light.
    ///
    /// ```js
    /// const attenuation = getDistanceAttenuation( { lightDistance: float( 4 ), cutoffDistance: float( 10 ), decayExponent: float( 2 ) } );
    /// ```
    ///
    /// ```swift
    /// let attenuation = getDistanceAttenuation(lightDistance: float(4), cutoffDistance: float(10), decayExponent: float(2))
    /// ```
    public func getDistanceAttenuation(
        cutoffDistance: Node,
        decayExponent: Node,
    ) -> Node {
        let distanceFalloff = self.pow(decayExponent).max(0.01).reciprocal()
        let window = self.div(cutoffDistance).pow4().oneMinus().clamp(0, 1).pow2()
        return cutoffDistance.greaterThan(0).select(distanceFalloff.mul(window), distanceFalloff)
    }
}

// MARK: - EON helper functions
nonisolated(unsafe) private let eonEpsilon: ConstNode = ConstNode(float: 1e-7)
private let eonACoefficient = Float(0.5 - 2.0 / (3.0 * Double.pi))
private let eonAverageAlbedoCoefficient = Float(2.0 / 3.0 - 28.0 / (15.0 * Double.pi))

extension Node {
    fileprivate func eonDirectionalAlbedo(roughness: Node, A: Node) -> Node {
        let muComp = self.oneMinus()
        let gOverPi = muComp.mul(
            muComp.mul(
                muComp.mul(
                    muComp.mul(0.0714429953).sub(0.332181442)
                ).add(0.491881867)
            ).add(0.0571085289)
        )
        return A.mul(roughness.mul(gOverPi).add(1))
    }
}

// MARK: - Native MSL BRDF functions
nonisolated(unsafe) private let dGGXFunction: FunctionNode = FunctionNode.native(
    "D_GGX",
    inputs: [("alpha", "float"), ("dotNH", "float")],
    returnType: "float",
    code: """
        float {name}(float alpha, float dotNH) {
            float a2 = alpha * alpha;
            float denom = 1.0 - dotNH * dotNH * (1.0 - a2);
            return a2 / (denom * denom) * 0.31830988618379069;
        }
        """,
)
nonisolated(unsafe) private let dGGXAnisotropicFunction: FunctionNode = FunctionNode.native(
    "D_GGX_Anisotropic",
    inputs: [
        ("alphaT", "float"),
        ("alphaB", "float"),
        ("dotNH", "float"),
        ("dotTH", "float"),
        ("dotBH", "float"),
    ],
    returnType: "float",
    code: """
        float {name}(float alphaT, float alphaB, float dotNH, float dotTH, float dotBH) {
            float a2 = alphaT * alphaB;
            float3 v = float3(alphaB * dotTH, alphaT * dotBH, a2 * dotNH);
            float v2 = dot(v, v);
            float w2 = a2 / v2;
            return 0.31830988618379069 * a2 * w2 * w2;
        }
        """,
)
nonisolated(unsafe) private let schlickToF0Function: FunctionNode = FunctionNode.native(
    "Schlick_to_F0",
    inputs: [("f", "vec3"), ("f90", "float"), ("dotVH", "float")],
    returnType: "vec3",
    code: """
        float3 {name}(float3 f, float f90, float dotVH) {
            float x = clamp(1.0 - dotVH, 0.0, 1.0);
            float x2 = x * x;
            float x5 = clamp(x * x2 * x2, 0.0, 0.9999);
            return (f - float3(f90) * x5) / float3(1.0 - x5);
        }
        """,
)
nonisolated(unsafe) private let vGGXSmithCorrelatedFunction: FunctionNode = FunctionNode.native(
    "V_GGX_SmithCorrelated",
    inputs: [("alpha", "float"), ("dotNL", "float"), ("dotNV", "float")],
    returnType: "float",
    code: """
        float {name}(float alpha, float dotNL, float dotNV) {
            float a2 = alpha * alpha;
            float gv = dotNL * sqrt(a2 + (1.0 - a2) * dotNV * dotNV);
            float gl = dotNV * sqrt(a2 + (1.0 - a2) * dotNL * dotNL);
            return 0.5 / max(gv + gl, 1e-6);
        }
        """,
)
nonisolated(unsafe) private let vGGXSmithCorrelatedAnisotropicFunction: FunctionNode = FunctionNode.native(
    "V_GGX_SmithCorrelated_Anisotropic",
    inputs: [
        ("alphaT", "float"),
        ("alphaB", "float"),
        ("dotTV", "float"),
        ("dotBV", "float"),
        ("dotTL", "float"),
        ("dotBL", "float"),
        ("dotNV", "float"),
        ("dotNL", "float"),
    ],
    returnType: "float",
    code: """
        float {name}(float alphaT, float alphaB, float dotTV, float dotBV, float dotTL, float dotBL, float dotNV, float dotNL) {
            float gv = dotNL * length(float3(alphaT * dotTV, alphaB * dotBV, dotNV));
            float gl = dotNV * length(float3(alphaT * dotTL, alphaB * dotBL, dotNL));
            return 0.5 / max(gv + gl, 1e-6);
        }
        """,
)
nonisolated(unsafe) private let brdfLambertFunction: FunctionNode = FunctionNode.native(
    "BRDF_Lambert",
    inputs: [("diffuseColor", "vec3")],
    returnType: "vec3",
    code: """
        float3 {name}(float3 diffuseColor) {
            return diffuseColor * 0.31830988618379069;
        }
        """,
)
