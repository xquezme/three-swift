import ThreeMacros

/// The pipeline stage of a GLSL shader.
public enum ShaderStage: Equatable, Sendable {
    /// The vertex shader stage.
    case vertex
    /// The fragment shader stage.
    case fragment
    /// The compute shader stage.
    case compute
}

/// The local workgroup size declared by a compute shader.
@ThreeMemberwiseInit
public struct ShaderWorkgroupSize: Equatable, Sendable {
    /// The number of workgroup invocations in x.
    @ThreeInit(default: 1)
    public let x: Int
    /// The number of workgroup invocations in y.
    @ThreeInit(default: 1)
    public let y: Int
    /// The number of workgroup invocations in z.
    @ThreeInit(default: 1)
    public let z: Int
}

/// A storage buffer block declared by a shader.
@ThreeMemberwiseInit
public struct ShaderStorageBuffer: Equatable, Sendable {
    /// The instance name of the storage buffer.
    public let name: String
    /// The Metal buffer binding index.
    public let binding: Int
}

/// The GLSL value types supported in shader interface declarations.
public enum ShaderValueType: String, Equatable, Sendable {
    /// A single-precision floating-point scalar.
    case float
    /// A signed integer scalar.
    case int
    /// An unsigned integer scalar.
    case uint
    /// A boolean scalar.
    case bool
    /// A two-component floating-point vector.
    case vec2
    /// A three-component floating-point vector.
    case vec3
    /// A four-component floating-point vector.
    case vec4
    /// A two-component signed integer vector.
    case ivec2
    /// A three-component signed integer vector.
    case ivec3
    /// A four-component signed integer vector.
    case ivec4
    /// A two-component unsigned integer vector.
    case uvec2
    /// A three-component unsigned integer vector.
    case uvec3
    /// A four-component unsigned integer vector.
    case uvec4
    /// A two-component boolean vector.
    case bvec2
    /// A three-component boolean vector.
    case bvec3
    /// A four-component boolean vector.
    case bvec4
    /// A two-by-two floating-point matrix.
    case mat2
    /// A two-column, three-row floating-point matrix.
    case mat2x3
    /// A two-column, four-row floating-point matrix.
    case mat2x4
    /// A three-column, two-row floating-point matrix.
    case mat3x2
    /// A three-by-three floating-point matrix.
    case mat3
    /// A three-column, four-row floating-point matrix.
    case mat3x4
    /// A four-column, two-row floating-point matrix.
    case mat4x2
    /// A four-column, three-row floating-point matrix.
    case mat4x3
    /// A four-by-four floating-point matrix.
    case mat4
    /// A one-dimensional texture sampler.
    case sampler1D
    /// A two-dimensional texture sampler.
    case sampler2D
    /// A cube-map texture sampler.
    case samplerCube
    /// A three-dimensional texture sampler.
    case sampler3D
    /// A two-dimensional array texture sampler.
    case sampler2DArray
    /// A one-dimensional shadow sampler.
    case sampler1DShadow
    /// A two-dimensional shadow sampler.
    case sampler2DShadow
    /// A cube-map shadow sampler.
    case samplerCubeShadow
    /// A two-dimensional array shadow sampler.
    case sampler2DArrayShadow
    /// A multisampled two-dimensional texture sampler.
    case sampler2DMS
    /// A multisampled two-dimensional array texture sampler.
    case sampler2DMSArray
    /// A signed integer two-dimensional texture sampler.
    case isampler2D
    /// A signed integer three-dimensional texture sampler.
    case isampler3D
    /// A signed integer cube-map texture sampler.
    case isamplerCube
    /// A signed integer two-dimensional array texture sampler.
    case isampler2DArray
    /// A signed integer multisampled two-dimensional texture sampler.
    case isampler2DMS
    /// A signed integer multisampled array texture sampler.
    case isampler2DMSArray
    /// An unsigned integer two-dimensional texture sampler.
    case usampler2D
    /// An unsigned integer three-dimensional texture sampler.
    case usampler3D
    /// An unsigned integer cube-map texture sampler.
    case usamplerCube
    /// An unsigned integer two-dimensional array texture sampler.
    case usampler2DArray
    /// An unsigned integer multisampled two-dimensional texture sampler.
    case usampler2DMS
    /// An unsigned integer multisampled array texture sampler.
    case usampler2DMSArray
    /// A two-dimensional image.
    case image2D
    /// A three-dimensional image.
    case image3D
    /// A cube-map image.
    case imageCube
    /// A two-dimensional array image.
    case image2DArray
    /// A signed integer two-dimensional image.
    case iimage2D
    /// A signed integer three-dimensional image.
    case iimage3D
    /// A signed integer cube-map image.
    case iimageCube
    /// A signed integer two-dimensional array image.
    case iimage2DArray
    /// An unsigned integer two-dimensional image.
    case uimage2D
    /// An unsigned integer three-dimensional image.
    case uimage3D
    /// An unsigned integer cube-map image.
    case uimageCube
    /// An unsigned integer two-dimensional array image.
    case uimage2DArray

    /// Whether this type is a texture sampler excluded from uniform buffers.
    public var isSampler: Bool {
        ShaderType(rawValue: rawValue)?.isSampler ?? false
    }

    /// Whether this type is a texture image excluded from uniform buffers.
    public var isImage: Bool {
        ShaderType(rawValue: rawValue)?.isImage ?? false
    }

    /// Whether this type is an opaque resource excluded from uniform buffers.
    public var isOpaque: Bool {
        isSampler || isImage
    }
}

extension ShaderValueType {
    var mslName: String {
        ShaderType(rawValue: rawValue)?.mslName ?? rawValue
    }

    var expressionType: ShaderType? {
        guard let type = ShaderType(rawValue: rawValue), !type.isOpaque else { return nil }
        return type
    }

    init?(type: ShaderType) {
        if case .array(let element, _) = type {
            self.init(type: element)
            return
        }
        switch type {
        case .void, .structType, .array:
            return nil
        default:
            self.init(rawValue: type.rawValue)
        }
    }
}

/// A uniform declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderUniform: Equatable, Sendable {
    /// The GLSL identifier of the uniform.
    public let name: String
    /// The GLSL type of the uniform.
    public let type: ShaderValueType
    /// The array length of the uniform declaration, or `1` for non-array uniforms.
    @ThreeInit(default: 1)
    public let arrayCount: Int
}

/// A vertex attribute declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderAttribute: Equatable, Sendable {
    /// The GLSL identifier of the attribute.
    public let name: String
    /// The GLSL type of the attribute.
    public let type: ShaderValueType
    /// The array length of the attribute declaration, or `1` for non-array attributes.
    @ThreeInit(default: 1)
    public let arrayCount: Int
}

/// The interpolation mode of a varying.
@ThreeCaseNames
public enum ShaderInterpolation: String, CaseIterable, Sendable {
    /// Perspective-correct interpolation.
    case smooth
    /// No interpolation; the provoking vertex value is used.
    case flat
    /// Perspective-correct interpolation with centroid sampling.
    case centroid
}

/// A varying declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderVarying: Equatable, Sendable {
    /// The GLSL identifier of the varying.
    public let name: String
    /// The GLSL type of the varying.
    public let type: ShaderValueType
    /// The array length of the varying declaration, or `1` for non-array varyings.
    @ThreeInit(default: 1)
    public let arrayCount: Int
    /// The interpolation mode of the varying.
    @ThreeInit(default: ShaderInterpolation.smooth)
    public let interpolation: ShaderInterpolation
    /// Whether the varying is declared `invariant`.
    @ThreeInit(default: false)
    public let isInvariant: Bool
}

/// A sampler declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderSampler: Equatable, Sendable {
    /// The GLSL identifier of the sampler.
    public let name: String
}

/// A texture image declared at the top of a GLSL shader.
@ThreeMemberwiseInit
public struct ShaderImage: Equatable, Sendable {
    /// The GLSL identifier of the image.
    public let name: String
}

/// The result of translating a GLSL shader into Metal Shading Language.
public struct TranspiledShader: Equatable, Sendable {
    /// The generated Metal Shading Language source.
    public let msl: String
    /// The uniforms declared by the shader, in source order.
    public let uniforms: [ShaderUniform]
    /// The vertex attributes declared by the shader, in source order.
    public let attributes: [ShaderAttribute]
    /// The varyings declared by the shader, in source order.
    public let varyings: [ShaderVarying]
    /// The sampler uniforms declared by the shader, in source order.
    public let samplers: [ShaderSampler]
    /// The image uniforms declared by the shader, in source order.
    public let images: [ShaderImage]
    /// The local workgroup size for compute shaders.
    public let workgroupSize: ShaderWorkgroupSize?
    /// The storage buffer blocks declared by the shader, in source order.
    public let storageBuffers: [ShaderStorageBuffer]
    /// The name of the generated Metal entry point.
    public let functionName: String

    /// Creates the result of translating a shader.
    ///
    /// - Parameters:
    ///   - msl: The generated Metal Shading Language source.
    ///   - uniforms: The uniforms declared by the shader.
    ///   - attributes: The vertex attributes declared by the shader.
    ///   - varyings: The varyings declared by the shader.
    ///   - functionName: The name of the generated Metal entry point.
    ///   - samplers: The sampler uniforms declared by the shader.
    ///   - images: The image uniforms declared by the shader.
    public init(
        msl: String,
        uniforms: [ShaderUniform],
        attributes: [ShaderAttribute],
        varyings: [ShaderVarying],
        functionName: String,
        samplers: [ShaderSampler] = [],
        images: [ShaderImage] = [],
        workgroupSize: ShaderWorkgroupSize? = nil,
        storageBuffers: [ShaderStorageBuffer] = [],
    ) {
        self.msl = msl
        self.uniforms = uniforms
        self.attributes = attributes
        self.varyings = varyings
        self.samplers = samplers
        self.images = images
        self.workgroupSize = workgroupSize
        self.storageBuffers = storageBuffers
        self.functionName = functionName
    }
}
