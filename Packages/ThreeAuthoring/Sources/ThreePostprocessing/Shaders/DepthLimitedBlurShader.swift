import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures

/// A depth-aware separable blur shader for SSAO-style effects.
///
/// ```js
/// const pass = new ShaderPass( DepthLimitedBlurShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .depthLimitedBlur)
/// ```
public struct DepthLimitedBlurShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `size`, `sampleUvOffsets`, `sampleWeights`, `tDepth`, `cameraNear`, `cameraFar`, and `depthCutoff`.
    nonisolated(unsafe) public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// Preprocessor definitions passed to the shader material.
    public var defines: [String: String]

    /// The default vertex shader source.
    public static let defaultVertexShader = """
        #include <common>
        uniform vec2 size;
        varying vec2 vUv;
        varying vec2 vInvSize;
        void main() {
            vUv = uv;
            vInvSize = 1.0 / size;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        #include <common>
        #include <packing>
        uniform sampler2D tDiffuse;
        uniform sampler2D tDepth;
        uniform float cameraNear;
        uniform float cameraFar;
        uniform float depthCutoff;
        uniform vec2 sampleUvOffsets[KERNEL_RADIUS + 1];
        uniform float sampleWeights[KERNEL_RADIUS + 1];
        varying vec2 vUv;
        varying vec2 vInvSize;
        float getDepth(const in vec2 screenPosition) {
        #if DEPTH_PACKING == 1
            return unpackRGBAToDepth(texture2D(tDepth, screenPosition));
        #else
            return texture2D(tDepth, screenPosition).x;
        #endif
        }
        float getViewZ(const in float depth) {
        #if PERSPECTIVE_CAMERA == 1
            return perspectiveDepthToViewZ(depth, cameraNear, cameraFar);
        #else
            return orthographicDepthToViewZ(depth, cameraNear, cameraFar);
        #endif
        }
        void main() {
            float depth = getDepth(vUv);
            if (depth >= (1.0 - EPSILON)) {
                discard;
            }
            float centerViewZ = -getViewZ(depth);
            bool rBreak = false, lBreak = false;
            float weightSum = sampleWeights[0];
            vec4 diffuseSum = texture2D(tDiffuse, vUv) * weightSum;
            for (int i = 1; i <= KERNEL_RADIUS; i++) {
                float sampleWeight = sampleWeights[i];
                vec2 sampleUvOffset = sampleUvOffsets[i] * vInvSize;
                vec2 sampleUv = vUv + sampleUvOffset;
                float viewZ = -getViewZ(getDepth(sampleUv));
                if (abs(viewZ - centerViewZ) > depthCutoff) rBreak = true;
                if (!rBreak) {
                    diffuseSum += texture2D(tDiffuse, sampleUv) * sampleWeight;
                    weightSum += sampleWeight;
                }
                sampleUv = vUv - sampleUvOffset;
                viewZ = -getViewZ(getDepth(sampleUv));
                if (abs(viewZ - centerViewZ) > depthCutoff) lBreak = true;
                if (!lBreak) {
                    diffuseSum += texture2D(tDiffuse, sampleUv) * sampleWeight;
                    weightSum += sampleWeight;
                }
            }
            gl_FragColor = diffuseSum / weightSum;
        }
        """

    /// The default preprocessor definitions.
    public static let defaultDefines = [
        "KERNEL_RADIUS": "4",
        "DEPTH_PACKING": "1",
        "PERSPECTIVE_CAMERA": "1",
    ]

    /// Creates the shader definition.
    public init(
        name: String = "DepthLimitedBlurShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = DepthLimitedBlurShader.defaultVertexShader,
        fragmentShader: String = DepthLimitedBlurShader.defaultFragmentShader,
        defines: [String: String] = DepthLimitedBlurShader.defaultDefines,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "size": Uniform(Vector2(512, 512)),
                "sampleUvOffsets": Uniform([Vector2(0, 0)]),
                "sampleWeights": Uniform([Float(1)]),
                "tDepth": Uniform(Texture()),
                "cameraNear": Uniform(Float(10)),
                "cameraFar": Uniform(Float(1000)),
                "depthCutoff": Uniform(Float(10)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
        self.defines = defines
    }

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            defines: defines,
        )
    }
}

/// Sampling helpers for kernel-based post-processing shaders.
///
/// ```js
/// const weights = BlurShaderUtils.createSampleWeights( 4, 1.0 );
/// ```
///
/// ```swift
/// let weights = BlurShaderUtils.createSampleWeights(4, 1.0)
/// ```
public enum BlurShaderUtils: Sendable {
    /// Creates normalized Gaussian sample weights for a kernel radius.
    public static func createSampleWeights(_ kernelRadius: Int, _ stdDev: Float) -> [Float] {
        (0...kernelRadius).map { gaussian(Float($0), stdDev) }
    }

    /// Creates sample offsets along a UV increment.
    public static func createSampleOffsets(_ kernelRadius: Int, _ uvIncrement: Vector2) -> [Vector2] {
        (0...kernelRadius).map { index in
            var offset = uvIncrement.clone()
            offset.multiplyScalar(Float(index))
            return offset
        }
    }

    /// Updates a shader definition's kernel radius, offsets, and weights.
    public static func configure(
        _ shader: inout ShaderPass.Shader,
        _ kernelRadius: Int,
        _ stdDev: Float,
        _ uvIncrement: Vector2,
    ) {
        shader.defines["KERNEL_RADIUS"] = String(kernelRadius)
        shader.uniforms["sampleUvOffsets"]?.value = createSampleOffsets(kernelRadius, uvIncrement)
        shader.uniforms["sampleWeights"]?.value = createSampleWeights(kernelRadius, stdDev)
    }

    private static func gaussian(_ x: Float, _ stdDev: Float) -> Float {
        Foundation.exp(-(x * x) / (2 * stdDev * stdDev)) / (Foundation.sqrt(2 * Float.pi) * stdDev)
    }
}

extension ShaderPass.Shader {
    /// The depth-limited blur shader definition with fresh uniform values.
    public static var depthLimitedBlur: ShaderPass.Shader {
        DepthLimitedBlurShader().shader
    }
}
