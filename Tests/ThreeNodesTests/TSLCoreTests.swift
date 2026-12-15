import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL node construction, operators, and type checks.
@MainActor
@Suite("TSLCore")
struct TSLCoreTests {
    @Test("Scalar constant independence")
    func scalarConstantIndependence() {
        let values = [0, 1, 2, 3, -1, -2]
        for value in values {
            let firstFloat = ConstNode(float: Float(value))
            let secondFloat = ConstNode(float: Float(value))
            #expect(firstFloat !== secondFloat)
            #expect(firstFloat.value as? Float == Float(value))
            #expect(secondFloat.value as? Float == Float(value))
            #expect(!firstFloat.isWeak)
            #expect(firstFloat.assignable)

            let firstInt = ConstNode(int: value)
            let secondInt = ConstNode(int: value)
            #expect(firstInt !== secondInt)
            #expect(firstInt.value as? Int == value)
            #expect(secondInt.value as? Int == value)
            #expect(!firstInt.isWeak)
            #expect(firstInt.assignable)
        }
    }

    @Test("Assignable constants copy shared values")
    func assignableSharedConstants() {
        let shared = ConstNode.nodeObject(1)
        let first = ConstNode.nodeObjectAssignable(1)
        let second = shared.nodeObjectAssignable()

        #expect(ConstNode.nodeObject(1) !== shared)
        #expect(first !== shared)
        #expect(second !== shared)
        #expect(first !== second)
        #expect(!shared.assignable)
        #expect(first.assignable)
        #expect(second.assignable)
        #expect(first.isWeak == shared.isWeak)
        #expect(first.toAssignable() === first)
        #expect(first.nodeObjectAssignable() === first)
    }
}
