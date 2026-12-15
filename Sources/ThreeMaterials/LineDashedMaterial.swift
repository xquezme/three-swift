import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material for rendering dashed lines.
///
/// ```js
/// const material = new THREE.LineDashedMaterial( { dashSize: 3, gapSize: 1 } );
/// ```
///
/// ```swift
/// let material = LineDashedMaterial(parameters: .init(dashSize: 3, gapSize: 1))
/// ```
@MainActor
@ThreeFlag("isLineDashedMaterial")
open class LineDashedMaterial: LineBasicMaterial {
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
        /// The map parameter.
        public var map: Texture?
        /// The linewidth parameter.
        public var linewidth: Float
        /// The linecap parameter.
        public var linecap: String
        /// The linejoin parameter.
        public var linejoin: String
        /// The fog parameter.
        public var fog: Bool
        /// The scale parameter.
        public var scale: Float
        /// The dashSize parameter.
        public var dashSize: Float
        /// The gapSize parameter.
        public var gapSize: Float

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
            map: Texture? = nil,
            linewidth: Float = 1,
            linecap: String = "round",
            linejoin: String = "round",
            fog: Bool = true,
            scale: Float = 1,
            dashSize: Float = 3,
            gapSize: Float = 1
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
            self.map = map
            self.linewidth = linewidth
            self.linecap = linecap
            self.linejoin = linejoin
            self.fog = fog
            self.scale = scale
            self.dashSize = dashSize
            self.gapSize = gapSize
        }
    }

    /// The scale of the dashed line pattern.
    public var scale: Float = 1

    /// The length of each dash.
    public var dashSize: Float = 3

    /// The length of each gap.
    public var gapSize: Float = 1

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "LineDashedMaterial"
        scale = 1
        dashSize = 3
        gapSize = 1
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
        map = parameters.map
        linewidth = parameters.linewidth
        linecap = parameters.linecap
        linejoin = parameters.linejoin
        fog = parameters.fog
        scale = parameters.scale
        dashSize = parameters.dashSize
        gapSize = parameters.gapSize
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? LineDashedMaterial else { return self }
        scale = source.scale
        dashSize = source.dashSize
        gapSize = source.gapSize
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["scale"] = scale
        data["dashSize"] = dashSize
        data["gapSize"] = gapSize
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = materialJSONFloat(json["scale"]) { scale = value }
        if let value = materialJSONFloat(json["dashSize"]) { dashSize = value }
        if let value = materialJSONFloat(json["gapSize"]) { gapSize = value }
        return self
    }
}
