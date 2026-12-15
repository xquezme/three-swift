import Testing
import ThreeShaderTranspiler

@Suite("Parallel transpilation")
struct ParallelTranspilationTests {
    @Test("Transpiles independent shaders in parallel")
    func parallelTranspile() async throws {
        let sources = (0..<8).map { index in
            """
            void main() {
                float value = \(Float(index));
                gl_FragColor = vec4(value, 0.0, 0.0, 1.0);
            }
            """
        }

        let outputs = try await withThrowingTaskGroup(of: String.self) { group in
            for source in sources {
                group.addTask {
                    try Transpiler().parse(source)
                }
            }
            var results: [String] = []
            for try await output in group {
                results.append(output)
            }
            return results
        }

        #expect(outputs.count == sources.count)
        #expect(outputs.allSatisfy { $0.contains("fragment_main") })
    }
}
