/// The GLSL version of a shader material.
///
/// ```js
/// material.glslVersion = THREE.GLSL3;
/// ```
///
/// ```swift
/// material.glslVersion = GLSL3
/// ```
public enum GLSLVersion: String, Sendable, Hashable, ExpressibleByStringLiteral {
    case glsl1 = "100"
    case glsl3 = "300 es"

    /// Creates a value from a string literal.
    public init(stringLiteral value: String) {
        switch value {
        case "100": self = .glsl1
        case "300 es": self = .glsl3
        default: preconditionFailure("Unknown GLSL version: \(value)")
        }
    }
}

/// GLSL ES 1.00.
public let GLSL1: GLSLVersion = .glsl1

/// GLSL ES 3.00.
public let GLSL3: GLSLVersion = .glsl3
