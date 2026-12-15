import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeCore

@MainActor
@Suite("Uniform")
struct UniformTests {
    @Test("Instancing")
    func instancing() {
        var a = Uniform(5)
        #expect(a.value as? Int == 5)

        let b = Vector3(x, y, z)
        a = Uniform(b)
        #expect((a.value as? Vector3)?.equals(b) == true)
    }

    @Test("clone")
    func clone() {
        var a = Uniform(23)
        var b = a.clone()
        #expect(b.value as? Int == a.value as? Int)

        a = Uniform(Vector3(1, 2, 3))
        b = a.clone()
        let original = a.value as? Vector3
        let copied = b.value as? Vector3
        #expect(copied?.equals(original ?? Vector3()) == true)
    }

    @Test("Concurrent access is synchronized")
    func concurrentAccess() async {
        let uniform = Uniform(0)
        nonisolated(unsafe) let shared = uniform
        let total = 8000
        let monotonic = await withTaskGroup(of: Bool.self) { group in
            group.addTask {
                for value in 1...total {
                    shared.set(value)
                }
                return true
            }
            for _ in 0..<4 {
                group.addTask {
                    var last = -1
                    for _ in 0..<1000 {
                        guard let value = shared.get(Int.self), value >= last else {
                            return false
                        }
                        last = value
                    }
                    return true
                }
            }
            var result = true
            for await value in group {
                result = result && value
            }
            return result
        }
        #expect(monotonic)
        #expect(uniform.get(Int.self) == total)
    }
}
