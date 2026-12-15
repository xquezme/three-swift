import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

// MARK: - Mapped input sets

/// Input names applied by the `standard_surface` mapper.
public let mappedStandardSurfaceInputs: Set<String> = [
    "base",
    "base_color",
    "specular_roughness",
    "metalness",
    "specular",
    "specular_color",
    "specular_anisotropy",
    "specular_rotation",
    "transmission",
    "transmission_color",
    "transmission_depth",
    "thin_film_thickness",
    "thin_film_IOR",
    "sheen",
    "sheen_color",
    "sheen_roughness",
    "coat",
    "coat_color",
    "coat_roughness",
    "coat_normal",
    "normal",
    "opacity",
    "specular_IOR",
    "emission",
    "emission_color",
]

/// Input names applied by the `gltf_pbr` mapper.
public let mappedGltfPbrInputs: Set<String> = [
    "base_color",
    "occlusion",
    "roughness",
    "metallic",
    "normal",
    "transmission",
    "specular",
    "specular_color",
    "ior",
    "alpha",
    "alpha_mode",
    "alpha_cutoff",
    "iridescence",
    "iridescence_ior",
    "iridescence_thickness",
    "sheen_color",
    "sheen_roughness",
    "clearcoat",
    "clearcoat_roughness",
    "clearcoat_normal",
    "emissive",
    "emissive_strength",
    "attenuation_distance",
    "attenuation_color",
    "thickness",
    "dispersion",
    "anisotropy_strength",
    "anisotropy_rotation",
]

/// Input names applied by the `open_pbr_surface` mapper.
public let mappedOpenPbrInputs: Set<String> = [
    "base_weight",
    "base_color",
    "specular_weight",
    "specular_color",
    "specular_roughness",
    "base_metalness",
    "specular_roughness_anisotropy",
    "specular_ior",
    "coat_weight",
    "coat_ior",
    "coat_color",
    "coat_roughness",
    "geometry_coat_normal",
    "fuzz_weight",
    "fuzz_color",
    "fuzz_roughness",
    "transmission_weight",
    "transmission_color",
    "transmission_depth",
    "transmission_dispersion_scale",
    "transmission_dispersion_abbe_number",
    "geometry_normal",
    "geometry_opacity",
    "geometry_thin_walled",
    "thin_film_weight",
    "thin_film_thickness",
    "thin_film_ior",
    "emission_color",
    "emission_luminance",
]

private let mappedSurfaceUnlitInputs: Set<String> = [
    "emission",
    "emission_color",
    "transmission",
    "transmission_color",
    "opacity",
]

private let materialXSurfaceCategoryOrder: [String] = [
    "surface_unlit",
    "standard_surface",
    "gltf_pbr",
    "open_pbr_surface",
    "displacement",
]

// MARK: - Surface material node slots

extension NodeMaterial {
    /// The node providing surface roughness for MaterialX surface translation.
    public var roughnessNode: Node? {
        get { userData["materialx.surface.roughnessNode"] as? Node }
        set { userData["materialx.surface.roughnessNode"] = newValue }
    }

    /// The node providing metalness for MaterialX surface translation.
    public var metalnessNode: Node? {
        get { userData["materialx.surface.metalnessNode"] as? Node }
        set { userData["materialx.surface.metalnessNode"] = newValue }
    }

    /// The node providing specular color for MaterialX surface translation.
    public var specularColorNode: Node? {
        get { userData["materialx.surface.specularColorNode"] as? Node }
        set { userData["materialx.surface.specularColorNode"] = newValue }
    }

    /// The node providing specular intensity for MaterialX surface translation.
    public var specularIntensityNode: Node? {
        get { userData["materialx.surface.specularIntensityNode"] as? Node }
        set { userData["materialx.surface.specularIntensityNode"] = newValue }
    }

    /// The node providing index of refraction for MaterialX surface translation.
    public var iorNode: Node? {
        get { userData["materialx.surface.iorNode"] as? Node }
        set { userData["materialx.surface.iorNode"] = newValue }
    }

    /// The node providing anisotropy direction for MaterialX surface translation.
    public var anisotropyNode: Node? {
        get { userData["materialx.surface.anisotropyNode"] as? Node }
        set { userData["materialx.surface.anisotropyNode"] = newValue }
    }

    /// The node providing anisotropy rotation for MaterialX surface translation.
    public var anisotropyRotationNode: Node? {
        get { userData["materialx.surface.anisotropyRotationNode"] as? Node }
        set { userData["materialx.surface.anisotropyRotationNode"] = newValue }
    }

    /// The node providing transmission weight for MaterialX surface translation.
    public var transmissionNode: Node? {
        get { userData["materialx.surface.transmissionNode"] as? Node }
        set { userData["materialx.surface.transmissionNode"] = newValue }
    }

    /// The node providing transmission color for MaterialX surface translation.
    public var transmissionColorNode: Node? {
        get { userData["materialx.surface.transmissionColorNode"] as? Node }
        set { userData["materialx.surface.transmissionColorNode"] = newValue }
    }

    /// The node providing thickness for MaterialX surface translation.
    public var thicknessNode: Node? {
        get { userData["materialx.surface.thicknessNode"] as? Node }
        set { userData["materialx.surface.thicknessNode"] = newValue }
    }

    /// The scalar thickness for MaterialX surface translation.
    public var thickness: Float {
        get { userData["materialx.surface.thickness"] as? Float ?? 0 }
        set { userData["materialx.surface.thickness"] = newValue }
    }

    /// The node providing dispersion for MaterialX surface translation.
    public var dispersionNode: Node? {
        get { userData["materialx.surface.dispersionNode"] as? Node }
        set { userData["materialx.surface.dispersionNode"] = newValue }
    }

    /// The node providing attenuation color for MaterialX surface translation.
    public var attenuationColorNode: Node? {
        get { userData["materialx.surface.attenuationColorNode"] as? Node }
        set { userData["materialx.surface.attenuationColorNode"] = newValue }
    }

    /// The node providing attenuation distance for MaterialX surface translation.
    public var attenuationDistanceNode: Node? {
        get { userData["materialx.surface.attenuationDistanceNode"] as? Node }
        set { userData["materialx.surface.attenuationDistanceNode"] = newValue }
    }

    /// The node providing iridescence weight for MaterialX surface translation.
    public var iridescenceNode: Node? {
        get { userData["materialx.surface.iridescenceNode"] as? Node }
        set { userData["materialx.surface.iridescenceNode"] = newValue }
    }

    /// The node providing iridescence thickness for MaterialX surface translation.
    public var iridescenceThicknessNode: Node? {
        get { userData["materialx.surface.iridescenceThicknessNode"] as? Node }
        set { userData["materialx.surface.iridescenceThicknessNode"] = newValue }
    }

    /// The node providing iridescence index of refraction for MaterialX surface translation.
    public var iridescenceIORNode: Node? {
        get { userData["materialx.surface.iridescenceIORNode"] as? Node }
        set { userData["materialx.surface.iridescenceIORNode"] = newValue }
    }

    /// The node providing clearcoat weight for MaterialX surface translation.
    public var clearcoatNode: Node? {
        get { userData["materialx.surface.clearcoatNode"] as? Node }
        set { userData["materialx.surface.clearcoatNode"] = newValue }
    }

    /// The node providing clearcoat roughness for MaterialX surface translation.
    public var clearcoatRoughnessNode: Node? {
        get { userData["materialx.surface.clearcoatRoughnessNode"] as? Node }
        set { userData["materialx.surface.clearcoatRoughnessNode"] = newValue }
    }

    /// The node providing clearcoat normal for MaterialX surface translation.
    public var clearcoatNormalNode: Node? {
        get { userData["materialx.surface.clearcoatNormalNode"] as? Node }
        set { userData["materialx.surface.clearcoatNormalNode"] = newValue }
    }

    /// The node providing sheen color for MaterialX surface translation.
    public var sheenNode: Node? {
        get { userData["materialx.surface.sheenNode"] as? Node }
        set { userData["materialx.surface.sheenNode"] = newValue }
    }

    /// The node providing sheen roughness for MaterialX surface translation.
    public var sheenRoughnessNode: Node? {
        get { userData["materialx.surface.sheenRoughnessNode"] as? Node }
        set { userData["materialx.surface.sheenRoughnessNode"] = newValue }
    }

    /// The node providing emission for MaterialX surface translation.
    public var emissiveNode: Node? {
        get { userData["materialx.surface.emissiveNode"] as? Node }
        set { userData["materialx.surface.emissiveNode"] = newValue }
    }
}

// MARK: - Value helpers

extension Dictionary where Key == String, Value == Node {
    fileprivate func materialXSurfaceInput(_ name: String, _ fallback: Node) -> Node {
        self[name] ?? fallback
    }
}

extension Node {
    fileprivate func materialXSurfaceElementNode(_ index: Int) -> Node {
        let components = ["x", "y", "z", "w"]
        let safeIndex = Swift.max(0, Swift.min(index, components.count - 1))
        return SplitNode(self, components: components[safeIndex])
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXSurfaceGetConstNumber() -> Float? {
        guard let self else { return nil }
        var cursor: Node? = self
        var visited: Set<ObjectIdentifier> = []
        while let current = cursor {
            let identifier = ObjectIdentifier(current)
            if visited.contains(identifier) { break }
            visited.insert(identifier)
            if let input = current as? InputNode {
                if let color = input.value as? Color {
                    if color.r == color.g && color.g == color.b {
                        return color.r
                    }
                } else if let value = MaterialXSurfaceMappingsPrivateSupport.materialXSurfaceConstNumber(input.value) {
                    return value
                }
            }
            if let split = current as? SplitNode {
                cursor = split.node
            } else if let convert = current as? ConvertNode {
                cursor = convert.node
            } else if let variable = current as? VarNode {
                cursor = variable.node
            } else if let varying = current as? VaryingNode {
                cursor = varying.node
            } else if let context = current as? ContextNode {
                cursor = context.node
            } else if let subBuild = current as? SubBuildNode {
                cursor = subBuild.node
            } else if let member = current as? MemberNode {
                cursor = member.node
            } else {
                cursor = nil
            }
        }
        return nil
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXSurfaceIsConstNear(target: Float, epsilon: Float = 1e-6) -> Bool {
        guard let value = ((self) as Node?).materialXSurfaceGetConstNumber() else { return false }
        return Swift.abs(value - target) <= epsilon
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXSurfaceIsEffectivelyZero(epsilon: Float = 1e-6) -> Bool {
        ((self) as Node?).materialXSurfaceIsConstNear(target: 0, epsilon: epsilon)
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXSurfaceIsMeaningfulNode(target: Float = 0) -> Bool {
        guard self != nil else { return false }
        return !((self) as Node?).materialXSurfaceIsConstNear(target: target)
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXSurfaceIsEnabledWeightNode() -> Bool {
        ((self) as Node?).materialXSurfaceIsMeaningfulNode()
    }
}

extension Node {
    fileprivate func materialXSurfaceTransformNormalToView() -> Node {
        ModelNode(.normalMatrix).mul(self).transformDirection(CameraNode(.viewMatrix))
    }
}

extension Dictionary where Key == String, Value == Node {
    fileprivate func materialXSurfaceWarnIgnoredInputs(
        _ mappedInputs: Set<String>,
        _ log: MaterialXLog,
        _ surfaceCategory: String,
        _ nodeName: String?,
    ) {
        for inputName in self.keys.sorted() where mappedInputs.contains(inputName) == false {
            log.add(
                MaterialXLogCodes.ignoredSurfaceInput,
                message: "\(surfaceCategory) input \"\(inputName)\" is currently ignored in MaterialX translation.",
                nodeName: nodeName,
            )
        }
    }
}

extension NodeMaterial {
    fileprivate func materialXSurfaceSetAnisotropy(_ strengthNode: Node?, _ rotationNode: Node?) {
        if strengthNode == nil && rotationNode == nil { return }
        if ((strengthNode) as Node?).materialXSurfaceIsEffectivelyZero()
            && ((rotationNode) as Node?).materialXSurfaceIsEffectivelyZero()
        {
            return
        }
        let strength = strengthNode ?? ConstNode(float: 0)
        let rotation = rotationNode ?? ConstNode(float: 0)
        self.anisotropyNode = rotation.cos().vec2(rotation.sin()).mul(strength)
        self.anisotropyRotationNode = rotation
    }
}

extension NodeMaterial {
    fileprivate func materialXSurfaceSetTransmissionFlags(
        _ transmissionNode: Node?,
        _ opacityNode: Node?,
        _ allowOpacityTransparency: Bool = true,
    ) {
        if allowOpacityTransparency && ((opacityNode) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.transparent = true
        }
        if ((transmissionNode) as Node?).materialXSurfaceIsEnabledWeightNode() {
            self.side = DoubleSide
            self.transparent = true
        }
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXSurfaceToAttenuationDistance(_ hasAttenuationColorInput: Bool) -> Node? {
        if let value = self { return value }
        return hasAttenuationColorInput ? ConstNode(float: 1) : nil
    }
}

extension MaterialXNode {
    fileprivate func materialXSurfaceAuthoredNodes() -> [String: Node] {
        var authored: [String: Node] = [:]
        for (name, value) in self.getNodes() {
            if let value {
                authored[name] = value
            }
        }
        return authored
    }
}

extension MaterialXNode {
    fileprivate func materialXSurfaceMergedInputNodes(authored: [String: Node]) -> [String: Node] {
        var inputs = self.getDefaultInputNodes()
        for (name, value) in authored {
            inputs[name] = value
        }
        return inputs
    }
}

extension MaterialXNode {
    fileprivate func materialXSurfaceInputTypes() -> [String: String] {
        self.getInputTypes().compactMapValues { $0 }
    }
}
private final class MaterialXDisplacementOffsetNode: Node {
    private let vector: Node
    private let tangentPath: Node
    private let normalPath: Node

    init(vector: Node) {
        self.vector = vector
        let normal = NormalNode(.local)
        let tangent = AttributeNode(.tangent, nodeType: "vec3")
        let bitangent = normal.cross(tangent).normalize()
        tangentPath = tangent.mul((vector).materialXSurfaceElementNode(0))
            .add(bitangent.mul((vector).materialXSurfaceElementNode(1)))
            .add(normal.mul((vector).materialXSurfaceElementNode(2)))
        normalPath = normal.normalize().mul((vector).materialXSurfaceElementNode(2))
        super.init("vec3")
    }

    override func childNodes() -> [Node] {
        [vector, tangentPath, normalPath]
    }

    override func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if builder.hasGeometryAttribute("tangent") {
            return builder.build(tangentPath, "vec3")
        }
        return builder.build(normalPath, "vec3")
    }
}

// MARK: - Surface mappers
extension NodeMaterial {
    /// Applies the `standard_surface` mapper to a node material.
    ///
    /// ```js
    /// applyStandardSurface( material, inputs, log, nodeName, authored );
    /// ```
    ///
    /// ```swift
    /// (material).applyStandardSurface(inputs, log, nodeName, authored)
    /// ```
    public func applyStandardSurface(
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node],
    ) {
        let base = (inputs).materialXSurfaceInput("base", ConstNode(float: 1))
        let baseColor = (inputs).materialXSurfaceInput("base_color", ColorNode(r: 0.8, g: 0.8, b: 0.8))
        let metalness = inputs["metalness"] ?? ConstNode(float: 0)
        let specular = inputs["specular"] ?? ConstNode(float: 1)
        let specularRoughness = inputs["specular_roughness"] ?? ConstNode(float: 0.2)
        let specularColor = (inputs).materialXSurfaceInput("specular_color", ColorNode(r: 1, g: 1, b: 1))
        let specularIOR = inputs["specular_IOR"] ?? ConstNode(float: 1.5)
        let transmission = inputs["transmission"] ?? ConstNode(float: 0)
        let transmissionColor = (inputs).materialXSurfaceInput("transmission_color", ColorNode(r: 1, g: 1, b: 1))
        let thinFilmThickness = inputs["thin_film_thickness"] ?? ConstNode(float: 0)
        let thinFilmIOR = (inputs).materialXSurfaceInput("thin_film_IOR", ConstNode(float: 1.5))
        let sheen = inputs["sheen"] ?? ConstNode(float: 0)
        let sheenColor = (inputs).materialXSurfaceInput("sheen_color", ColorNode(r: 1, g: 1, b: 1))
        let sheenRoughness = inputs["sheen_roughness"] ?? ConstNode(float: 0.3)
        let coat = inputs["coat"] ?? ConstNode(float: 0)
        let coatColor = (inputs).materialXSurfaceInput("coat_color", ColorNode(r: 1, g: 1, b: 1))
        let coatRoughness = inputs["coat_roughness"] ?? ConstNode(float: 0.1)
        let emission = inputs["emission"] ?? ConstNode(float: 0)
        let emissionColor = (inputs).materialXSurfaceInput("emission_color", ColorNode(r: 1, g: 1, b: 1))
        let opacityNode = ((inputs).materialXSurfaceInput("opacity", ColorNode(r: 1, g: 1, b: 1)))
            .materialXSurfaceElementNode(0)

        let coatEnabled = ((inputs["coat"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let sheenEnabled = ((inputs["sheen"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let transmissionEnabled = ((inputs["transmission"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let thinFilmEnabled = ((inputs["thin_film_thickness"]) as Node?).materialXSurfaceIsEnabledWeightNode()

        var colorNode = base.mul(baseColor)
        if coatEnabled {
            colorNode = colorNode.mul(coatColor)
        }
        if transmissionEnabled {
            colorNode = colorNode.mix(transmissionColor, transmission)
        }

        self.colorNode = colorNode
        self.roughnessNode = specularRoughness
        self.specularColorNode = specularColor

        if ((opacityNode) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.opacityNode = opacityNode
        }
        if ((inputs["metalness"]) as Node?).materialXSurfaceIsMeaningfulNode() {
            self.metalnessNode = metalness
        }
        if ((inputs["specular"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.specularIntensityNode = specular
        }
        if ((inputs["specular_IOR"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1.5) {
            self.iorNode = specularIOR
        }

        (self).materialXSurfaceSetAnisotropy(inputs["specular_anisotropy"], inputs["specular_rotation"])

        if transmissionEnabled {
            self.transmissionNode = transmission
            self.transmissionColorNode = transmissionColor

            if ((inputs["transmission_depth"]) as Node?).materialXSurfaceIsMeaningfulNode() {
                self.thicknessNode = inputs["transmission_depth"] ?? ConstNode(float: 0)
            } else {
                self.thickness = 1
            }
        }

        if thinFilmEnabled {
            self.iridescenceNode = ConstNode(float: 1)
            self.iridescenceThicknessNode = thinFilmThickness
            self.iridescenceIORNode = thinFilmIOR.clamp(ConstNode(float: 1.0), ConstNode(float: 2.333))
        }

        if sheenEnabled {
            self.sheenNode = sheen.mul(sheenColor)
            self.sheenRoughnessNode = sheenRoughness
        }

        if coatEnabled {
            self.clearcoatNode = coat
            self.clearcoatRoughnessNode = coatRoughness
            if let coatNormal = inputs["coat_normal"] {
                self.clearcoatNormalNode = (coatNormal).materialXSurfaceTransformNormalToView()
            }
        }

        if let normal = inputs["normal"] {
            self.normalNode = (normal).materialXSurfaceTransformNormalToView()
        }
        if ((emission) as Node?).materialXSurfaceIsEffectivelyZero() == false {
            self.emissiveNode = emission.mul(emissionColor)
        }

        (self).materialXSurfaceSetTransmissionFlags(transmission, opacityNode)
        (authored).materialXSurfaceWarnIgnoredInputs(mappedStandardSurfaceInputs, log, "standard_surface", nodeName)
    }
}
extension MaterialXNode {
    /// Applies the `standard_surface` mapper for a MaterialX node.
    ///
    /// ```js
    /// applyStandardSurface( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
    /// ```
    ///
    /// ```swift
    /// (nodeX).applyStandardSurface(to: material)
    /// ```
    public func applyStandardSurface(to material: NodeMaterial) {
        let authored = (self).materialXSurfaceAuthoredNodes()
        let inputs = (self).materialXSurfaceMergedInputNodes(authored: authored)
        (material).applyStandardSurface(inputs, self.materialX.log, self.name, authored)
    }
}
extension NodeMaterial {
    /// Applies the `gltf_pbr` mapper to a node material.
    ///
    /// ```js
    /// applyGltfPbrSurface( material, inputs, log, nodeName, authored );
    /// ```
    ///
    /// ```swift
    /// (material).applyGltfPbrSurface(inputs, log, nodeName, authored)
    /// ```
    public func applyGltfPbrSurface(
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node],
    ) {
        let alphaModeLiteral = ((inputs["alpha_mode"]) as Node?).materialXSurfaceGetConstNumber()
        let alphaMode = alphaModeLiteral == nil ? 2 : Int((alphaModeLiteral ?? 2).rounded())
        let isAlphaMaskMode = alphaMode == 1
        let isAlphaBlendMode = alphaMode == 2
        let alpha = inputs["alpha"] ?? ConstNode(float: 1)
        let opacityNode = alphaMode == 0 ? ConstNode(float: 1) : alpha
        let hasAttenuationColorInput = authored["attenuation_color"] != nil
        let transmissionEnabled = ((inputs["transmission"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let clearcoatEnabled = ((inputs["clearcoat"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let sheenEnabled =
            ((inputs["sheen_color"]) as Node?).materialXSurfaceIsMeaningfulNode()
            || ((inputs["sheen_roughness"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let iridescenceEnabled = ((inputs["iridescence"]) as Node?).materialXSurfaceIsEnabledWeightNode()

        self.colorNode = inputs["base_color"] ?? ColorNode(r: 1, g: 1, b: 1)
        self.roughnessNode = inputs["roughness"] ?? ConstNode(float: 1)
        self.metalnessNode = inputs["metallic"] ?? ConstNode(float: 1)
        self.specularColorNode = inputs["specular_color"] ?? ColorNode(r: 1, g: 1, b: 1)
        self.attenuationColorNode = inputs["attenuation_color"] ?? ColorNode(r: 1, g: 1, b: 1)
        self.attenuationDistanceNode = ((inputs["attenuation_distance"]) as Node?)
            .materialXSurfaceToAttenuationDistance(
                hasAttenuationColorInput
            )

        if ((inputs["occlusion"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.aoNode = inputs["occlusion"]
        }
        if ((inputs["specular"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.specularIntensityNode = inputs["specular"]
        }
        if ((inputs["ior"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1.5) {
            self.iorNode = inputs["ior"]
        }
        if ((opacityNode) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.opacityNode = opacityNode
        }

        if isAlphaMaskMode {
            let alphaCutoffNode = inputs["alpha_cutoff"] ?? ConstNode(float: 0.5)
            self.alphaTestNode = alphaCutoffNode
            if let alphaCutoff = ((inputs["alpha_cutoff"] ?? alphaCutoffNode) as Node?).materialXSurfaceGetConstNumber()
            {
                self.alphaTest = alphaCutoff
            }
        }

        if transmissionEnabled {
            self.transmissionNode = inputs["transmission"]
        }

        if clearcoatEnabled {
            self.clearcoatNode = inputs["clearcoat"]
            self.clearcoatRoughnessNode = inputs["clearcoat_roughness"] ?? ConstNode(float: 0)
            if let clearcoatNormal = inputs["clearcoat_normal"] {
                self.clearcoatNormalNode = (clearcoatNormal).materialXSurfaceTransformNormalToView()
            }
        }

        if sheenEnabled {
            self.sheenNode = inputs["sheen_color"]
            self.sheenRoughnessNode = inputs["sheen_roughness"]
        }

        if iridescenceEnabled {
            self.iridescenceNode = inputs["iridescence"]
            self.iridescenceIORNode = inputs["iridescence_ior"] ?? ConstNode(float: 1.3)
            self.iridescenceThicknessNode = inputs["iridescence_thickness"] ?? ConstNode(float: 100)
        }

        if ((inputs["thickness"]) as Node?).materialXSurfaceIsMeaningfulNode() {
            self.thicknessNode = inputs["thickness"]
        } else if transmissionEnabled {
            self.thickness = 1
        }

        if ((inputs["dispersion"]) as Node?).materialXSurfaceIsMeaningfulNode() {
            self.dispersionNode = inputs["dispersion"]
        }

        (self).materialXSurfaceSetAnisotropy(inputs["anisotropy_strength"], inputs["anisotropy_rotation"])

        if let normal = inputs["normal"] {
            self.normalNode = (normal).materialXSurfaceTransformNormalToView()
        }
        let emissive = inputs["emissive"] ?? ColorNode(r: 0, g: 0, b: 0)
        if ((emissive) as Node?).materialXSurfaceIsEffectivelyZero() == false {
            let emissiveStrength = inputs["emissive_strength"] ?? ConstNode(float: 1)
            self.emissiveNode = emissive.mul(emissiveStrength)
        }

        (self).materialXSurfaceSetTransmissionFlags(inputs["transmission"], opacityNode, isAlphaBlendMode)
        (authored).materialXSurfaceWarnIgnoredInputs(mappedGltfPbrInputs, log, "gltf_pbr", nodeName)
    }
}
extension MaterialXNode {
    /// Applies the `gltf_pbr` mapper for a MaterialX node.
    ///
    /// ```js
    /// applyGltfPbrSurface( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
    /// ```
    ///
    /// ```swift
    /// (nodeX).applyGltfPbrSurface(to: material)
    /// ```
    public func applyGltfPbrSurface(to material: NodeMaterial) {
        let authored = (self).materialXSurfaceAuthoredNodes()
        let inputs = (self).materialXSurfaceMergedInputNodes(authored: authored)
        (material).applyGltfPbrSurface(inputs, self.materialX.log, self.name, authored)
    }
}
extension NodeMaterial {
    /// Applies the `open_pbr_surface` mapper to a node material.
    ///
    /// ```js
    /// applyOpenPbrSurface( material, inputs, log, nodeName, authored );
    /// ```
    ///
    /// ```swift
    /// (material).applyOpenPbrSurface(inputs, log, nodeName, authored)
    /// ```
    public func applyOpenPbrSurface(
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node],
    ) {
        let coatEnabled = ((inputs["coat_weight"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let fuzzEnabled = ((inputs["fuzz_weight"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let transmissionEnabled = ((inputs["transmission_weight"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        let thinFilmEnabled = ((inputs["thin_film_weight"]) as Node?).materialXSurfaceIsEnabledWeightNode()

        let baseWeight = inputs["base_weight"] ?? ConstNode(float: 1)
        let baseColor = (inputs).materialXSurfaceInput("base_color", ColorNode(r: 0.8, g: 0.8, b: 0.8))
        self.colorNode = baseWeight.mul(baseColor)
        self.roughnessNode = inputs["specular_roughness"] ?? ConstNode(float: 0.3)
        self.specularColorNode = inputs["specular_color"] ?? ColorNode(r: 1, g: 1, b: 1)

        if ((inputs["base_metalness"]) as Node?).materialXSurfaceIsMeaningfulNode() {
            self.metalnessNode = inputs["base_metalness"]
        }
        if ((inputs["specular_weight"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.specularIntensityNode = inputs["specular_weight"]
        }
        if ((inputs["specular_ior"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1.5) {
            self.iorNode = inputs["specular_ior"]
        }

        (self).materialXSurfaceSetAnisotropy(inputs["specular_roughness_anisotropy"], ConstNode(float: 0))

        if coatEnabled {
            let coatIOR = (inputs).materialXSurfaceInput("coat_ior", ConstNode(float: 1.6))
            let coatWeight = inputs["coat_weight"] ?? ConstNode(float: 0)
            let coatF0Node = coatIOR.sub(ConstNode(float: 1)).div(coatIOR.add(ConstNode(float: 1)))
            let normalizedClearcoatNode = coatF0Node.mul(coatF0Node).div(ConstNode(float: 0.04))
            self.clearcoatNode = coatWeight.mul(normalizedClearcoatNode).clamp(
                ConstNode(float: 0),
                ConstNode(float: 1),
            )
            self.clearcoatRoughnessNode = inputs["coat_roughness"] ?? ConstNode(float: 0)
            if let coatNormal = inputs["geometry_coat_normal"] {
                self.clearcoatNormalNode = (coatNormal).materialXSurfaceTransformNormalToView()
            }
        }

        if fuzzEnabled {
            let fuzzWeight = inputs["fuzz_weight"] ?? ConstNode(float: 0)
            let fuzzColor = (inputs).materialXSurfaceInput("fuzz_color", ColorNode(r: 1, g: 1, b: 1))
            let fuzzRoughness = inputs["fuzz_roughness"] ?? ConstNode(float: 0.5)
            self.sheenNode = fuzzWeight.mul(fuzzColor)
            self.sheenRoughnessNode = fuzzRoughness.pow(ConstNode(float: 1.5))
        }

        if transmissionEnabled {
            let transmission = inputs["transmission_weight"] ?? ConstNode(float: 0)
            self.transmissionNode = transmission
            self.attenuationColorNode = (inputs).materialXSurfaceInput(
                "transmission_color",
                ColorNode(r: 1, g: 1, b: 1),
            )

            let transmissionDepth = inputs["transmission_depth"] ?? ConstNode(float: 0)
            if ((inputs["transmission_depth"]) as Node?).materialXSurfaceIsMeaningfulNode() {
                if let thinWalled = inputs["geometry_thin_walled"] {
                    self.thicknessNode = thinWalled.select(ConstNode(float: 0), transmissionDepth)
                } else {
                    self.thicknessNode = transmissionDepth
                }
                self.attenuationDistanceNode = transmissionDepth
            } else {
                self.thickness = 1
            }

            if ((inputs["transmission_dispersion_scale"]) as Node?).materialXSurfaceIsMeaningfulNode() {
                let dispersionScale = inputs["transmission_dispersion_scale"] ?? ConstNode(float: 0)
                let abbeNumber = (inputs).materialXSurfaceInput(
                    "transmission_dispersion_abbe_number",
                    ConstNode(float: 20),
                )
                self.dispersionNode = dispersionScale.mul(ConstNode(float: 20)).div(abbeNumber)
            }
        }

        if ((inputs["geometry_opacity"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.opacityNode = inputs["geometry_opacity"]
        }
        if let normal = inputs["geometry_normal"] {
            self.normalNode = (normal).materialXSurfaceTransformNormalToView()
        }

        if thinFilmEnabled {
            let thinFilmWeight = inputs["thin_film_weight"] ?? ConstNode(float: 0)
            let thinFilmThickness = inputs["thin_film_thickness"] ?? ConstNode(float: 0.5)
            let thinFilmIOR = inputs["thin_film_ior"] ?? ConstNode(float: 1.4)
            self.iridescenceNode = thinFilmWeight
            self.iridescenceThicknessNode = thinFilmThickness.mul(ConstNode(float: 1000))
            self.iridescenceIORNode = thinFilmIOR
        }

        let emissionLuminance = inputs["emission_luminance"] ?? ConstNode(float: 0)
        if ((emissionLuminance) as Node?).materialXSurfaceIsEffectivelyZero() == false {
            let emissionColor = (inputs).materialXSurfaceInput("emission_color", ColorNode(r: 1, g: 1, b: 1))
            self.emissiveNode = emissionColor.mul(emissionLuminance)
        }

        if ((inputs["geometry_opacity"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1) {
            self.transparent = true
        }
        if transmissionEnabled {
            self.transparent = true
        }

        (self).materialXSurfaceSetTransmissionFlags(inputs["transmission_weight"], inputs["geometry_opacity"])
        (authored).materialXSurfaceWarnIgnoredInputs(mappedOpenPbrInputs, log, "open_pbr_surface", nodeName)
    }
}
extension MaterialXNode {
    /// Applies the `open_pbr_surface` mapper for a MaterialX node.
    ///
    /// ```js
    /// applyOpenPbrSurface( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
    /// ```
    ///
    /// ```swift
    /// (nodeX).applyOpenPbrSurface(to: material)
    /// ```
    public func applyOpenPbrSurface(to material: NodeMaterial) {
        let authored = (self).materialXSurfaceAuthoredNodes()
        let inputs = (self).materialXSurfaceMergedInputNodes(authored: authored)
        (material).applyOpenPbrSurface(inputs, self.materialX.log, self.name, authored)
    }
}
extension NodeMaterial {
    /// Applies the `displacement` mapper to a node material.
    ///
    /// ```js
    /// applyDisplacement( material, inputs, log, nodeName, authored, inputTypes );
    /// ```
    ///
    /// ```swift
    /// (material).applyDisplacement(inputs, log, nodeName, authored, inputTypes)
    /// ```
    public func applyDisplacement(
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node],
        _ inputTypes: [String: String] = [:],
    ) {
        guard let displacementNode = inputs["displacement"],
            ((displacementNode) as Node?).materialXSurfaceIsEffectivelyZero() == false
        else {
            return
        }

        let scaleNode = inputs["scale"] ?? ConstNode(float: 1)
        let offsetNode: Node
        if inputTypes["displacement"] == "vector3" {
            let vector = displacementNode.vec3().mul(scaleNode)
            offsetNode = MaterialXDisplacementOffsetNode(vector: vector)
        } else {
            offsetNode = NormalNode(.local).normalize().mul(
                displacementNode.float().mul(scaleNode)
            )
        }

        self.positionNode = PositionNode(.local).add(offsetNode)
    }
}
extension MaterialXNode {
    /// Applies the `displacement` mapper for a MaterialX node.
    ///
    /// ```js
    /// applyDisplacement( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes(), node.getInputTypes() );
    /// ```
    ///
    /// ```swift
    /// (nodeX).applyDisplacement(to: material)
    /// ```
    public func applyDisplacement(to material: NodeMaterial) {
        let authored = (self).materialXSurfaceAuthoredNodes()
        let inputs = (self).materialXSurfaceMergedInputNodes(authored: authored)
        (material).applyDisplacement(
            inputs,
            self.materialX.log,
            self.name,
            authored,
            (self).materialXSurfaceInputTypes(),
        )
    }
}
extension NodeMaterial {
    /// Applies the `surface_unlit` mapper to a node material.
    ///
    /// ```js
    /// applySurfaceUnlit( material, inputs, log, nodeName, authored );
    /// ```
    ///
    /// ```swift
    /// (material).applySurfaceUnlit(inputs, log, nodeName, authored)
    /// ```
    public func applySurfaceUnlit(
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node],
    ) {
        let emission = inputs["emission"] ?? ConstNode(float: 1)
        let emissionColor = (inputs).materialXSurfaceInput("emission_color", ColorNode(r: 1, g: 1, b: 1))
        let opacity = inputs["opacity"] ?? ConstNode(float: 1)

        self.colorNode = emissionColor.mul(emission).mul(opacity)

        if ((inputs["opacity"]) as Node?).materialXSurfaceIsMeaningfulNode(target: 1)
            || ((inputs["transmission"]) as Node?).materialXSurfaceIsEnabledWeightNode()
        {
            let transmission = inputs["transmission"] ?? ConstNode(float: 0)
            let transmissionColor = (inputs).materialXSurfaceInput("transmission_color", ColorNode(r: 1, g: 1, b: 1))
            let transparency = Vector3Node(1, 1, 1).mix(transmissionColor.mul(transmission), opacity)
            self.opacityNode = ConstNode(float: 1).sub(
                transparency.dot(Vector3Node(1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0))
            )
            self.transparent = true
            self.blending = CustomBlending
            self.blendEquation = AddEquation
            self.blendSrc = OneFactor
            self.blendDst = OneMinusSrcAlphaFactor
        }

        (authored).materialXSurfaceWarnIgnoredInputs(mappedSurfaceUnlitInputs, log, "surface_unlit", nodeName)
    }
}
extension MaterialXNode {
    /// Applies the `surface_unlit` mapper for a MaterialX node.
    ///
    /// ```js
    /// applySurfaceUnlit( material, { ...node.getDefaultInputNodes(), ...node.getNodes() }, log, node.name, node.getNodes() );
    /// ```
    ///
    /// ```swift
    /// (nodeX).applySurfaceUnlit(to: material)
    /// ```
    public func applySurfaceUnlit(to material: NodeMaterial) {
        let authored = (self).materialXSurfaceAuthoredNodes()
        let inputs = (self).materialXSurfaceMergedInputNodes(authored: authored)
        (material).applySurfaceUnlit(inputs, self.materialX.log, self.name, authored)
    }
}

// MARK: - Registry

/// A registered surface category and its mapper.
public struct MaterialXSurfaceMapper {
    /// The MaterialX surface category name.
    public let category: String
    private let applyWithInputTypes:
        (
            NodeMaterial,
            [String: Node],
            MaterialXLog,
            String?,
            [String: Node],
            [String: String]
        ) -> Void

    init(
        category: String,
        apply:
            @escaping (
                NodeMaterial,
                [String: Node],
                MaterialXLog,
                String?,
                [String: Node],
                [String: String]
            ) -> Void,
    ) {
        self.category = category
        applyWithInputTypes = apply
    }

    /// Applies this mapper to a material.
    ///
    /// ```js
    /// surfaceMapper.apply( material, inputs, log, nodeName, authored, inputTypes );
    /// ```
    ///
    /// ```swift
    /// surfaceMapper.apply(material, inputs, log, nodeName, authored, inputTypes)
    /// ```
    public func apply(
        _ material: NodeMaterial,
        _ inputs: [String: Node],
        _ log: MaterialXLog,
        _ nodeName: String?,
        _ authored: [String: Node],
        _ inputTypes: [String: String] = [:],
    ) {
        applyWithInputTypes(material, inputs, log, nodeName, authored, inputTypes)
    }
}

/// Surface mapper functions keyed by MaterialX surface category.
nonisolated(unsafe) public let MaterialXSurfaceMappings:
    [String: (
        (
            _ material: NodeMaterial, _ inputs: [String: Node], _ log: MaterialXLog, _ nodeName: String?,
            _ authored: [String: Node]
        ) -> Void
    )] = [
        "surface_unlit": { material, inputs, log, nodeName, authored in
            material.applySurfaceUnlit(inputs, log, nodeName, authored)
        },
        "standard_surface": { material, inputs, log, nodeName, authored in
            material.applyStandardSurface(inputs, log, nodeName, authored)
        },
        "gltf_pbr": { material, inputs, log, nodeName, authored in
            material.applyGltfPbrSurface(inputs, log, nodeName, authored)
        },
        "open_pbr_surface": { material, inputs, log, nodeName, authored in
            material.applyOpenPbrSurface(inputs, log, nodeName, authored)
        },
        "displacement": { material, inputs, log, nodeName, authored in
            (material).applyDisplacement(inputs, log, nodeName, authored)
        },
    ]

/// Surface mapper registry keyed by MaterialX surface category.
nonisolated(unsafe) public let surfaceMapperRegistry: [String: MaterialXSurfaceMapper] = {
    var registry: [String: MaterialXSurfaceMapper] = [:]
    registry.reserveCapacity(materialXSurfaceCategoryOrder.count)
    for category in materialXSurfaceCategoryOrder {
        guard let mapping = MaterialXSurfaceMappings[category] else { continue }
        registry[category] = MaterialXSurfaceMapper(category: category) {
            material,
            inputs,
            log,
            nodeName,
            authored,
            inputTypes in
            if category == "displacement" {
                (material).applyDisplacement(inputs, log, nodeName, authored, inputTypes)
            } else {
                mapping(material, inputs, log, nodeName, authored)
            }
        }
    }
    return registry
}()
extension String {
    /// Returns the surface mapper registered for this surface category.
    public func surfaceMapper() -> MaterialXSurfaceMapper? {
        surfaceMapperRegistry[self]
    }
}

extension MaterialXSurfaceMapper {
    /// Returns the supported surface categories in registration order.
    public static var supportedCategories: [String] {
        materialXSurfaceCategoryOrder
    }
}

private enum MaterialXSurfaceMappingsPrivateSupport: Sendable {
    fileprivate static func materialXSurfaceConstNumber(_ value: Any?) -> Float? {
        switch value {
        case let value as Float: return value
        case let value as Double: return Float(value)
        case let value as Int: return Float(value)
        case let value as UInt: return Float(value)
        case let value as NSNumber: return value.floatValue
        default: return nil
        }
    }
}
