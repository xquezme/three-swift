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

    @objc(TSWConvexObjectBreaker)
    public final class TSWConvexObjectBreaker: NSObject {
        private let value: ConvexObjectBreaker
        public override init() {
            value = ConvexObjectBreaker()
            super.init()
        }
        @objc(initWithMinSizeForBreak:smallDelta:) public init(minSizeForBreak: Float, smallDelta: Float) {
            value = ConvexObjectBreaker(minSizeForBreak: minSizeForBreak, smallDelta: smallDelta)
            super.init()
        }
        @objc public var minSizeForBreak: Float { value.minSizeForBreak }
        @objc public var smallDelta: Float { value.smallDelta }
        @objc(prepareBreakableObject:mass:velocity:angularVelocity:breakable:) public func prepareBreakableObject(
            _ object: TSWObject3D,
            mass: Float,
            velocity: TSWVector3,
            angularVelocity: TSWVector3,
            breakable: Bool,
        ) {
            value.prepareBreakableObject(
                object.object,
                mass: mass,
                velocity: velocity.value,
                angularVelocity: angularVelocity.value,
                breakable: breakable,
            )
        }
        @objc(subdivideByImpact:pointOfImpact:normal:maxRadialIterations:maxRandomIterations:)
        public func subdivideByImpact(
            _ object: TSWMesh,
            pointOfImpact: TSWVector3,
            normal: TSWVector3,
            maxRadialIterations: Int,
            maxRandomIterations: Int,
        ) -> [TSWMesh] {
            value.subdivideByImpact(
                object.mesh,
                pointOfImpact: pointOfImpact.value,
                normal: normal.value,
                maxRadialIterations: maxRadialIterations,
                maxRandomIterations: maxRandomIterations,
            )
            .map { TSWMesh(mesh: $0) }
        }
    }
#endif
