#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWXRPlanes)
    public final class TSWXRPlanes: NSObject {
        let value: XRPlanes
        override init() {
            self.value = XRPlanes()
            super.init()
        }
        @objc public var planeCount: Int { value.currentPlanes.count }
        @objc(setPlaneIds:) public func setPlaneIDs(_ ids: [String]) -> Bool {
            let planes = ids.map { id in
                XRPlanes.Plane(
                    id: id,
                    polygon: [
                        Vector3(-0.5, 0, -0.5), Vector3(0.5, 0, -0.5), Vector3(0.5, 0, 0.5), Vector3(-0.5, 0, 0.5),
                    ],
                )
            }
            value.updatePlanes(planes)
            return value.currentPlanes.count == Set(ids).count
        }
    }

    @objc(TSWXREstimatedLight)
    public final class TSWXREstimatedLight: NSObject {
        let value: XREstimatedLight
        override init() {
            self.value = XREstimatedLight()
            super.init()
        }
        @objc public var estimationStarted: Bool { value.estimationStarted }
        @objc public func endEstimation() { value.endEstimation() }
        @objc public func dispose() { value.dispose() }
    }
#endif
