import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeCore

@Suite("Core utils")
struct UtilsTests {
    @Test("arrayMin")
    func arrayMinValues() {
        #expect(([] as [Float]).arrayMin() == .infinity)
        #expect([5].arrayMin() == 5)
        #expect([1, 5, 10].arrayMin() == 1)
        #expect([5, 1, 10].arrayMin() == 1)
        #expect([10, 5, 1].arrayMin() == 1)
        #expect([-Float.infinity, 0, Float.infinity].arrayMin() == -.infinity)
    }

    @Test("arrayMax")
    func arrayMaxValues() {
        #expect(([] as [Float]).arrayMax() == -.infinity)
        #expect([5].arrayMax() == 5)
        #expect([10, 5, 1].arrayMax() == 10)
        #expect([1, 10, 5].arrayMax() == 10)
        #expect([1, 5, 10].arrayMax() == 10)
        #expect([-0.0, 0.0].arrayMax() == 0)
        #expect([-Float.infinity, 0, Float.infinity].arrayMax() == .infinity)
    }

    @Test("TypedArrayName maps names to kinds")
    func typedArrayNames() {
        let names: [(TypedArrayName, MathUtils.TypedArrayKind)] = [
            (.int8, .int8),
            (.uint8, .uint8),
            (.uint8Clamped, .uint8Clamped),
            (.int16, .int16),
            (.uint16, .uint16),
            (.int32, .int32),
            (.uint32, .uint32),
            (.float32, .float32),
            (.float64, .float64),
        ]
        for (name, kind) in names {
            let array = TypedArray(name: name, buffer: Data())
            #expect(array?.kind == kind)
            #expect(array?.length == 0)
            #expect(TypedArrayName(kind: kind) == name)
            #expect(TypedArrayName(rawValue: name.rawValue) == name)
        }
        #expect(TypedArrayName(rawValue: "UnknownArray") == nil)
    }
}
