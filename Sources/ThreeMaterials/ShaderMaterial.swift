import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material for custom GLSL shaders with built-in engine integration.
///
/// ```js
/// const material = new THREE.ShaderMaterial();
/// ```
///
/// ```swift
/// let material = ShaderMaterial()
/// ```
@MainActor
@ThreeFlag("isShaderMaterial")
open class ShaderMaterial: Material {
    /// Optional WebGL 2 extensions enabled for the material.
    ///
    /// ```js
    /// material.extensions.clipCullDistance = true;
    /// ```
    ///
    /// ```swift
    /// material.extensions.clipCullDistance = true
    /// ```
    public struct Extensions: Sendable, Equatable {
        /// Enables vertex shader clipping.
        public var clipCullDistance: Bool

        /// Enables vertex shader multi-draw.
        public var multiDraw: Bool

        /// Creates an extensions configuration.
        public init(clipCullDistance: Bool = false, multiDraw: Bool = false) {
            self.clipCullDistance = clipCullDistance
            self.multiDraw = multiDraw
        }
    }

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
        /// The uniforms parameter.
        public var uniforms: [String: Uniform]
        /// The uniformsGroups parameter.
        public var uniformsGroups: [UniformsGroup]
        /// The vertexShader parameter.
        public var vertexShader: String
        /// The fragmentShader parameter.
        public var fragmentShader: String
        /// The linewidth parameter.
        public var linewidth: Float
        /// The wireframe parameter.
        public var wireframe: Bool
        /// The wireframeLinewidth parameter.
        public var wireframeLinewidth: Float
        /// The fog parameter.
        public var fog: Bool
        /// The lights parameter.
        public var lights: Bool
        /// The clipping parameter.
        public var clipping: Bool
        /// The extensions parameter.
        public var extensions: Extensions
        /// The defaultAttributeValues parameter.
        public var defaultAttributeValues: [String: [Float]]
        /// The index0AttributeName parameter.
        public var index0AttributeName: String?
        /// The uniformsNeedUpdate parameter.
        public var uniformsNeedUpdate: Bool
        /// The glslVersion parameter.
        public var glslVersion: GLSLVersion?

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
            forceSinglePass: Bool = true,
            allowOverride: Bool = true,
            visible: Bool = true,
            toneMapped: Bool = true,
            userData: [String: Any] = [:],
            defines: [String: String] = [:],
            uniforms: [String: Uniform] = [:],
            uniformsGroups: [UniformsGroup] = [],
            vertexShader: String = "\nvoid main() {\n\tgl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );\n}\n",
            fragmentShader: String = "\nvoid main() {\n\tgl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );\n}\n",
            linewidth: Float = 1,
            wireframe: Bool = false,
            wireframeLinewidth: Float = 1,
            fog: Bool = false,
            lights: Bool = false,
            clipping: Bool = false,
            extensions: Extensions = Extensions(),
            defaultAttributeValues: [String: [Float]] = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]],
            index0AttributeName: String? = nil,
            uniformsNeedUpdate: Bool = false,
            glslVersion: GLSLVersion? = nil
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
            self.uniforms = uniforms
            self.uniformsGroups = uniformsGroups
            self.vertexShader = vertexShader
            self.fragmentShader = fragmentShader
            self.linewidth = linewidth
            self.wireframe = wireframe
            self.wireframeLinewidth = wireframeLinewidth
            self.fog = fog
            self.lights = lights
            self.clipping = clipping
            self.extensions = extensions
            self.defaultAttributeValues = defaultAttributeValues
            self.index0AttributeName = index0AttributeName
            self.uniformsNeedUpdate = uniformsNeedUpdate
            self.glslVersion = glslVersion
        }
    }

    /// The shader uniforms.
    public var uniforms: [String: Uniform] = [:]

    /// The uniform groups processed by the shader.
    public var uniformsGroups: [UniformsGroup] = []

    /// The vertex shader source.
    public var vertexShader: String = DefaultShaderSources.vertex

    /// The fragment shader source.
    public var fragmentShader: String = DefaultShaderSources.fragment

    /// The line thickness.
    public var linewidth: Float = 1

    /// Whether the geometry is rendered as a wireframe.
    public var wireframe: Bool = false

    /// The wireframe line thickness.
    public var wireframeLinewidth: Float = 1

    /// Whether the material is affected by fog.
    public var fog: Bool = false

    /// Whether the shader uses built-in lighting uniforms.
    public var lights: Bool = false

    /// Whether the shader uses clipping planes.
    public var clipping: Bool = false

    /// The shader extensions enabled for the material.
    public var extensions: Extensions = Extensions()

    /// Default attribute values used when a geometry lacks an attribute.
    public var defaultAttributeValues: [String: [Float]] = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]

    /// The generic attribute location bound to index zero.
    public var index0AttributeName: String? = nil

    /// Whether uniforms are updated before the next render.
    public var uniformsNeedUpdate: Bool = false

    /// The GLSL version of the shader source.
    public var glslVersion: GLSLVersion? = nil

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "ShaderMaterial"
        forceSinglePass = true
        uniforms = [:]
        uniformsGroups = []
        vertexShader = DefaultShaderSources.vertex
        fragmentShader = DefaultShaderSources.fragment
        linewidth = 1
        wireframe = false
        wireframeLinewidth = 1
        fog = false
        lights = false
        clipping = false
        extensions = Extensions()
        defaultAttributeValues = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]
        index0AttributeName = nil
        uniformsNeedUpdate = false
        glslVersion = nil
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
        uniforms = parameters.uniforms
        uniformsGroups = parameters.uniformsGroups
        vertexShader = parameters.vertexShader
        fragmentShader = parameters.fragmentShader
        linewidth = parameters.linewidth
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
        fog = parameters.fog
        lights = parameters.lights
        clipping = parameters.clipping
        extensions = parameters.extensions
        defaultAttributeValues = parameters.defaultAttributeValues
        index0AttributeName = parameters.index0AttributeName
        uniformsNeedUpdate = parameters.uniformsNeedUpdate
        glslVersion = parameters.glslVersion
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? ShaderMaterial else { return self }
        fragmentShader = source.fragmentShader
        vertexShader = source.vertexShader
        uniforms = Self.cloneUniforms(source.uniforms)
        uniformsGroups = source.uniformsGroups.map { $0.clone() }
        defines = source.defines
        wireframe = source.wireframe
        wireframeLinewidth = source.wireframeLinewidth
        linewidth = source.linewidth
        fog = source.fog
        lights = source.lights
        clipping = source.clipping
        extensions = source.extensions
        glslVersion = source.glslVersion
        defaultAttributeValues = source.defaultAttributeValues
        index0AttributeName = source.index0AttributeName
        uniformsNeedUpdate = source.uniformsNeedUpdate
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["glslVersion"] = glslVersion?.rawValue ?? NSNull()
        var serializedUniforms: [String: Any] = [:]
        for (name, uniform) in uniforms {
            let value = uniform.value
            if let texture = value as? Texture {
                serializedUniforms[name] = [
                    "type": "t",
                    "value": MaterialSerialization.textureUUID(texture, meta: &meta),
                ]
            } else if let color = value as? Color {
                serializedUniforms[name] = ["type": "c", "value": color.getHex()]
            } else if let vector = value as? Vector2 {
                serializedUniforms[name] = ["type": "v2", "value": vector.toArray()]
            } else if let vector = value as? Vector3 {
                serializedUniforms[name] = ["type": "v3", "value": vector.toArray()]
            } else if let vector = value as? Vector4 {
                serializedUniforms[name] = ["type": "v4", "value": vector.toArray()]
            } else if let matrix = value as? Matrix3 {
                serializedUniforms[name] = ["type": "m3", "value": matrix.toArray()]
            } else if let matrix = value as? Matrix4 {
                serializedUniforms[name] = ["type": "m4", "value": matrix.toArray()]
            } else {
                serializedUniforms[name] = ["value": value]
            }
        }
        data["uniforms"] = serializedUniforms
        if !defines.isEmpty {
            data["defines"] = defines
        }
        data["vertexShader"] = vertexShader
        data["fragmentShader"] = fragmentShader
        data["lights"] = lights
        data["clipping"] = clipping
        data["wireframe"] = wireframe
        data["wireframeLinewidth"] = wireframeLinewidth
        data["linewidth"] = linewidth
        data["fog"] = fog
        var enabledExtensions: [String: Bool] = [:]
        if extensions.clipCullDistance {
            enabledExtensions["clipCullDistance"] = true
        }
        if extensions.multiDraw {
            enabledExtensions["multiDraw"] = true
        }
        if !enabledExtensions.isEmpty {
            data["extensions"] = enabledExtensions
        }
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let serializedUniforms = json["uniforms"] as? [String: Any] {
            var restored: [String: Uniform] = [:]
            for (name, rawUniform) in serializedUniforms {
                guard let uniform = rawUniform as? [String: Any] else { continue }
                let type = materialJSONString(uniform["type"]) ?? ""
                let rawValue = uniform["value"]
                switch type {
                case "t":
                    if let uuid = materialJSONString(rawValue), let texture = textures[uuid] {
                        restored[name] = Uniform(texture)
                    } else {
                        restored[name] = Uniform(NSNull())
                    }
                case "c":
                    restored[name] = Uniform(Color(materialJSONInt(rawValue) ?? 0))
                case "v2":
                    var vector = Vector2()
                    if let values = materialJSONFloats(rawValue) { vector.fromArray(values) }
                    restored[name] = Uniform(vector)
                case "v3":
                    var vector = Vector3()
                    if let values = materialJSONFloats(rawValue) { vector.fromArray(values) }
                    restored[name] = Uniform(vector)
                case "v4":
                    var vector = Vector4()
                    if let values = materialJSONFloats(rawValue) { vector.fromArray(values) }
                    restored[name] = Uniform(vector)
                case "m3":
                    var matrix = Matrix3()
                    if let values = materialJSONFloats(rawValue) { matrix.fromArray(values) }
                    restored[name] = Uniform(matrix)
                case "m4":
                    var matrix = Matrix4()
                    if let values = materialJSONFloats(rawValue) { matrix.fromArray(values) }
                    restored[name] = Uniform(matrix)
                default:
                    restored[name] = Uniform(rawValue ?? NSNull())
                }
            }
            uniforms = restored
        }
        if let value = json["defines"] as? [String: String] { defines = value }
        if let value = materialJSONString(json["vertexShader"]) { vertexShader = value }
        if let value = materialJSONString(json["fragmentShader"]) { fragmentShader = value }
        if let value = materialJSONString(json["glslVersion"]), let value = GLSLVersion(rawValue: value) { glslVersion = value }
        if let extensions = json["extensions"] as? [String: Any] {
            if let value = materialJSONBool(extensions["clipCullDistance"]) { self.extensions.clipCullDistance = value }
            if let value = materialJSONBool(extensions["multiDraw"]) { self.extensions.multiDraw = value }
        }
        if let value = materialJSONBool(json["lights"]) { lights = value }
        if let value = materialJSONBool(json["clipping"]) { clipping = value }
        if let value = materialJSONBool(json["wireframe"]) { wireframe = value }
        if let value = materialJSONFloat(json["wireframeLinewidth"]) { wireframeLinewidth = value }
        if let value = materialJSONFloat(json["linewidth"]) { linewidth = value }
        if let value = materialJSONBool(json["fog"]) { fog = value }
        return self
    }

    private static func cloneUniforms(_ source: [String: Uniform]) -> [String: Uniform] {
        var cloned: [String: Uniform] = [:]
        for (name, uniform) in source {
            if let texture = uniform.value as? Texture {
                if texture.isRenderTargetTexture {
                    cloned[name] = Uniform(NSNull())
                } else {
                    cloned[name] = Uniform(texture.clone())
                }
            } else {
                cloned[name] = uniform.clone()
            }
        }
        return cloned
    }
}
