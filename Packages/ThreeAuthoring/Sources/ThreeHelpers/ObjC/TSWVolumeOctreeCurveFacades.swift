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

    @objc(TSWVolumeAxis)
    public final class TSWVolumeAxis: NSObject {
        let value: VolumeAxis
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = VolumeAxis(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .z
                valid = false
            }
            super.init()
        }

        init(value: VolumeAxis) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWVolumeAxis) -> Bool {
            value == other.value
        }

        @objc public static var x: TSWVolumeAxis { TSWVolumeAxis(value: .x) }
        @objc public static var y: TSWVolumeAxis { TSWVolumeAxis(value: .y) }
        @objc public static var z: TSWVolumeAxis { TSWVolumeAxis(value: .z) }
    }

    @objc(TSWVolume)
    public final class TSWVolume: NSObject {
        let value: Volume
        @objc(initWithXLength:yLength:zLength:type:data:) public init?(
            xLength: Int,
            yLength: Int,
            zLength: Int,
            type: TSWTypedArrayKind,
            data: [UInt8],
        ) {
            guard
                let volume = try? Volume(
                    xLength: xLength,
                    yLength: yLength,
                    zLength: zLength,
                    type: type.value,
                    data: TypedArray(data.map { Float($0) }, kind: type.value),
                )
            else {
                return nil
            }
            value = volume
            super.init()
        }
        @objc public var type: TSWTypedArrayKind { TSWTypedArrayKind(value: value.type) }
        @objc public var xLength: Int { value.xLength }
        @objc public var yLength: Int { value.yLength }
        @objc public var zLength: Int { value.zLength }
        @objc public var spacing: [Float] {
            get { value.spacing }
            set { value.spacing = newValue }
        }
        @objc public var offset: [Float] {
            get { value.offset }
            set { value.offset = newValue }
        }
        @objc public var min: Float {
            get { value.min }
            set { value.min = newValue }
        }
        @objc public var max: Float {
            get { value.max }
            set { value.max = newValue }
        }
        @objc public var lowerThreshold: Float {
            get { value.lowerThreshold }
            set { value.lowerThreshold = newValue }
        }
        @objc public var upperThreshold: Float {
            get { value.upperThreshold }
            set { value.upperThreshold = newValue }
        }
        @objc(getDataForI:j:k:) public func getData(_ i: Int, _ j: Int, _ k: Int) -> Float { value.getData(i, j, k) }
        @objc(map:) public func map(_ transform: @escaping (Float, Int) -> Float) -> TSWVolume? {
            TSWVolume(wrapping: value.map(transform))
        }
        init(wrapping volume: Volume) {
            value = volume
            super.init()
        }
        @objc public func computeMinMax() -> [Float] { value.computeMinMax() }
        @objc(extractSliceForAxis:index:) public func extractSlice(axis: TSWVolumeAxis, index: Int) -> TSWVolumeSlice {
            TSWVolumeSlice(value: value.extractSlice(axis: axis.value, index: index))
        }
        @objc public func repaintAllSlices() { value.repaintAllSlices() }
    }

    @objc(TSWVolumeSlice)
    public final class TSWVolumeSlice: NSObject {
        let value: VolumeSlice
        public override init() {
            do {
                value = VolumeSlice(
                    volume: try Volume(xLength: 1, yLength: 1, zLength: 1, data: TypedArray([Float(0)], kind: .uint8))
                )
            } catch {
                preconditionFailure("TSWVolumeSlice: Unable to create default volume: \(error)")
            }
            super.init()
        }
        init(value: VolumeSlice) {
            self.value = value
            super.init()
        }
        @objc public var index: Int {
            get { value.index }
            set { value.index = newValue }
        }
        @objc public var axis: TSWVolumeAxis {
            get { TSWVolumeAxis(value: value.axis) }
            set { value.axis = newValue.value }
        }
        @objc public var mesh: TSWMesh { TSWMesh.init(mesh: value.mesh) }
        @objc(withIndex:) @discardableResult public func withIndex(_ index: Int) -> TSWVolumeSlice {
            _ = value.setIndex(index)
            return self
        }
        @objc(withAxis:) @discardableResult public func withAxis(_ axis: TSWVolumeAxis) -> TSWVolumeSlice {
            _ = value.setAxis(axis.value)
            return self
        }
        @objc public func repaint() { value.repaint() }
        @objc public func updateGeometry() { value.updateGeometry() }
    }

    @objc(TSWOctreeCollision)
    public final class TSWOctreeCollision: NSObject {
        let value: OctreeCollision
        init(value: OctreeCollision) {
            self.value = value
            super.init()
        }
        @objc public var normal: TSWVector3 { TSWVector3(value: value.normal) }
        @objc public var depth: Float { value.depth }
    }

    @objc(TSWOctreeRayResult)
    public final class TSWOctreeRayResult: NSObject {
        let value: OctreeRayResult
        init(value: OctreeRayResult) {
            self.value = value
            super.init()
        }
        @objc public var distance: Float { value.distance }
        @objc public var triangle: TSWTriangle {
            let t = TSWTriangle()
            t.value = value.triangle
            return t
        }
        @objc public var position: TSWVector3 { TSWVector3(value: value.position) }
    }

    @objc(TSWOctree)
    public final class TSWOctree: NSObject {
        var value: Octree
        public override init() {
            value = Octree()
            super.init()
        }
        @objc(initWithBox:) public init(box: TSWBox3?) {
            value = Octree(box: box?.value)
            super.init()
        }
        init(value: Octree) {
            self.value = value
            super.init()
        }
        @objc public var bounds: TSWBox3 { TSWBox3(value: value.bounds) }
        @objc public var trianglesPerLeaf: Int {
            get { value.trianglesPerLeaf }
            set { value.trianglesPerLeaf = newValue }
        }
        @objc public var maxLevel: Int {
            get { value.maxLevel }
            set { value.maxLevel = newValue }
        }
        @objc public var triangleCount: Int { value.triangles.count }
        @objc(addTriangle:) public func addTriangle(_ triangle: TSWTriangle) -> TSWOctree {
            value.addTriangle(triangle.value)
            return self
        }
        @objc public func build() -> TSWOctree {
            value.build()
            return self
        }
        @objc(rayIntersect:) public func rayIntersect(_ ray: TSWRay) -> TSWOctreeRayResult? {
            value.rayIntersect(ray.value).map(TSWOctreeRayResult.init(value:))
        }
        @objc(boxIntersect:) public func boxIntersect(_ box: TSWBox3) -> TSWOctreeCollision? {
            value.boxIntersect(box.value).map(TSWOctreeCollision.init(value:))
        }
        @objc(sphereIntersect:) public func sphereIntersect(_ sphere: TSWSphere) -> TSWOctreeCollision? {
            value.sphereIntersect(sphere.value).map(TSWOctreeCollision.init(value:))
        }
        @objc(fromGraphNode:) public func fromGraphNode(_ group: TSWObject3D) -> TSWOctree {
            value.fromGraphNode(group.object)
            return self
        }
    }

    @objc(TSWOctreeHelper)
    public final class TSWOctreeHelper: TSWObject3D {
        public override init() { super.init(object: OctreeHelper(octree: Octree())) }
        @objc(initWithOctree:color:) public init(octree: TSWOctree, color: TSWColor) {
            super.init(object: OctreeHelper(octree: octree.value, color: color.value))
        }
        @objc public func update() { (object as! OctreeHelper).update() }
    }

    @objc(TSWLightProbeHelper)
    public final class TSWLightProbeHelper: TSWObject3D {
        public override init() { super.init(object: LightProbeHelper(LightProbe())) }
        @objc(initWithLightProbe:size:) public init(lightProbe: TSWObject3D, size: Float) {
            guard let probe = lightProbe.object as? LightProbe else {
                super.init(object: LightProbeHelper(LightProbe(), size: size))
                return
            }
            super.init(object: LightProbeHelper(probe, size: size))
        }
        @objc public var size: Float {
            get { (object as! LightProbeHelper).size }
            set { (object as! LightProbeHelper).size = newValue }
        }
        @objc public func onBeforeRender() { (object as! LightProbeHelper).onBeforeRender() }
    }

    @objc(TSWPositionalAudioHelper)
    public final class TSWPositionalAudioHelper: TSWObject3D {
        public override init() {
            super.init(object: PositionalAudioHelper(PositionalAudio()))
        }
        @objc(initWithAudio:range:divisionsInnerAngle:divisionsOuterAngle:) public init(
            audio: TSWObject3D,
            range: Float,
            divisionsInnerAngle: Int,
            divisionsOuterAngle: Int,
        ) {
            if let positional = audio.object as? PositionalAudio {
                super.init(
                    object: PositionalAudioHelper(
                        positional,
                        range: range,
                        divisionsInnerAngle: divisionsInnerAngle,
                        divisionsOuterAngle: divisionsOuterAngle,
                    )
                )
            } else {
                super.init(
                    object: PositionalAudioHelper(
                        PositionalAudio(),
                        range: range,
                        divisionsInnerAngle: divisionsInnerAngle,
                        divisionsOuterAngle: divisionsOuterAngle,
                    )
                )
            }
        }
        @objc public var range: Float {
            get { (object as! PositionalAudioHelper).range }
            set { (object as! PositionalAudioHelper).range = newValue }
        }
        @objc public func update() { (object as! PositionalAudioHelper).update() }
    }

    @objc(TSWShadowMapViewer)
    public final class TSWShadowMapViewer: NSObject {
        let value: ShadowMapViewer
        public override init() {
            value = ShadowMapViewer(light: DirectionalLight())
            super.init()
        }
        init(value: ShadowMapViewer) {
            self.value = value
            super.init()
        }
        @objc(initWithLight:viewportWidth:viewportHeight:) public init(
            light: TSWObject3D,
            viewportWidth: Float,
            viewportHeight: Float,
        ) {
            let lightObject = light.object as? Light ?? DirectionalLight()
            value = ShadowMapViewer(light: lightObject, viewportWidth: viewportWidth, viewportHeight: viewportHeight)
            super.init()
        }
        @objc public var enabled: Bool {
            get { value.enabled }
            set { value.enabled = newValue }
        }
        @objc public var viewportWidth: Float { value.viewportWidth }
        @objc public var viewportHeight: Float { value.viewportHeight }
        @objc(setSizeWidth:height:) public func setSize(width: Float, height: Float) {
            value.setSize(width: width, height: height)
        }
        @objc(setPositionX:y:) public func setPosition(x: Float, y: Float) { value.setPosition(x: x, y: y) }
        @objc public func update() { value.update() }
        @objc(updateForWindowResizeWidth:height:) public func updateForWindowResize(width: Float, height: Float) {
            value.updateForWindowResize(width: width, height: height)
        }
    }

    @objc(TSWNURBSCurve)
    public final class TSWNURBSCurve: NSObject {
        let value: NURBSCurve
        public override init() {
            value = NURBSCurve()
            super.init()
        }
        @objc(initWithDegree:knots:controlPoints:startKnot:endKnot:) public init(
            degree: Int,
            knots: [Float],
            controlPoints: [TSWVector4],
            startKnot: Int,
            endKnot: Int,
        ) {
            value = NURBSCurve(
                degree: degree,
                knots: knots,
                controlPoints: controlPoints.map(\.value),
                startKnot: startKnot,
                endKnot: endKnot,
            )
            super.init()
        }
        @objc public var degree: Int {
            get { value.degree }
            set { value.degree = newValue }
        }
        @objc public var knots: [Float] {
            get { value.knots }
            set { value.knots = newValue }
        }
        @objc public var startKnot: Int {
            get { value.startKnot }
            set { value.startKnot = newValue }
        }
        @objc public var endKnot: Int {
            get { value.endKnot }
            set { value.endKnot = newValue }
        }
        @objc public var controlPointCount: Int { value.controlPoints.count }
        @objc(getPointAt:) public func getPoint(_ t: Float) -> TSWVector3 { TSWVector3(value: value.getPoint(t)) }
    }

    @objc(TSWNURBSSurface)
    public final class TSWNURBSSurface: NSObject {
        let value: NURBSSurface
        public override init() {
            value = NURBSSurface(degree1: 1, degree2: 1, knots1: [], knots2: [], controlPoints: [])
            super.init()
        }
        @objc(initWithDegree1:degree2:knots1:knots2:controlPoints:) public init(
            degree1: Int,
            degree2: Int,
            knots1: [Float],
            knots2: [Float],
            controlPoints: [[TSWVector4]],
        ) {
            value = NURBSSurface(
                degree1: degree1,
                degree2: degree2,
                knots1: knots1,
                knots2: knots2,
                controlPoints: controlPoints.map { $0.map(\.value) },
            )
            super.init()
        }
        @objc public var degree1: Int { value.degree1 }
        @objc public var degree2: Int { value.degree2 }
        @objc(getPointT1:t2:) public func getPoint(_ t1: Float, _ t2: Float) -> TSWVector3 {
            TSWVector3(value: value.getPoint(t1, t2))
        }
    }

    @objc(TSWNURBSVolume)
    public final class TSWNURBSVolume: NSObject {
        let value: NURBSVolume
        public override init() {
            value = NURBSVolume(
                degree1: 1,
                degree2: 1,
                degree3: 1,
                knots1: [],
                knots2: [],
                knots3: [],
                controlPoints: [],
            )
            super.init()
        }
        @objc(initWithDegree1:degree2:degree3:knots1:knots2:knots3:controlPoints:) public init(
            degree1: Int,
            degree2: Int,
            degree3: Int,
            knots1: [Float],
            knots2: [Float],
            knots3: [Float],
            controlPoints: [[[TSWVector4]]],
        ) {
            value = NURBSVolume(
                degree1: degree1,
                degree2: degree2,
                degree3: degree3,
                knots1: knots1,
                knots2: knots2,
                knots3: knots3,
                controlPoints: controlPoints.map { $0.map { $0.map(\.value) } },
            )
            super.init()
        }
        @objc public var degree1: Int { value.degree1 }
        @objc public var degree2: Int { value.degree2 }
        @objc public var degree3: Int { value.degree3 }
        @objc(getPointT1:t2:t3:) public func getPoint(_ t1: Float, _ t2: Float, _ t3: Float) -> TSWVector3 {
            TSWVector3(value: value.getPoint(t1, t2, t3))
        }
    }

    @objc(TSWShapePath)
    public final class TSWShapePath: NSObject {
        let value: ShapePath
        public override init() {
            value = ShapePath()
            super.init()
        }
        @objc public var type: String { value.type.rawValue }
        @objc public var subPathCount: Int { value.subPaths.count }
        @objc(moveToX:y:) @discardableResult public func moveTo(_ x: Float, _ y: Float) -> TSWShapePath {
            value.moveTo(x, y)
            return self
        }
        @objc(lineToX:y:) @discardableResult public func lineTo(_ x: Float, _ y: Float) -> TSWShapePath {
            value.lineTo(x, y)
            return self
        }
        @objc(quadraticCurveToCPX:cPY:x:y:) @discardableResult
        public func quadraticCurveTo(_ cpx: Float, _ cpy: Float, _ x: Float, _ y: Float) -> TSWShapePath {
            value.quadraticCurveTo(cpx, cpy, x, y)
            return self
        }
        @objc(toShapes) public func toShapes() -> [TSWShape] { value.toShapes().map { TSWShape(shape: $0) } }
    }
#endif
