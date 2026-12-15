import Foundation
import Metal
import ThreeMaterials
import ThreeShaderTranspiler

struct PreparedShaderSource: Equatable, Sendable {
    let source: String
    let removedLineCount: Int
}

enum GLSLSourcePrep {
    private static let uniformDeclarations: [(name: String, declaration: String)] = [
        ("modelMatrix", "uniform mat4 modelMatrix;"),
        ("modelViewMatrix", "uniform mat4 modelViewMatrix;"),
        ("projectionMatrix", "uniform mat4 projectionMatrix;"),
        ("viewMatrix", "uniform mat4 viewMatrix;"),
        ("normalMatrix", "uniform mat3 normalMatrix;"),
        ("cameraPosition", "uniform vec3 cameraPosition;"),
        ("isOrthographic", "uniform bool isOrthographic;"),
    ]

    private static let vertexAttributeDeclarations: [(name: String, declaration: String)] = [
        ("position", "attribute vec3 position;"),
        ("normal", "attribute vec3 normal;"),
        ("uv", "attribute vec2 uv;"),
    ]

    private static let declarationPattern = #"\b(?:uniform|attribute|varying)\s+(?:bool|float|int|vec2|vec3|vec4|mat3|mat4|sampler2D)\s+([A-Za-z_][A-Za-z0-9_]*)"#

    static func prepare(source: String, stage: ShaderStage, isRaw: Bool) -> PreparedShaderSource {
        guard !isRaw else {
            return PreparedShaderSource(source: source, removedLineCount: 0)
        }
        let declared = declaredIdentifiers(in: source)
        var declarations: [String] = []
        for entry in uniformDeclarations where !declared.contains(entry.name) {
            declarations.append(entry.declaration)
        }
        if stage == .vertex {
            for entry in vertexAttributeDeclarations where !declared.contains(entry.name) {
                declarations.append(entry.declaration)
            }
        }
        guard !declarations.isEmpty else {
            return PreparedShaderSource(source: source, removedLineCount: 0)
        }
        let prefix = declarations.joined(separator: "\n") + "\n"
        return PreparedShaderSource(source: prefix + source, removedLineCount: declarations.count)
    }

    private static func declaredIdentifiers(in source: String) -> Set<String> {
        let cleaned = strippingComments(source)
        guard let regex = try? NSRegularExpression(pattern: declarationPattern) else { return [] }
        let nsSource = cleaned as NSString
        var names: Set<String> = []
        for match in regex.matches(in: cleaned, range: NSRange(location: 0, length: nsSource.length)) {
            guard match.numberOfRanges > 1 else { continue }
            names.insert(nsSource.substring(with: match.range(at: 1)))
        }
        return names
    }

    private static func strippingComments(_ source: String) -> String {
        let scalars = Array(source.unicodeScalars)
        var result = String.UnicodeScalarView()
        var index = 0
        var inLineComment = false
        var inBlockComment = false
        while index < scalars.count {
            let scalar = scalars[index]
            if inLineComment {
                if scalar == "\n" {
                    inLineComment = false
                    result.append(scalar)
                }
                index += 1
                continue
            }
            if inBlockComment {
                if scalar == "*", index + 1 < scalars.count, scalars[index + 1] == "/" {
                    inBlockComment = false
                    result.append(" ")
                    index += 2
                } else {
                    if scalar == "\n" {
                        result.append(scalar)
                    }
                    index += 1
                }
                continue
            }
            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "/" {
                inLineComment = true
                index += 2
                continue
            }
            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "*" {
                inBlockComment = true
                index += 2
                continue
            }
            result.append(scalar)
            index += 1
        }
        return String(result)
    }
}

enum ShaderMaterialDiagnostics {
    @MainActor
    static func label(for material: ShaderMaterial) -> String {
        let name = material.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? material.type : "\(name) (\(material.type))"
    }

    static func transpilerError(
        _ error: ShaderTranspilerError,
        stage: ShaderStage,
        removedLineCount: Int,
        label: String
    ) -> MetalRenderError {
        let line = error.line > removedLineCount ? error.line - removedLineCount : error.line
        var lines = [
            "material: \(label)",
            "stage: \(stageName(stage))",
            "line: \(line), column: \(error.column)",
        ]
        lines.append("message: \(error.message)")
        return .shaderCompilation(lines.joined(separator: "\n"))
    }

    static func error(label: String, stage: ShaderStage? = nil, message: String) -> MetalRenderError {
        var lines = ["material: \(label)"]
        if let stage {
            lines.append("stage: \(stageName(stage))")
        }
        lines.append("message: \(message)")
        return .shaderCompilation(lines.joined(separator: "\n"))
    }

    private static func stageName(_ stage: ShaderStage) -> String {
        stage == .vertex ? "vertex" : "fragment"
    }
}

enum ShaderVertexDescriptorBuilder {
    private struct Mapping {
        let offset: Int
        let format: MTLVertexFormat
        let type: ShaderValueType
    }

    private static let mappings: [String: Mapping] = [
        "position": Mapping(offset: 0, format: .float3, type: .vec3),
        "uv": Mapping(offset: 12, format: .float2, type: .vec2),
        "normal": Mapping(offset: 20, format: .float3, type: .vec3),
    ]

    @MainActor
    static func make(attributes: [ShaderAttribute], label: String) throws -> MTLVertexDescriptor {
        let descriptor = MTLVertexDescriptor()
        for (index, attribute) in attributes.enumerated() {
            guard let mapping = mappings[attribute.name] else {
                throw ShaderMaterialDiagnostics.error(
                    label: label,
                    message: "vertex attribute '\(attribute.name)' is not supported; ShaderMaterial supports position, normal, and uv"
                )
            }
            guard attribute.type == mapping.type else {
                throw ShaderMaterialDiagnostics.error(
                    label: label,
                    message: "vertex attribute '\(attribute.name)' must be declared as \(mapping.type.rawValue), found \(attribute.type.rawValue)"
                )
            }
            descriptor.attributes[index].format = mapping.format
            descriptor.attributes[index].offset = mapping.offset
            descriptor.attributes[index].bufferIndex = 1
        }
        descriptor.layouts[1].stride = GeometryUploader.vertexStride
        descriptor.layouts[1].stepFunction = .perVertex
        descriptor.layouts[1].stepRate = 1
        return descriptor
    }
}

enum ShaderMaterialMSL {
    static func combinedSource(vertex: TranspiledShader, fragment: TranspiledShader) -> String {
        stageScoped(vertex.msl, prefix: "ThreeVertex") + "\n" + stageScoped(fragment.msl, prefix: "ThreeFragment")
    }

    private static func stageScoped(_ msl: String, prefix: String) -> String {
        msl
            .replacingOccurrences(of: "ThreeUniforms", with: "\(prefix)Uniforms")
            .replacingOccurrences(of: "ThreeVaryings", with: "\(prefix)Varyings")
    }
}
