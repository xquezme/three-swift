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

    @objc(TSWLightProbeGridHelperWebGL)
    public final class TSWLightProbeGridHelperWebGL: TSWObject3D {
        private var helper: LightProbeGridHelperWebGL { object as! LightProbeGridHelperWebGL }
        public override init() { super.init(object: LightProbeGridHelperWebGL()) }
        @objc(initWithProbes:sphereSize:) public init(probes: TSWLightProbeGrid, sphereSize: Float) {
            super.init(
                object: LightProbeGridHelperWebGL(probes: probes.object as! LightProbeGrid, sphereSize: sphereSize)
            )
        }
        @objc public var probeCount: Int { helper.count }
        @objc public func update() { helper.update() }
        @objc public func dispose() { helper.dispose() }
    }

    @objc(TSWRapierHelper)
    public final class TSWRapierHelper: TSWObject3D {
        private var helper: RapierHelper { object as! RapierHelper }
        private init(helper: RapierHelper) { super.init(object: helper) }
        public override init() { super.init(object: RapierHelper()) }
        @objc(initWithDebugRender:) public convenience init(debugRender: @escaping () -> [NSArray]) {
            let result = RapierHelper {
                let arrays = debugRender()
                let vertices = (arrays.first ?? []).map { Float(($0 as? NSNumber)?.doubleValue ?? 0) }
                let colors = (arrays.count > 1 ? arrays[1] : []).map { Float(($0 as? NSNumber)?.doubleValue ?? 0) }
                return (vertices, colors)
            }
            self.init(helper: result)
        }
        @objc public var debugRender: () -> [NSArray] {
            get {
                let helper = self.helper
                return {
                    let output = helper.debugRender()
                    return [
                        output.vertices.map { NSNumber(value: Double($0)) } as NSArray,
                        output.colors.map { NSNumber(value: Double($0)) } as NSArray,
                    ]
                }
            }
            set {
                let helper = self.helper
                helper.debugRender = {
                    let arrays = newValue()
                    let vertices = (arrays.first ?? []).map { Float(($0 as? NSNumber)?.doubleValue ?? 0) }
                    let colors = (arrays.count > 1 ? arrays[1] : []).map { Float(($0 as? NSNumber)?.doubleValue ?? 0) }
                    return (vertices, colors)
                }
            }
        }
        @objc public func update() { helper.update() }
        @objc public func dispose() { helper.dispose() }
    }
#endif
