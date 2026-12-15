import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material for shiny surfaces with specular highlights.
///
/// ```js
/// const material = new THREE.MeshPhongMaterial( { shininess: 100 } );
/// ```
///
/// ```swift
/// let material = MeshPhongMaterial(parameters: .init(shininess: 100))
/// ```
@MainActor
@ThreeFlag("isMeshPhongMaterial")
open class MeshPhongMaterial: Material {
    /// Constructor parameters for the material.
    public struct Parameters {
        /// The name parameter.
        public var name: String
        /// The blending parameter.
        public var blending: Blending
        /// The side parameter.
        public var side: Side
        /// The vertexColors parameter.
        public var vertexColors: Bool
        /// The opacity parameter.
        public var opacity: Float
        /// The transparent parameter.
        public var transparent: Bool
        /// The alphaHash parameter.
        public var alphaHash: Bool
        /// The alphaTest parameter.
        public var alphaTest: Float
        /// The blendSrc parameter.
        public var blendSrc: BlendFactor
        /// The blendDst parameter.
        public var blendDst: BlendFactor
        /// The blendEquation parameter.
        public var blendEquation: BlendEquation
        /// The blendSrcAlpha parameter.
        public var blendSrcAlpha: BlendFactor?
        /// The blendDstAlpha parameter.
        public var blendDstAlpha: BlendFactor?
        /// The blendEquationAlpha parameter.
        public var blendEquationAlpha: BlendEquation?
        /// The blendColor parameter.
        public var blendColor: Color
        /// The blendAlpha parameter.
        public var blendAlpha: Float
        /// The depthFunc parameter.
        public var depthFunc: DepthFunc
        /// The depthTest parameter.
        public var depthTest: Bool
        /// The depthWrite parameter.
        public var depthWrite: Bool
        /// The stencilWriteMask parameter.
        public var stencilWriteMask: Int
        /// The stencilFunc parameter.
        public var stencilFunc: StencilFunc
        /// The stencilRef parameter.
        public var stencilRef: Int
        /// The stencilFuncMask parameter.
        public var stencilFuncMask: Int
        /// The stencilFail parameter.
        public var stencilFail: StencilOp
        /// The stencilZFail parameter.
        public var stencilZFail: StencilOp
        /// The stencilZPass parameter.
        public var stencilZPass: StencilOp
        /// The stencilWrite parameter.
        public var stencilWrite: Bool
        /// The clippingPlanes parameter.
        public var clippingPlanes: [Plane]?
        /// The clipIntersection parameter.
        public var clipIntersection: Bool
        /// The clipShadows parameter.
        public var clipShadows: Bool
        /// The shadowSide parameter.
        public var shadowSide: Side?
        /// The colorWrite parameter.
        public var colorWrite: Bool
        /// The precision parameter.
        public var precision: Precision?
        /// The polygonOffset parameter.
        public var polygonOffset: Bool
        /// The polygonOffsetFactor parameter.
        public var polygonOffsetFactor: Float
        /// The polygonOffsetUnits parameter.
        public var polygonOffsetUnits: Float
        /// The dithering parameter.
        public var dithering: Bool
        /// The alphaToCoverage parameter.
        public var alphaToCoverage: Bool
        /// The premultipliedAlpha parameter.
        public var premultipliedAlpha: Bool
        /// The forceSinglePass parameter.
        public var forceSinglePass: Bool
        /// The allowOverride parameter.
        public var allowOverride: Bool
        /// The visible parameter.
        public var visible: Bool
        /// The toneMapped parameter.
        public var toneMapped: Bool
        /// The userData parameter.
        public var userData: [String: Any]
        /// The defines parameter.
        public var defines: [String: String]
        /// The color parameter.
        public var color: Color
        /// The specular parameter.
        public var specular: Color
        /// The shininess parameter.
        public var shininess: Float
        /// The map parameter.
        public var map: Texture?
        /// The lightMap parameter.
        public var lightMap: Texture?
        /// The lightMapIntensity parameter.
        public var lightMapIntensity: Float
        /// The aoMap parameter.
        public var aoMap: Texture?
        /// The aoMapIntensity parameter.
        public var aoMapIntensity: Float
        /// The emissive parameter.
        public var emissive: Color
        /// The emissiveIntensity parameter.
        public var emissiveIntensity: Float
        /// The emissiveMap parameter.
        public var emissiveMap: Texture?
        /// The bumpMap parameter.
        public var bumpMap: Texture?
        /// The bumpScale parameter.
        public var bumpScale: Float
        /// The normalMap parameter.
        public var normalMap: Texture?
        /// The normalMapType parameter.
        public var normalMapType: NormalMapType
        /// The normalScale parameter.
        public var normalScale: Vector2
        /// The displacementMap parameter.
        public var displacementMap: Texture?
        /// The displacementScale parameter.
        public var displacementScale: Float
        /// The displacementBias parameter.
        public var displacementBias: Float
        /// The specularMap parameter.
        public var specularMap: Texture?
        /// The alphaMap parameter.
        public var alphaMap: Texture?
        /// The envMap parameter.
        public var envMap: Texture?
        /// The envMapRotation parameter.
        public var envMapRotation: Euler
        /// The combine parameter.
        public var combine: CombineOperation
        /// The reflectivity parameter.
        public var reflectivity: Float
        /// The envMapIntensity parameter.
        public var envMapIntensity: Float
        /// The refractionRatio parameter.
        public var refractionRatio: Float
        /// The wireframe parameter.
        public var wireframe: Bool
        /// The wireframeLinewidth parameter.
        public var wireframeLinewidth: Float
        /// The wireframeLinecap parameter.
        public var wireframeLinecap: String
        /// The wireframeLinejoin parameter.
        public var wireframeLinejoin: String
        /// The flatShading parameter.
        public var flatShading: Bool
        /// The fog parameter.
        public var fog: Bool

        /// Creates parameters with the given values.
        public init(
            name: String = "",
            blending: Blending = NormalBlending,
            side: Side = FrontSide,
            vertexColors: Bool = false,
            opacity: Float = 1,
            transparent: Bool = false,
            alphaHash: Bool = false,
            alphaTest: Float = 0,
            blendSrc: BlendFactor = SrcAlphaFactor,
            blendDst: BlendFactor = OneMinusSrcAlphaFactor,
            blendEquation: BlendEquation = AddEquation,
            blendSrcAlpha: BlendFactor? = nil,
            blendDstAlpha: BlendFactor? = nil,
            blendEquationAlpha: BlendEquation? = nil,
            blendColor: any MaterialColorConvertible = Color(0, 0, 0),
            blendAlpha: Float = 0,
            depthFunc: DepthFunc = LessEqualDepth,
            depthTest: Bool = true,
            depthWrite: Bool = true,
            stencilWriteMask: Int = 0xff,
            stencilFunc: StencilFunc = AlwaysStencilFunc,
            stencilRef: Int = 0,
            stencilFuncMask: Int = 0xff,
            stencilFail: StencilOp = KeepStencilOp,
            stencilZFail: StencilOp = KeepStencilOp,
            stencilZPass: StencilOp = KeepStencilOp,
            stencilWrite: Bool = false,
            clippingPlanes: [Plane]? = nil,
            clipIntersection: Bool = false,
            clipShadows: Bool = false,
            shadowSide: Side? = nil,
            colorWrite: Bool = true,
            precision: Precision? = nil,
            polygonOffset: Bool = false,
            polygonOffsetFactor: Float = 0,
            polygonOffsetUnits: Float = 0,
            dithering: Bool = false,
            alphaToCoverage: Bool = false,
            premultipliedAlpha: Bool = false,
            forceSinglePass: Bool = false,
            allowOverride: Bool = true,
            visible: Bool = true,
            toneMapped: Bool = true,
            userData: [String: Any] = [:],
            defines: [String: String] = [:],
            color: any MaterialColorConvertible = Color(0xffffff),
            specular: any MaterialColorConvertible = Color(0x111111),
            shininess: Float = 30,
            map: Texture? = nil,
            lightMap: Texture? = nil,
            lightMapIntensity: Float = 1,
            aoMap: Texture? = nil,
            aoMapIntensity: Float = 1,
            emissive: any MaterialColorConvertible = Color(0x000000),
            emissiveIntensity: Float = 1,
            emissiveMap: Texture? = nil,
            bumpMap: Texture? = nil,
            bumpScale: Float = 1,
            normalMap: Texture? = nil,
            normalMapType: NormalMapType = TangentSpaceNormalMap,
            normalScale: Vector2 = Vector2(1, 1),
            displacementMap: Texture? = nil,
            displacementScale: Float = 1,
            displacementBias: Float = 0,
            specularMap: Texture? = nil,
            alphaMap: Texture? = nil,
            envMap: Texture? = nil,
            envMapRotation: Euler = Euler(),
            combine: CombineOperation = MultiplyOperation,
            reflectivity: Float = 1,
            envMapIntensity: Float = 1,
            refractionRatio: Float = 0.98,
            wireframe: Bool = false,
            wireframeLinewidth: Float = 1,
            wireframeLinecap: String = "round",
            wireframeLinejoin: String = "round",
            flatShading: Bool = false,
            fog: Bool = true
        ) {
            self.name = name
            self.blending = blending
            self.side = side
            self.vertexColors = vertexColors
            self.opacity = opacity
            self.transparent = transparent
            self.alphaHash = alphaHash
            self.alphaTest = alphaTest
            self.blendSrc = blendSrc
            self.blendDst = blendDst
            self.blendEquation = blendEquation
            self.blendSrcAlpha = blendSrcAlpha
            self.blendDstAlpha = blendDstAlpha
            self.blendEquationAlpha = blendEquationAlpha
            self.blendColor = blendColor.materialColor
            self.blendAlpha = blendAlpha
            self.depthFunc = depthFunc
            self.depthTest = depthTest
            self.depthWrite = depthWrite
            self.stencilWriteMask = stencilWriteMask
            self.stencilFunc = stencilFunc
            self.stencilRef = stencilRef
            self.stencilFuncMask = stencilFuncMask
            self.stencilFail = stencilFail
            self.stencilZFail = stencilZFail
            self.stencilZPass = stencilZPass
            self.stencilWrite = stencilWrite
            self.clippingPlanes = clippingPlanes
            self.clipIntersection = clipIntersection
            self.clipShadows = clipShadows
            self.shadowSide = shadowSide
            self.colorWrite = colorWrite
            self.precision = precision
            self.polygonOffset = polygonOffset
            self.polygonOffsetFactor = polygonOffsetFactor
            self.polygonOffsetUnits = polygonOffsetUnits
            self.dithering = dithering
            self.alphaToCoverage = alphaToCoverage
            self.premultipliedAlpha = premultipliedAlpha
            self.forceSinglePass = forceSinglePass
            self.allowOverride = allowOverride
            self.visible = visible
            self.toneMapped = toneMapped
            self.userData = userData
            self.defines = defines
            self.color = color.materialColor
            self.specular = specular.materialColor
            self.shininess = shininess
            self.map = map
            self.lightMap = lightMap
            self.lightMapIntensity = lightMapIntensity
            self.aoMap = aoMap
            self.aoMapIntensity = aoMapIntensity
            self.emissive = emissive.materialColor
            self.emissiveIntensity = emissiveIntensity
            self.emissiveMap = emissiveMap
            self.bumpMap = bumpMap
            self.bumpScale = bumpScale
            self.normalMap = normalMap
            self.normalMapType = normalMapType
            self.normalScale = normalScale
            self.displacementMap = displacementMap
            self.displacementScale = displacementScale
            self.displacementBias = displacementBias
            self.specularMap = specularMap
            self.alphaMap = alphaMap
            self.envMap = envMap
            self.envMapRotation = envMapRotation
            self.combine = combine
            self.reflectivity = reflectivity
            self.envMapIntensity = envMapIntensity
            self.refractionRatio = refractionRatio
            self.wireframe = wireframe
            self.wireframeLinewidth = wireframeLinewidth
            self.wireframeLinecap = wireframeLinecap
            self.wireframeLinejoin = wireframeLinejoin
            self.flatShading = flatShading
            self.fog = fog
        }
    }

    /// The base color of the material.
    public var color: Color = Color(0xffffff)

    /// The specular color of the material.
    public var specular: Color = Color(0x111111)

    /// The shininess of the specular highlight.
    public var shininess: Float = 30

    /// The color map texture.
    public var map: Texture? = nil

    /// The baked light map texture.
    public var lightMap: Texture? = nil

    /// The intensity of the baked light.
    public var lightMapIntensity: Float = 1

    /// The ambient occlusion map texture.
    public var aoMap: Texture? = nil

    /// The intensity of the ambient occlusion effect.
    public var aoMapIntensity: Float = 1

    /// The emissive color of the material.
    public var emissive: Color = Color(0x000000)

    /// The intensity of the emissive color.
    public var emissiveIntensity: Float = 1

    /// The emissive map texture.
    public var emissiveMap: Texture? = nil

    /// The bump map texture.
    public var bumpMap: Texture? = nil

    /// How much the bump map affects the material.
    public var bumpScale: Float = 1

    /// The normal map texture.
    public var normalMap: Texture? = nil

    /// The coordinate space of the normal map.
    public var normalMapType: NormalMapType = TangentSpaceNormalMap

    /// How much the normal map affects the surface.
    public var normalScale: Vector2 = Vector2(1, 1)

    /// The displacement map texture.
    public var displacementMap: Texture? = nil

    /// How much the displacement map affects the mesh.
    public var displacementScale: Float = 1

    /// The offset of the displacement values.
    public var displacementBias: Float = 0

    /// The specular map texture.
    public var specularMap: Texture? = nil

    /// The alpha map texture.
    public var alphaMap: Texture? = nil

    /// The environment map texture.
    public var envMap: Texture? = nil

    /// The rotation of the environment map.
    public var envMapRotation: Euler = Euler()

    /// How the environment map is combined with the surface color.
    public var combine: CombineOperation = MultiplyOperation

    /// How strongly the environment map affects the surface.
    public var reflectivity: Float = 1

    /// The intensity of the environment map.
    public var envMapIntensity: Float = 1

    /// The refraction ratio used for refraction mappings.
    public var refractionRatio: Float = 0.98

    /// Whether the geometry is rendered as a wireframe.
    public var wireframe: Bool = false

    /// The wireframe line thickness.
    public var wireframeLinewidth: Float = 1

    /// The appearance of wireframe ends.
    public var wireframeLinecap: String = "round"

    /// The appearance of wireframe joints.
    public var wireframeLinejoin: String = "round"

    /// Whether flat shading is used.
    public var flatShading: Bool = false

    /// Whether the material is affected by fog.
    public var fog: Bool = true

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "MeshPhongMaterial"
        color = Color(0xffffff)
        specular = Color(0x111111)
        shininess = 30
        map = nil
        lightMap = nil
        lightMapIntensity = 1
        aoMap = nil
        aoMapIntensity = 1
        emissive = Color(0x000000)
        emissiveIntensity = 1
        emissiveMap = nil
        bumpMap = nil
        bumpScale = 1
        normalMap = nil
        normalMapType = TangentSpaceNormalMap
        normalScale = Vector2(1, 1)
        displacementMap = nil
        displacementScale = 1
        displacementBias = 0
        specularMap = nil
        alphaMap = nil
        envMap = nil
        envMapRotation = Euler()
        combine = MultiplyOperation
        reflectivity = 1
        envMapIntensity = 1
        refractionRatio = 0.98
        wireframe = false
        wireframeLinewidth = 1
        wireframeLinecap = "round"
        wireframeLinejoin = "round"
        flatShading = false
        fog = true
    }

    /// Creates a material with the given parameters.
    public convenience init(parameters: Parameters) {
        self.init()
        setValues(parameters)
    }

    /// Applies the given parameter values to this material.
    public func setValues(_ parameters: Parameters) {
        apply(parameters)
    }

    private func apply(_ parameters: Parameters) {
        name = parameters.name
        blending = parameters.blending
        side = parameters.side
        vertexColors = parameters.vertexColors
        opacity = parameters.opacity
        transparent = parameters.transparent
        alphaHash = parameters.alphaHash
        alphaTest = parameters.alphaTest
        blendSrc = parameters.blendSrc
        blendDst = parameters.blendDst
        blendEquation = parameters.blendEquation
        blendSrcAlpha = parameters.blendSrcAlpha
        blendDstAlpha = parameters.blendDstAlpha
        blendEquationAlpha = parameters.blendEquationAlpha
        blendColor.copy(parameters.blendColor)
        blendAlpha = parameters.blendAlpha
        depthFunc = parameters.depthFunc
        depthTest = parameters.depthTest
        depthWrite = parameters.depthWrite
        stencilWriteMask = parameters.stencilWriteMask
        stencilFunc = parameters.stencilFunc
        stencilRef = parameters.stencilRef
        stencilFuncMask = parameters.stencilFuncMask
        stencilFail = parameters.stencilFail
        stencilZFail = parameters.stencilZFail
        stencilZPass = parameters.stencilZPass
        stencilWrite = parameters.stencilWrite
        clippingPlanes = parameters.clippingPlanes
        clipIntersection = parameters.clipIntersection
        clipShadows = parameters.clipShadows
        shadowSide = parameters.shadowSide
        colorWrite = parameters.colorWrite
        precision = parameters.precision
        polygonOffset = parameters.polygonOffset
        polygonOffsetFactor = parameters.polygonOffsetFactor
        polygonOffsetUnits = parameters.polygonOffsetUnits
        dithering = parameters.dithering
        alphaToCoverage = parameters.alphaToCoverage
        premultipliedAlpha = parameters.premultipliedAlpha
        forceSinglePass = parameters.forceSinglePass
        allowOverride = parameters.allowOverride
        visible = parameters.visible
        toneMapped = parameters.toneMapped
        userData = parameters.userData
        defines = parameters.defines
        color.copy(parameters.color)
        specular.copy(parameters.specular)
        shininess = parameters.shininess
        map = parameters.map
        lightMap = parameters.lightMap
        lightMapIntensity = parameters.lightMapIntensity
        aoMap = parameters.aoMap
        aoMapIntensity = parameters.aoMapIntensity
        emissive.copy(parameters.emissive)
        emissiveIntensity = parameters.emissiveIntensity
        emissiveMap = parameters.emissiveMap
        bumpMap = parameters.bumpMap
        bumpScale = parameters.bumpScale
        normalMap = parameters.normalMap
        normalMapType = parameters.normalMapType
        normalScale.copy(parameters.normalScale)
        displacementMap = parameters.displacementMap
        displacementScale = parameters.displacementScale
        displacementBias = parameters.displacementBias
        specularMap = parameters.specularMap
        alphaMap = parameters.alphaMap
        envMap = parameters.envMap
        envMapRotation.copy(parameters.envMapRotation)
        combine = parameters.combine
        reflectivity = parameters.reflectivity
        envMapIntensity = parameters.envMapIntensity
        refractionRatio = parameters.refractionRatio
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
        wireframeLinecap = parameters.wireframeLinecap
        wireframeLinejoin = parameters.wireframeLinejoin
        flatShading = parameters.flatShading
        fog = parameters.fog
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? MeshPhongMaterial else { return self }
        color.copy(source.color)
        specular.copy(source.specular)
        shininess = source.shininess
        map = source.map
        lightMap = source.lightMap
        lightMapIntensity = source.lightMapIntensity
        aoMap = source.aoMap
        aoMapIntensity = source.aoMapIntensity
        emissive.copy(source.emissive)
        emissiveIntensity = source.emissiveIntensity
        emissiveMap = source.emissiveMap
        bumpMap = source.bumpMap
        bumpScale = source.bumpScale
        normalMap = source.normalMap
        normalMapType = source.normalMapType
        normalScale.copy(source.normalScale)
        displacementMap = source.displacementMap
        displacementScale = source.displacementScale
        displacementBias = source.displacementBias
        specularMap = source.specularMap
        alphaMap = source.alphaMap
        envMap = source.envMap
        envMapRotation.copy(source.envMapRotation)
        combine = source.combine
        reflectivity = source.reflectivity
        envMapIntensity = source.envMapIntensity
        refractionRatio = source.refractionRatio
        wireframe = source.wireframe
        wireframeLinewidth = source.wireframeLinewidth
        wireframeLinecap = source.wireframeLinecap
        wireframeLinejoin = source.wireframeLinejoin
        flatShading = source.flatShading
        fog = source.fog
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["color"] = color.getHex()
        data["specular"] = specular.getHex()
        data["shininess"] = shininess
        if let map { data["map"] = MaterialSerialization.textureUUID(map, meta: &meta) }
        if let lightMap { data["lightMap"] = MaterialSerialization.textureUUID(lightMap, meta: &meta) }
        if lightMap != nil { data["lightMapIntensity"] = lightMapIntensity }
        if let aoMap { data["aoMap"] = MaterialSerialization.textureUUID(aoMap, meta: &meta) }
        if aoMap != nil { data["aoMapIntensity"] = aoMapIntensity }
        data["emissive"] = emissive.getHex()
        data["emissiveIntensity"] = emissiveIntensity
        if let emissiveMap { data["emissiveMap"] = MaterialSerialization.textureUUID(emissiveMap, meta: &meta) }
        if let bumpMap { data["bumpMap"] = MaterialSerialization.textureUUID(bumpMap, meta: &meta) }
        if bumpMap != nil { data["bumpScale"] = bumpScale }
        if let normalMap { data["normalMap"] = MaterialSerialization.textureUUID(normalMap, meta: &meta) }
        if normalMap != nil { data["normalMapType"] = normalMapType.rawValue }
        if normalMap != nil { data["normalScale"] = normalScale.toArray() }
        if let displacementMap { data["displacementMap"] = MaterialSerialization.textureUUID(displacementMap, meta: &meta) }
        if displacementMap != nil { data["displacementScale"] = displacementScale }
        if displacementMap != nil { data["displacementBias"] = displacementBias }
        if let specularMap { data["specularMap"] = MaterialSerialization.textureUUID(specularMap, meta: &meta) }
        if let alphaMap { data["alphaMap"] = MaterialSerialization.textureUUID(alphaMap, meta: &meta) }
        if let envMap { data["envMap"] = MaterialSerialization.textureUUID(envMap, meta: &meta) }
        data["envMapRotation"] = [envMapRotation.x, envMapRotation.y, envMapRotation.z, envMapRotation.order.rawValue]
        if envMap != nil { data["combine"] = combine.rawValue }
        data["reflectivity"] = reflectivity
        data["envMapIntensity"] = envMapIntensity
        data["refractionRatio"] = refractionRatio
        data["wireframe"] = wireframe
        data["wireframeLinewidth"] = wireframeLinewidth
        data["wireframeLinecap"] = wireframeLinecap
        data["wireframeLinejoin"] = wireframeLinejoin
        data["flatShading"] = flatShading
        data["fog"] = fog
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = materialJSONInt(json["color"]) { color.setHex(value) }
        if let value = materialJSONInt(json["specular"]) { specular.setHex(value) }
        if let value = materialJSONFloat(json["shininess"]) { shininess = value }
        if let uuid = materialJSONString(json["map"]) { map = textures[uuid] }
        if let uuid = materialJSONString(json["lightMap"]) { lightMap = textures[uuid] }
        if let value = materialJSONFloat(json["lightMapIntensity"]) { lightMapIntensity = value }
        if let uuid = materialJSONString(json["aoMap"]) { aoMap = textures[uuid] }
        if let value = materialJSONFloat(json["aoMapIntensity"]) { aoMapIntensity = value }
        if let value = materialJSONInt(json["emissive"]) { emissive.setHex(value) }
        if let value = materialJSONFloat(json["emissiveIntensity"]) { emissiveIntensity = value }
        if let uuid = materialJSONString(json["emissiveMap"]) { emissiveMap = textures[uuid] }
        if let uuid = materialJSONString(json["bumpMap"]) { bumpMap = textures[uuid] }
        if let value = materialJSONFloat(json["bumpScale"]) { bumpScale = value }
        if let uuid = materialJSONString(json["normalMap"]) { normalMap = textures[uuid] }
        if let value = materialJSONInt(json["normalMapType"]), let value = NormalMapType(rawValue: value) { normalMapType = value }
        if let value = materialJSONFloats(json["normalScale"]) { normalScale.fromArray(value) }
        if let uuid = materialJSONString(json["displacementMap"]) { displacementMap = textures[uuid] }
        if let value = materialJSONFloat(json["displacementScale"]) { displacementScale = value }
        if let value = materialJSONFloat(json["displacementBias"]) { displacementBias = value }
        if let uuid = materialJSONString(json["specularMap"]) { specularMap = textures[uuid] }
        if let uuid = materialJSONString(json["alphaMap"]) { alphaMap = textures[uuid] }
        if let uuid = materialJSONString(json["envMap"]) { envMap = textures[uuid] }
        if let value = json["envMapRotation"] as? [Any] { envMapRotation.fromArray(value) }
        if let value = materialJSONInt(json["combine"]), let value = CombineOperation(rawValue: value) { combine = value }
        if let value = materialJSONFloat(json["reflectivity"]) { reflectivity = value }
        if let value = materialJSONFloat(json["envMapIntensity"]) { envMapIntensity = value }
        if let value = materialJSONFloat(json["refractionRatio"]) { refractionRatio = value }
        if let value = materialJSONBool(json["wireframe"]) { wireframe = value }
        if let value = materialJSONFloat(json["wireframeLinewidth"]) { wireframeLinewidth = value }
        if let value = materialJSONString(json["wireframeLinecap"]) { wireframeLinecap = value }
        if let value = materialJSONString(json["wireframeLinejoin"]) { wireframeLinejoin = value }
        if let value = materialJSONBool(json["flatShading"]) { flatShading = value }
        if let value = materialJSONBool(json["fog"]) { fog = value }
        return self
    }
}
