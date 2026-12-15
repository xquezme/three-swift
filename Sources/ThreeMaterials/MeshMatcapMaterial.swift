import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material shaded by a matcap texture.
///
/// ```js
/// const material = new THREE.MeshMatcapMaterial( { matcap: texture } );
/// ```
///
/// ```swift
/// let material = MeshMatcapMaterial(parameters: .init(matcap: texture))
/// ```
@MainActor
@ThreeFlag("isMeshMatcapMaterial")
open class MeshMatcapMaterial: Material {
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
        /// The matcap parameter.
        public var matcap: Texture?
        /// The map parameter.
        public var map: Texture?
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
        /// The alphaMap parameter.
        public var alphaMap: Texture?
        /// The wireframe parameter.
        public var wireframe: Bool
        /// The wireframeLinewidth parameter.
        public var wireframeLinewidth: Float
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
            defines: [String: String] = ["MATCAP": ""],
            color: any MaterialColorConvertible = Color(0xffffff),
            matcap: Texture? = nil,
            map: Texture? = nil,
            bumpMap: Texture? = nil,
            bumpScale: Float = 1,
            normalMap: Texture? = nil,
            normalMapType: NormalMapType = TangentSpaceNormalMap,
            normalScale: Vector2 = Vector2(1, 1),
            displacementMap: Texture? = nil,
            displacementScale: Float = 1,
            displacementBias: Float = 0,
            alphaMap: Texture? = nil,
            wireframe: Bool = false,
            wireframeLinewidth: Float = 1,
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
            self.matcap = matcap
            self.map = map
            self.bumpMap = bumpMap
            self.bumpScale = bumpScale
            self.normalMap = normalMap
            self.normalMapType = normalMapType
            self.normalScale = normalScale
            self.displacementMap = displacementMap
            self.displacementScale = displacementScale
            self.displacementBias = displacementBias
            self.alphaMap = alphaMap
            self.wireframe = wireframe
            self.wireframeLinewidth = wireframeLinewidth
            self.flatShading = flatShading
            self.fog = fog
        }
    }

    /// The base color of the material.
    public var color: Color = Color(0xffffff)

    /// The matcap texture.
    public var matcap: Texture? = nil

    /// The color map texture.
    public var map: Texture? = nil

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

    /// The alpha map texture.
    public var alphaMap: Texture? = nil

    /// Whether the geometry is rendered as a wireframe.
    public var wireframe: Bool = false

    /// The wireframe line thickness.
    public var wireframeLinewidth: Float = 1

    /// Whether flat shading is used.
    public var flatShading: Bool = false

    /// Whether the material is affected by fog.
    public var fog: Bool = true

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "MeshMatcapMaterial"
        defines = ["MATCAP": ""]
        color = Color(0xffffff)
        matcap = nil
        map = nil
        bumpMap = nil
        bumpScale = 1
        normalMap = nil
        normalMapType = TangentSpaceNormalMap
        normalScale = Vector2(1, 1)
        displacementMap = nil
        displacementScale = 1
        displacementBias = 0
        alphaMap = nil
        wireframe = false
        wireframeLinewidth = 1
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
        matcap = parameters.matcap
        map = parameters.map
        bumpMap = parameters.bumpMap
        bumpScale = parameters.bumpScale
        normalMap = parameters.normalMap
        normalMapType = parameters.normalMapType
        normalScale.copy(parameters.normalScale)
        displacementMap = parameters.displacementMap
        displacementScale = parameters.displacementScale
        displacementBias = parameters.displacementBias
        alphaMap = parameters.alphaMap
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
        flatShading = parameters.flatShading
        fog = parameters.fog
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? MeshMatcapMaterial else { return self }
        color.copy(source.color)
        matcap = source.matcap
        map = source.map
        bumpMap = source.bumpMap
        bumpScale = source.bumpScale
        normalMap = source.normalMap
        normalMapType = source.normalMapType
        normalScale.copy(source.normalScale)
        displacementMap = source.displacementMap
        displacementScale = source.displacementScale
        displacementBias = source.displacementBias
        alphaMap = source.alphaMap
        wireframe = source.wireframe
        wireframeLinewidth = source.wireframeLinewidth
        flatShading = source.flatShading
        fog = source.fog
        defines = ["MATCAP": ""]
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["color"] = color.getHex()
        if let matcap { data["matcap"] = MaterialSerialization.textureUUID(matcap, meta: &meta) }
        if let map { data["map"] = MaterialSerialization.textureUUID(map, meta: &meta) }
        if let bumpMap { data["bumpMap"] = MaterialSerialization.textureUUID(bumpMap, meta: &meta) }
        if bumpMap != nil { data["bumpScale"] = bumpScale }
        if let normalMap { data["normalMap"] = MaterialSerialization.textureUUID(normalMap, meta: &meta) }
        if normalMap != nil { data["normalMapType"] = normalMapType.rawValue }
        if normalMap != nil { data["normalScale"] = normalScale.toArray() }
        if let displacementMap { data["displacementMap"] = MaterialSerialization.textureUUID(displacementMap, meta: &meta) }
        if displacementMap != nil { data["displacementScale"] = displacementScale }
        if displacementMap != nil { data["displacementBias"] = displacementBias }
        if let alphaMap { data["alphaMap"] = MaterialSerialization.textureUUID(alphaMap, meta: &meta) }
        data["wireframe"] = wireframe
        data["wireframeLinewidth"] = wireframeLinewidth
        data["flatShading"] = flatShading
        data["fog"] = fog
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = materialJSONInt(json["color"]) { color.setHex(value) }
        if let uuid = materialJSONString(json["matcap"]) { matcap = textures[uuid] }
        if let uuid = materialJSONString(json["map"]) { map = textures[uuid] }
        if let uuid = materialJSONString(json["bumpMap"]) { bumpMap = textures[uuid] }
        if let value = materialJSONFloat(json["bumpScale"]) { bumpScale = value }
        if let uuid = materialJSONString(json["normalMap"]) { normalMap = textures[uuid] }
        if let value = materialJSONInt(json["normalMapType"]), let value = NormalMapType(rawValue: value) { normalMapType = value }
        if let value = materialJSONFloats(json["normalScale"]) { normalScale.fromArray(value) }
        if let uuid = materialJSONString(json["displacementMap"]) { displacementMap = textures[uuid] }
        if let value = materialJSONFloat(json["displacementScale"]) { displacementScale = value }
        if let value = materialJSONFloat(json["displacementBias"]) { displacementBias = value }
        if let uuid = materialJSONString(json["alphaMap"]) { alphaMap = textures[uuid] }
        if let value = materialJSONBool(json["wireframe"]) { wireframe = value }
        if let value = materialJSONFloat(json["wireframeLinewidth"]) { wireframeLinewidth = value }
        if let value = materialJSONBool(json["flatShading"]) { flatShading = value }
        if let value = materialJSONBool(json["fog"]) { fog = value }
        return self
    }
}
