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

    @objc(TSWMarchingCubes)
    public final class TSWMarchingCubes: TSWObject3D {
        private var cubes: MarchingCubes { object as! MarchingCubes }
        public override init() {
            super.init(object: MarchingCubes(resolution: 28))
        }
        @objc(initWithResolution:material:) public init(resolution: Int, material: TSWMaterial) {
            super.init(object: MarchingCubes(resolution: resolution, material: material.material))
        }
        @objc public var isMarchingCubes: Bool { cubes.isMarchingCubes }
        @objc public var isolation: Float {
            get { cubes.isolation }
            set { cubes.isolation = newValue }
        }
        @objc public var enableUvs: Bool {
            get { cubes.enableUvs }
            set { cubes.enableUvs = newValue }
        }
        @objc public var enableColors: Bool {
            get { cubes.enableColors }
            set { cubes.enableColors = newValue }
        }
        @objc(initFieldWithResolution:) public func initField(_ resolution: Int) { cubes.initField(resolution) }
        @objc(addBallX:y:z:strength:subtract:color:) public func addBall(
            ballx: Float,
            bally: Float,
            ballz: Float,
            strength: Float,
            subtract: Float,
            color: TSWColor?,
        ) {
            cubes.addBall(
                ballx: ballx,
                bally: bally,
                ballz: ballz,
                strength: strength,
                subtract: subtract,
                colors: color?.value,
            )
        }
        @objc(addPlaneXWithStrength:subtract:) public func addPlaneX(strength: Float, subtract: Float) {
            cubes.addPlaneX(strength: strength, subtract: subtract)
        }
        @objc(addPlaneYWithStrength:subtract:) public func addPlaneY(strength: Float, subtract: Float) {
            cubes.addPlaneY(strength: strength, subtract: subtract)
        }
        @objc(addPlaneZWithStrength:subtract:) public func addPlaneZ(strength: Float, subtract: Float) {
            cubes.addPlaneZ(strength: strength, subtract: subtract)
        }
        @objc public func reset() { cubes.reset() }
        @objc public func update() { cubes.update() }
    }
#endif
