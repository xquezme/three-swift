#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeHelpers
    import ThreeAnimation
    import ThreeAudio
    import ThreeControls
    import ThreeCurves
    import ThreeNodes
    import ThreeRenderMetal
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWFlow)
    public class TSWFlow: NSObject {
        let value: Flow
        init(value: Flow) {
            self.value = value
            super.init()
        }
        @objc(initWithMesh:numberOfCurves:) public init(mesh: TSWObject3D, numberOfCurves: Int) {
            value = Flow(mesh: mesh.object, numberOfCurves: numberOfCurves)
            super.init()
        }
        @objc public var object3D: TSWObject3D { TSWObject3D(object: value.object3D) }
        @objc public var numberOfCurves: Int { value.numberOfCurves }
        @objc public var curveLengths: [Float] { value.curveLengthArray }
        @objc(moveAlongCurve:) public func moveAlongCurve(_ amount: Float) { value.moveAlongCurve(amount) }
    }

    @objc(TSWInstancedFlow)
    public final class TSWInstancedFlow: TSWFlow {
        private var instanced: InstancedFlow { value as! InstancedFlow }
        @objc(initWithCount:curveCount:geometry:material:) public init(
            count: Int,
            curveCount: Int,
            geometry: TSWGeometry,
            material: TSWMaterial,
        ) {
            super.init(
                value: InstancedFlow(
                    count: count,
                    curveCount: curveCount,
                    geometry: geometry.geometry,
                    material: material.material,
                )
            )
        }
        @objc public var count: Int { instanced.count }
        @objc public func offsets() -> [Float] { instanced.offsets }
        @objc public func whichCurve() -> [Int] { instanced.whichCurve }
        @objc(writeChanges:) public func writeChanges(_ index: Int) { instanced.writeChanges(index) }
        @objc(moveIndividualAlongCurve:offset:) public func moveIndividualAlongCurve(_ index: Int, offset: Float) {
            instanced.moveIndividualAlongCurve(index, offset: offset)
        }
        @objc(setCurve:curveNo:) public func setCurve(_ index: Int, curveNo: Int) {
            instanced.setCurve(index, curveNo: curveNo)
        }
    }
#endif
