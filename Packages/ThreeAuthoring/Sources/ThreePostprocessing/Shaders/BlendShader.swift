import CoreGraphics
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures

/// Mixes two textures using a ratio and opacity.
///
/// ```js
/// const pass = new ShaderPass( BlendShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .blend)
/// ```
public struct BlendShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse1`, `tDiffuse2`, `mixRatio`, and `opacity`.
    nonisolated(unsafe) public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default vertex shader source.
    public static let defaultVertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        uniform float opacity;
        uniform float mixRatio;
        uniform sampler2D tDiffuse1;
        uniform sampler2D tDiffuse2;
        varying vec2 vUv;
        void main() {
            vec4 texel1 = texture2D(tDiffuse1, vUv);
            vec4 texel2 = texture2D(tDiffuse2, vUv);
            gl_FragColor = opacity * mix(texel1, texel2, mixRatio);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "BlendShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = BlendShader.defaultVertexShader,
        fragmentShader: String = BlendShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse1": Uniform(Texture()),
                "tDiffuse2": Uniform(Texture()),
                "mixRatio": Uniform(Float(0.5)),
                "opacity": Uniform(Float(1)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            defines: [:],
        )
    }
}

extension ShaderPass.Shader {
    /// The blend shader definition with fresh uniform values.
    public static var blend: ShaderPass.Shader {
        BlendShader().shader
    }
}
