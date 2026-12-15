import CoreGraphics
import Foundation
import Synchronization
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeCore

@MainActor
@Suite("Core API compatibility")
struct CoreAPICompatibilityTests {
    @Test("Render target types cover 2D, 3D, and array targets")
    func renderTargets() {
        let target = RenderTarget(64, 32)
        #expect(target.width == 64)
        #expect(target.height == 32)

        let target3D = RenderTarget3D(16, 16, 8)
        #expect(target3D.depth == 8)
        #expect(target3D.texture.isData3DTexture)

        let optionsTarget = RenderTarget3D(1, 1, 1, .init(magFilter: NearestFilter))
        #expect(optionsTarget.width == 1)
        #expect(optionsTarget.height == 1)
        #expect(optionsTarget.depth == 1)
        #expect(optionsTarget.texture.magFilter == NearestFilter)
        #expect(optionsTarget.texture.isData3DTexture)

        let arrayTarget = ArrayRenderTarget(32, 16, 4)
        #expect(arrayTarget.isArrayRenderTarget)
        #expect(arrayTarget.depth == 4)
        #expect(arrayTarget.texture.isArrayTexture)
        #expect(arrayTarget.texture.image.depth == 4)
        let cloned = arrayTarget.clone()
        #expect(cloned.depth == 4)
        #expect(cloned.texture.isArrayTexture)
        let arrayOptionsTarget = ArrayRenderTarget(1, 1, 1, .init(magFilter: NearestFilter))
        #expect(arrayOptionsTarget.width == 1 && arrayOptionsTarget.height == 1 && arrayOptionsTarget.depth == 1)
        #expect(arrayOptionsTarget.texture.magFilter == NearestFilter)
        #expect((arrayOptionsTarget as Any) is RenderTarget)
    }

    @Test("UniformsUtils clones and merges uniforms")
    func uniformsUtils() {
        let color = Color(0x112233)
        let vector = Vector2(1, 2)
        let source: [String: Uniform] = [
            "color": Uniform(color),
            "vector": Uniform(vector),
            "list": Uniform([Color(1, 0, 0), Color(0, 1, 0)]),
            "number": Uniform(Float(2.5)),
        ]
        let cloned = UniformsUtils.cloneUniforms(source)
        #expect(cloned["color"] !== source["color"])
        #expect(cloned["vector"] !== source["vector"])
        #expect(cloned["list"] !== source["list"])
        if var clonedColor = cloned["color"]?.value as? Color {
            #expect(clonedColor.r == color.r)
            clonedColor.r = 0.5
            #expect(color.r != 0.5)
        } else {
            Issue.record("missing cloned color")
        }
        if let clonedList = cloned["list"]?.value as? [Any] {
            #expect(clonedList.count == 2)
            #expect((clonedList[0] as? Color) != nil)
        } else {
            Issue.record("missing cloned array")
        }

        let merged = UniformsUtils.mergeUniforms([
            ["a": Uniform(Float(1))],
            ["b": Uniform(Float(2)), "a": Uniform(Float(3))],
        ])
        #expect(merged["a"]?.value as? Float == 3)
        #expect(merged["b"]?.value as? Float == 2)

        let group = UniformsGroup()
        group.add(Uniform(Float(1)))
        let groups = UniformsUtils.cloneUniformsGroups([group])
        #expect(groups.count == 1)
        #expect(groups[0] !== group)
        #expect(groups[0].uniforms.count == 1)
    }

    @Test("UniformsLib exposes shared uniform groups")
    func uniformsLib() {
        #expect(UniformsLib.common["diffuse"] != nil)
        #expect(UniformsLib.common["opacity"] != nil)
        #expect(UniformsLib.envmap["ior"]?.value as? Float == 1.5)
        #expect(UniformsLib.lights["pointLights"] != nil)
        #expect(UniformsLib.fog["fogFar"]?.value as? Float == 2000)
    }

    @Test("Console utilities route messages and warnOnce deduplicates")
    func consoleUtilities() {
        let received = Mutex<[(String, String)]>([])
        ConsoleOutput.setSink(
            ConsoleHandlerSink { method, message in
                received.withLock { $0.append((method, message)) }
            }
        )
        defer { ConsoleOutput.setSink(nil) }

        #expect(ConsoleOutput.currentSink() != nil)
        ThreeCore.ConsoleOutput.log("hello", "world")
        ThreeCore.ConsoleOutput.warn("careful")
        ThreeCore.ConsoleOutput.error("bad")
        ThreeCore.ConsoleOutput.warnOnce("duplicate")
        ThreeCore.ConsoleOutput.warnOnce("duplicate")
        ThreeCore.ConsoleOutput.warnOnce("different")

        let snapshot = received.withLock { $0 }
        #expect(snapshot.count == 5)
        #expect(snapshot[0].0 == "log")
        #expect(snapshot[0].1 == "hello world")
        #expect(snapshot[1].0 == "warn")
        #expect(snapshot[2].0 == "error")
        #expect(snapshot[3].1 == "duplicate")
        #expect(snapshot[4].1 == "different")
    }
}
