import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A physically based material that extends the standard material with clearcoat, transmission, sheen, and other effects.
///
/// ```js
/// const material = new THREE.MeshPhysicalMaterial( { clearcoat: 1.0, ior: 1.4 } );
/// ```
///
/// ```swift
/// let material = MeshPhysicalMaterial(parameters: .init(clearcoat: 1.0, ior: 1.4))
/// ```
@MainActor
@ThreeFlag("isMeshPhysicalMaterial")
open class MeshPhysicalMaterial: MeshStandardMaterial {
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
        /// The roughness parameter.
        public var roughness: Float
        /// The metalness parameter.
        public var metalness: Float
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
        /// The roughnessMap parameter.
        public var roughnessMap: Texture?
        /// The metalnessMap parameter.
        public var metalnessMap: Texture?
        /// The alphaMap parameter.
        public var alphaMap: Texture?
        /// The envMap parameter.
        public var envMap: Texture?
        /// The envMapRotation parameter.
        public var envMapRotation: Euler
        /// The envMapIntensity parameter.
        public var envMapIntensity: Float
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
        /// The anisotropy parameter.
        public var anisotropy: Float
        /// The anisotropyRotation parameter.
        public var anisotropyRotation: Float
        /// The anisotropyMap parameter.
        public var anisotropyMap: Texture?
        /// The clearcoat parameter.
        public var clearcoat: Float
        /// The clearcoatMap parameter.
        public var clearcoatMap: Texture?
        /// The clearcoatRoughness parameter.
        public var clearcoatRoughness: Float
        /// The clearcoatRoughnessMap parameter.
        public var clearcoatRoughnessMap: Texture?
        /// The clearcoatNormalScale parameter.
        public var clearcoatNormalScale: Vector2
        /// The clearcoatNormalMap parameter.
        public var clearcoatNormalMap: Texture?
        /// The diffuseRoughness parameter.
        public var diffuseRoughness: Float
        /// The diffuseRoughnessMap parameter.
        public var diffuseRoughnessMap: Texture?
        /// The dispersion parameter.
        public var dispersion: Float
        /// The ior parameter.
        public var ior: Float
        /// The reflectivity parameter.
        public var reflectivity: Float?
        /// The iridescence parameter.
        public var iridescence: Float
        /// The iridescenceMap parameter.
        public var iridescenceMap: Texture?
        /// The iridescenceIOR parameter.
        public var iridescenceIOR: Float
        /// The iridescenceThicknessMinimum parameter.
        public var iridescenceThicknessMinimum: Float
        /// The iridescenceThicknessMaximum parameter.
        public var iridescenceThicknessMaximum: Float
        /// The iridescenceThicknessMap parameter.
        public var iridescenceThicknessMap: Texture?
        /// The iridescenceThicknessRange parameter.
        public var iridescenceThicknessRange: [Float]?
        /// The retroreflectivity parameter.
        public var retroreflectivity: Float
        /// The sheen parameter.
        public var sheen: Float
        /// The sheenColor parameter.
        public var sheenColor: Color
        /// The sheenColorMap parameter.
        public var sheenColorMap: Texture?
        /// The sheenRoughness parameter.
        public var sheenRoughness: Float
        /// The sheenRoughnessMap parameter.
        public var sheenRoughnessMap: Texture?
        /// The transmission parameter.
        public var transmission: Float
        /// The transmissionMap parameter.
        public var transmissionMap: Texture?
        /// The thickness parameter.
        public var thickness: Float
        /// The thicknessMap parameter.
        public var thicknessMap: Texture?
        /// The attenuationDistance parameter.
        public var attenuationDistance: Float
        /// The attenuationColor parameter.
        public var attenuationColor: Color
        /// The specularIntensity parameter.
        public var specularIntensity: Float
        /// The specularIntensityMap parameter.
        public var specularIntensityMap: Texture?
        /// The specularColor parameter.
        public var specularColor: Color
        /// The specularColorMap parameter.
        public var specularColorMap: Texture?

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
            defines: [String: String] = ["STANDARD": "", "PHYSICAL": ""],
            color: any MaterialColorConvertible = Color(0xffffff),
            roughness: Float = 1,
            metalness: Float = 0,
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
            roughnessMap: Texture? = nil,
            metalnessMap: Texture? = nil,
            alphaMap: Texture? = nil,
            envMap: Texture? = nil,
            envMapRotation: Euler = Euler(),
            envMapIntensity: Float = 1,
            wireframe: Bool = false,
            wireframeLinewidth: Float = 1,
            wireframeLinecap: String = "round",
            wireframeLinejoin: String = "round",
            flatShading: Bool = false,
            fog: Bool = true,
            anisotropy: Float = 0,
            anisotropyRotation: Float = 0,
            anisotropyMap: Texture? = nil,
            clearcoat: Float = 0,
            clearcoatMap: Texture? = nil,
            clearcoatRoughness: Float = 0,
            clearcoatRoughnessMap: Texture? = nil,
            clearcoatNormalScale: Vector2 = Vector2(1, 1),
            clearcoatNormalMap: Texture? = nil,
            diffuseRoughness: Float = 0,
            diffuseRoughnessMap: Texture? = nil,
            dispersion: Float = 0,
            ior: Float = 1.5,
            reflectivity: Float? = nil,
            iridescence: Float = 0,
            iridescenceMap: Texture? = nil,
            iridescenceIOR: Float = 1.3,
            iridescenceThicknessMinimum: Float = 100,
            iridescenceThicknessMaximum: Float = 400,
            iridescenceThicknessMap: Texture? = nil,
            iridescenceThicknessRange: [Float]? = nil,
            retroreflectivity: Float = 0,
            sheen: Float = 0,
            sheenColor: any MaterialColorConvertible = Color(0x000000),
            sheenColorMap: Texture? = nil,
            sheenRoughness: Float = 1,
            sheenRoughnessMap: Texture? = nil,
            transmission: Float = 0,
            transmissionMap: Texture? = nil,
            thickness: Float = 0,
            thicknessMap: Texture? = nil,
            attenuationDistance: Float = .infinity,
            attenuationColor: any MaterialColorConvertible = Color(1, 1, 1),
            specularIntensity: Float = 1,
            specularIntensityMap: Texture? = nil,
            specularColor: any MaterialColorConvertible = Color(1, 1, 1),
            specularColorMap: Texture? = nil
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
            self.roughness = roughness
            self.metalness = metalness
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
            self.roughnessMap = roughnessMap
            self.metalnessMap = metalnessMap
            self.alphaMap = alphaMap
            self.envMap = envMap
            self.envMapRotation = envMapRotation
            self.envMapIntensity = envMapIntensity
            self.wireframe = wireframe
            self.wireframeLinewidth = wireframeLinewidth
            self.wireframeLinecap = wireframeLinecap
            self.wireframeLinejoin = wireframeLinejoin
            self.flatShading = flatShading
            self.fog = fog
            self.anisotropy = anisotropy
            self.anisotropyRotation = anisotropyRotation
            self.anisotropyMap = anisotropyMap
            self.clearcoat = clearcoat
            self.clearcoatMap = clearcoatMap
            self.clearcoatRoughness = clearcoatRoughness
            self.clearcoatRoughnessMap = clearcoatRoughnessMap
            self.clearcoatNormalScale = clearcoatNormalScale
            self.clearcoatNormalMap = clearcoatNormalMap
            self.diffuseRoughness = diffuseRoughness
            self.diffuseRoughnessMap = diffuseRoughnessMap
            self.dispersion = dispersion
            self.ior = ior
            self.reflectivity = reflectivity
            self.iridescence = iridescence
            self.iridescenceMap = iridescenceMap
            self.iridescenceIOR = iridescenceIOR
            self.iridescenceThicknessMinimum = iridescenceThicknessMinimum
            self.iridescenceThicknessMaximum = iridescenceThicknessMaximum
            self.iridescenceThicknessMap = iridescenceThicknessMap
            self.iridescenceThicknessRange = iridescenceThicknessRange
            self.retroreflectivity = retroreflectivity
            self.sheen = sheen
            self.sheenColor = sheenColor.materialColor
            self.sheenColorMap = sheenColorMap
            self.sheenRoughness = sheenRoughness
            self.sheenRoughnessMap = sheenRoughnessMap
            self.transmission = transmission
            self.transmissionMap = transmissionMap
            self.thickness = thickness
            self.thicknessMap = thicknessMap
            self.attenuationDistance = attenuationDistance
            self.attenuationColor = attenuationColor.materialColor
            self.specularIntensity = specularIntensity
            self.specularIntensityMap = specularIntensityMap
            self.specularColor = specularColor.materialColor
            self.specularColorMap = specularColorMap
        }
    }

    private var _anisotropy: Float = 0

    /// The anisotropy strength.
    public var anisotropy: Float {
        get { _anisotropy }
        set {
            if (_anisotropy > 0) != (newValue > 0) {
                version += 1
            }
            _anisotropy = newValue
        }
    }

    /// The anisotropy rotation in radians.
    public var anisotropyRotation: Float = 0

    /// The anisotropy map texture.
    public var anisotropyMap: Texture? = nil

    private var _clearcoat: Float = 0

    /// The clearcoat layer strength.
    public var clearcoat: Float {
        get { _clearcoat }
        set {
            if (_clearcoat > 0) != (newValue > 0) {
                version += 1
            }
            _clearcoat = newValue
        }
    }

    /// The clearcoat map texture.
    public var clearcoatMap: Texture? = nil

    /// The roughness of the clearcoat layer.
    public var clearcoatRoughness: Float = 0

    /// The clearcoat roughness map texture.
    public var clearcoatRoughnessMap: Texture? = nil

    /// How much the clearcoat normal map affects the surface.
    public var clearcoatNormalScale: Vector2 = Vector2(1, 1)

    /// The clearcoat normal map texture.
    public var clearcoatNormalMap: Texture? = nil

    private var _diffuseRoughness: Float = 0

    /// The diffuse roughness of the material.
    public var diffuseRoughness: Float {
        get { _diffuseRoughness }
        set {
            if (_diffuseRoughness > 0) != (newValue > 0) {
                version += 1
            }
            _diffuseRoughness = newValue
        }
    }

    /// The diffuse roughness map texture.
    public var diffuseRoughnessMap: Texture? = nil

    private var _dispersion: Float = 0

    /// The dispersion strength.
    public var dispersion: Float {
        get { _dispersion }
        set {
            if (_dispersion > 0) != (newValue > 0) {
                version += 1
            }
            _dispersion = newValue
        }
    }

    /// The index of refraction.
    public var ior: Float = 1.5

    /// How strongly the environment map affects the surface.
    public var reflectivity: Float {
        get {
            MathUtils.clamp(2.5 * (ior - 1) / (ior + 1), 0, 1)
        }
        set {
            ior = (1 + 0.4 * newValue) / (1 - 0.4 * newValue)
        }
    }

    private var _iridescence: Float = 0

    /// The iridescence strength.
    public var iridescence: Float {
        get { _iridescence }
        set {
            if (_iridescence > 0) != (newValue > 0) {
                version += 1
            }
            _iridescence = newValue
        }
    }

    /// The iridescence map texture.
    public var iridescenceMap: Texture? = nil

    /// The index of refraction of the iridescent layer.
    public var iridescenceIOR: Float = 1.3

    /// The minimum thickness of the iridescent layer.
    public var iridescenceThicknessMinimum: Float = 100

    /// The maximum thickness of the iridescent layer.
    public var iridescenceThicknessMaximum: Float = 400

    /// The iridescence thickness map texture.
    public var iridescenceThicknessMap: Texture? = nil

    /// The deprecated iridescence thickness range.
    public var iridescenceThicknessRange: [Float] {
        get { [iridescenceThicknessMinimum, iridescenceThicknessMaximum] }
        set {
            iridescenceThicknessMinimum = newValue[0]
            iridescenceThicknessMaximum = newValue[1]
        }
    }

    private var _retroreflectivity: Float = 0

    /// The retroreflectivity strength.
    public var retroreflectivity: Float {
        get { _retroreflectivity }
        set {
            if (_retroreflectivity > 0) != (newValue > 0) {
                version += 1
            }
            _retroreflectivity = newValue
        }
    }

    private var _sheen: Float = 0

    /// The sheen strength.
    public var sheen: Float {
        get { _sheen }
        set {
            if (_sheen > 0) != (newValue > 0) {
                version += 1
            }
            _sheen = newValue
        }
    }

    /// The sheen color.
    public var sheenColor: Color = Color(0x000000)

    /// The sheen color map texture.
    public var sheenColorMap: Texture? = nil

    /// The roughness of the sheen layer.
    public var sheenRoughness: Float = 1

    /// The sheen roughness map texture.
    public var sheenRoughnessMap: Texture? = nil

    private var _transmission: Float = 0

    /// The transmission strength.
    public var transmission: Float {
        get { _transmission }
        set {
            if (_transmission > 0) != (newValue > 0) {
                version += 1
            }
            _transmission = newValue
        }
    }

    /// The transmission map texture.
    public var transmissionMap: Texture? = nil

    /// The thickness of transmissive surfaces.
    public var thickness: Float = 0

    /// The thickness map texture.
    public var thicknessMap: Texture? = nil

    /// The distance over which transmitted light attenuates.
    public var attenuationDistance: Float = .infinity

    /// The color of transmitted light at maximum attenuation.
    public var attenuationColor: Color = Color(1, 1, 1)

    /// The intensity of the specular reflection.
    public var specularIntensity: Float = 1

    /// The specular intensity map texture.
    public var specularIntensityMap: Texture? = nil

    /// The color of the specular reflection.
    public var specularColor: Color = Color(1, 1, 1)

    /// The specular color map texture.
    public var specularColorMap: Texture? = nil

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "MeshPhysicalMaterial"
        defines = ["STANDARD": "", "PHYSICAL": ""]
        anisotropyRotation = 0
        anisotropyMap = nil
        clearcoatMap = nil
        clearcoatRoughness = 0
        clearcoatRoughnessMap = nil
        clearcoatNormalScale = Vector2(1, 1)
        clearcoatNormalMap = nil
        diffuseRoughnessMap = nil
        ior = 1.5
        iridescenceMap = nil
        iridescenceIOR = 1.3
        iridescenceThicknessMinimum = 100
        iridescenceThicknessMaximum = 400
        iridescenceThicknessMap = nil
        sheenColor = Color(0x000000)
        sheenColorMap = nil
        sheenRoughness = 1
        sheenRoughnessMap = nil
        transmissionMap = nil
        thickness = 0
        thicknessMap = nil
        attenuationDistance = .infinity
        attenuationColor = Color(1, 1, 1)
        specularIntensity = 1
        specularIntensityMap = nil
        specularColor = Color(1, 1, 1)
        specularColorMap = nil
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
        roughness = parameters.roughness
        metalness = parameters.metalness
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
        roughnessMap = parameters.roughnessMap
        metalnessMap = parameters.metalnessMap
        alphaMap = parameters.alphaMap
        envMap = parameters.envMap
        envMapRotation.copy(parameters.envMapRotation)
        envMapIntensity = parameters.envMapIntensity
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
        wireframeLinecap = parameters.wireframeLinecap
        wireframeLinejoin = parameters.wireframeLinejoin
        flatShading = parameters.flatShading
        fog = parameters.fog
        anisotropy = parameters.anisotropy
        anisotropyRotation = parameters.anisotropyRotation
        anisotropyMap = parameters.anisotropyMap
        clearcoat = parameters.clearcoat
        clearcoatMap = parameters.clearcoatMap
        clearcoatRoughness = parameters.clearcoatRoughness
        clearcoatRoughnessMap = parameters.clearcoatRoughnessMap
        clearcoatNormalScale.copy(parameters.clearcoatNormalScale)
        clearcoatNormalMap = parameters.clearcoatNormalMap
        diffuseRoughness = parameters.diffuseRoughness
        diffuseRoughnessMap = parameters.diffuseRoughnessMap
        dispersion = parameters.dispersion
        ior = parameters.ior
        if let value = parameters.reflectivity { reflectivity = value }
        iridescence = parameters.iridescence
        iridescenceMap = parameters.iridescenceMap
        iridescenceIOR = parameters.iridescenceIOR
        iridescenceThicknessMinimum = parameters.iridescenceThicknessMinimum
        iridescenceThicknessMaximum = parameters.iridescenceThicknessMaximum
        iridescenceThicknessMap = parameters.iridescenceThicknessMap
        if let value = parameters.iridescenceThicknessRange { iridescenceThicknessRange = value }
        retroreflectivity = parameters.retroreflectivity
        sheen = parameters.sheen
        sheenColor.copy(parameters.sheenColor)
        sheenColorMap = parameters.sheenColorMap
        sheenRoughness = parameters.sheenRoughness
        sheenRoughnessMap = parameters.sheenRoughnessMap
        transmission = parameters.transmission
        transmissionMap = parameters.transmissionMap
        thickness = parameters.thickness
        thicknessMap = parameters.thicknessMap
        attenuationDistance = parameters.attenuationDistance
        attenuationColor.copy(parameters.attenuationColor)
        specularIntensity = parameters.specularIntensity
        specularIntensityMap = parameters.specularIntensityMap
        specularColor.copy(parameters.specularColor)
        specularColorMap = parameters.specularColorMap
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? MeshPhysicalMaterial else { return self }
        anisotropy = source.anisotropy
        anisotropyRotation = source.anisotropyRotation
        anisotropyMap = source.anisotropyMap
        clearcoat = source.clearcoat
        clearcoatMap = source.clearcoatMap
        clearcoatRoughness = source.clearcoatRoughness
        clearcoatRoughnessMap = source.clearcoatRoughnessMap
        clearcoatNormalScale.copy(source.clearcoatNormalScale)
        clearcoatNormalMap = source.clearcoatNormalMap
        diffuseRoughness = source.diffuseRoughness
        diffuseRoughnessMap = source.diffuseRoughnessMap
        dispersion = source.dispersion
        ior = source.ior
        iridescence = source.iridescence
        iridescenceMap = source.iridescenceMap
        iridescenceIOR = source.iridescenceIOR
        iridescenceThicknessMinimum = source.iridescenceThicknessMinimum
        iridescenceThicknessMaximum = source.iridescenceThicknessMaximum
        iridescenceThicknessMap = source.iridescenceThicknessMap
        retroreflectivity = source.retroreflectivity
        sheen = source.sheen
        sheenColor.copy(source.sheenColor)
        sheenColorMap = source.sheenColorMap
        sheenRoughness = source.sheenRoughness
        sheenRoughnessMap = source.sheenRoughnessMap
        transmission = source.transmission
        transmissionMap = source.transmissionMap
        thickness = source.thickness
        thicknessMap = source.thicknessMap
        attenuationDistance = source.attenuationDistance
        attenuationColor.copy(source.attenuationColor)
        specularIntensity = source.specularIntensity
        specularIntensityMap = source.specularIntensityMap
        specularColor.copy(source.specularColor)
        specularColorMap = source.specularColorMap
        defines = ["STANDARD": "", "PHYSICAL": ""]
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["anisotropy"] = anisotropy
        data["anisotropyRotation"] = anisotropyRotation
        if let anisotropyMap { data["anisotropyMap"] = MaterialSerialization.textureUUID(anisotropyMap, meta: &meta) }
        data["clearcoat"] = clearcoat
        if let clearcoatMap { data["clearcoatMap"] = MaterialSerialization.textureUUID(clearcoatMap, meta: &meta) }
        data["clearcoatRoughness"] = clearcoatRoughness
        if let clearcoatRoughnessMap { data["clearcoatRoughnessMap"] = MaterialSerialization.textureUUID(clearcoatRoughnessMap, meta: &meta) }
        if clearcoatNormalMap != nil { data["clearcoatNormalScale"] = clearcoatNormalScale.toArray() }
        if let clearcoatNormalMap { data["clearcoatNormalMap"] = MaterialSerialization.textureUUID(clearcoatNormalMap, meta: &meta) }
        data["diffuseRoughness"] = diffuseRoughness
        if let diffuseRoughnessMap { data["diffuseRoughnessMap"] = MaterialSerialization.textureUUID(diffuseRoughnessMap, meta: &meta) }
        data["dispersion"] = dispersion
        data["reflectivity"] = reflectivity
        data["iridescence"] = iridescence
        if let iridescenceMap { data["iridescenceMap"] = MaterialSerialization.textureUUID(iridescenceMap, meta: &meta) }
        data["iridescenceIOR"] = iridescenceIOR
        data["iridescenceThicknessMinimum"] = iridescenceThicknessMinimum
        data["iridescenceThicknessMaximum"] = iridescenceThicknessMaximum
        if let iridescenceThicknessMap { data["iridescenceThicknessMap"] = MaterialSerialization.textureUUID(iridescenceThicknessMap, meta: &meta) }
        data["retroreflectivity"] = retroreflectivity
        data["sheen"] = sheen
        data["sheenColor"] = sheenColor.getHex()
        if let sheenColorMap { data["sheenColorMap"] = MaterialSerialization.textureUUID(sheenColorMap, meta: &meta) }
        data["sheenRoughness"] = sheenRoughness
        if let sheenRoughnessMap { data["sheenRoughnessMap"] = MaterialSerialization.textureUUID(sheenRoughnessMap, meta: &meta) }
        data["transmission"] = transmission
        if let transmissionMap { data["transmissionMap"] = MaterialSerialization.textureUUID(transmissionMap, meta: &meta) }
        data["thickness"] = thickness
        if let thicknessMap { data["thicknessMap"] = MaterialSerialization.textureUUID(thicknessMap, meta: &meta) }
        data["attenuationDistance"] = attenuationDistance
        data["attenuationColor"] = attenuationColor.getHex()
        data["specularIntensity"] = specularIntensity
        if let specularIntensityMap { data["specularIntensityMap"] = MaterialSerialization.textureUUID(specularIntensityMap, meta: &meta) }
        data["specularColor"] = specularColor.getHex()
        if let specularColorMap { data["specularColorMap"] = MaterialSerialization.textureUUID(specularColorMap, meta: &meta) }
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = materialJSONFloat(json["anisotropy"]) { anisotropy = value }
        if let value = materialJSONFloat(json["anisotropyRotation"]) { anisotropyRotation = value }
        if let uuid = materialJSONString(json["anisotropyMap"]) { anisotropyMap = textures[uuid] }
        if let value = materialJSONFloat(json["clearcoat"]) { clearcoat = value }
        if let uuid = materialJSONString(json["clearcoatMap"]) { clearcoatMap = textures[uuid] }
        if let value = materialJSONFloat(json["clearcoatRoughness"]) { clearcoatRoughness = value }
        if let uuid = materialJSONString(json["clearcoatRoughnessMap"]) { clearcoatRoughnessMap = textures[uuid] }
        if let value = materialJSONFloats(json["clearcoatNormalScale"]) { clearcoatNormalScale.fromArray(value) }
        if let uuid = materialJSONString(json["clearcoatNormalMap"]) { clearcoatNormalMap = textures[uuid] }
        if let value = materialJSONFloat(json["diffuseRoughness"]) { diffuseRoughness = value }
        if let uuid = materialJSONString(json["diffuseRoughnessMap"]) { diffuseRoughnessMap = textures[uuid] }
        if let value = materialJSONFloat(json["dispersion"]) { dispersion = value }
        if let value = materialJSONFloat(json["ior"]) { ior = value }
        if let value = materialJSONFloat(json["reflectivity"]) { reflectivity = value }
        if let value = materialJSONFloat(json["iridescence"]) { iridescence = value }
        if let uuid = materialJSONString(json["iridescenceMap"]) { iridescenceMap = textures[uuid] }
        if let value = materialJSONFloat(json["iridescenceIOR"]) { iridescenceIOR = value }
        if let value = materialJSONFloat(json["iridescenceThicknessMinimum"]) { iridescenceThicknessMinimum = value }
        if let value = materialJSONFloat(json["iridescenceThicknessMaximum"]) { iridescenceThicknessMaximum = value }
        if let uuid = materialJSONString(json["iridescenceThicknessMap"]) { iridescenceThicknessMap = textures[uuid] }
        if let value = materialJSONFloats(json["iridescenceThicknessRange"]) { iridescenceThicknessRange = value }
        if let value = materialJSONFloat(json["retroreflectivity"]) { retroreflectivity = value }
        if let value = materialJSONFloat(json["sheen"]) { sheen = value }
        if let value = materialJSONInt(json["sheenColor"]) { sheenColor.setHex(value) }
        if let uuid = materialJSONString(json["sheenColorMap"]) { sheenColorMap = textures[uuid] }
        if let value = materialJSONFloat(json["sheenRoughness"]) { sheenRoughness = value }
        if let uuid = materialJSONString(json["sheenRoughnessMap"]) { sheenRoughnessMap = textures[uuid] }
        if let value = materialJSONFloat(json["transmission"]) { transmission = value }
        if let uuid = materialJSONString(json["transmissionMap"]) { transmissionMap = textures[uuid] }
        if let value = materialJSONFloat(json["thickness"]) { thickness = value }
        if let uuid = materialJSONString(json["thicknessMap"]) { thicknessMap = textures[uuid] }
        if let value = materialJSONFloat(json["attenuationDistance"]) { attenuationDistance = value }
        if let value = materialJSONInt(json["attenuationColor"]) { attenuationColor.setHex(value) }
        if let value = materialJSONFloat(json["specularIntensity"]) { specularIntensity = value }
        if let uuid = materialJSONString(json["specularIntensityMap"]) { specularIntensityMap = textures[uuid] }
        if let value = materialJSONInt(json["specularColor"]) { specularColor.setHex(value) }
        if let uuid = materialJSONString(json["specularColorMap"]) { specularColorMap = textures[uuid] }
        return self
    }
}
