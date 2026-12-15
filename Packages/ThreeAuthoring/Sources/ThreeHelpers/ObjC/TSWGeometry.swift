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

    @objc(TSWBufferGeometry)
    public class TSWBufferGeometry: TSWGeometry {
        public override init() {
            super.init()
        }

        init(bufferGeometry: BufferGeometry) {
            super.init(geometry: bufferGeometry)
        }
    }

    extension TSWGeometry {
        @objc public var uuid: String { geometry.uuid }
        @objc public var name: String {
            get { geometry.name }
            set { geometry.name = newValue }
        }
        @objc public var type: String { geometry.type.rawValue }
        @objc public var drawRangeStart: Int {
            get { geometry.drawRange.start }
            set { geometry.drawRange.start = newValue }
        }
        @objc public var drawRangeCount: Float {
            get { geometry.drawRange.count }
            set { geometry.drawRange.count = newValue }
        }
        @objc public func setDrawRangeStart(_ start: Int, count: Float) {
            geometry.setDrawRange(start, count)
        }
        @objc public func dispose() { geometry.dispose() }
        @objc public func computeBoundingBox() { geometry.computeBoundingBox() }
        @objc public func computeBoundingSphere() { geometry.computeBoundingSphere() }
        @objc public func computeVertexNormals() { geometry.computeVertexNormals() }
        @objc(translateX:y:z:) public func translate(_ x: Float, _ y: Float, _ z: Float) {
            geometry.translate(x, y, z)
        }
        @objc(scaleX:y:z:) public func scale(_ x: Float, _ y: Float, _ z: Float) {
            geometry.scale(x, y, z)
        }
        @objc(rotateX:) public func rotateX(_ angle: Float) { geometry.rotateX(angle) }
        @objc(rotateY:) public func rotateY(_ angle: Float) { geometry.rotateY(angle) }
        @objc(rotateZ:) public func rotateZ(_ angle: Float) { geometry.rotateZ(angle) }
        @objc public func center() { geometry.center() }
        @objc public func positionCount() -> Int { geometry.getAttribute(.position)?.count ?? 0 }
        @objc public func indexCount() -> Int { geometry.index?.count ?? 0 }
        @objc public func attributeNames() -> [String] { geometry.attributes.keys.map(\.rawValue) }
        @objc(attributeNamed:) public func attribute(named name: String) -> TSWGeometryAttribute? {
            geometry.getAttribute(GeometryAttributeName(name)).map(TSWGeometryAttribute.init(attribute:))
        }
        @objc(bufferAttributeNamed:) public func bufferAttribute(named name: String) -> TSWBufferAttribute? {
            geometry.getAttribute(GeometryAttributeName(name), as: BufferAttribute.self).map(
                TSWBufferAttribute.init(attribute:)
            )
        }
        @objc(positionAt:) public func position(at index: Int) -> TSWVector3? {
            guard let attribute = geometry.getAttribute(.position, as: BufferAttribute.self),
                index >= 0, index < attribute.count
            else { return nil }
            return TSWVector3(x: attribute.getX(index), y: attribute.getY(index), z: attribute.getZ(index))
        }
        @objc(uvAt:) public func uv(at index: Int) -> TSWVector2? {
            guard let attribute = geometry.getAttribute(.uv, as: BufferAttribute.self),
                index >= 0, index < attribute.count
            else { return nil }
            return TSWVector2(x: attribute.getX(index), y: attribute.getY(index))
        }
        @objc public var boundingBox: TSWBox3? {
            geometry.computeBoundingBox()
            guard let box = geometry.boundingBox else { return nil }
            return TSWBox3(value: box)
        }
        @objc public var boundingSphere: TSWSphere? {
            geometry.computeBoundingSphere()
            guard let sphere = geometry.boundingSphere else { return nil }
            return TSWSphere(value: sphere)
        }
    }

    @objc(TSWPlaneGeometry)
    public final class TSWPlaneGeometry: TSWGeometry {
        @objc(initWithWidth:height:widthSegments:heightSegments:)
        public init(width: Float, height: Float, widthSegments: Float, heightSegments: Float) {
            super.init(geometry: PlaneGeometry(width, height, widthSegments, heightSegments))
        }
        @objc public convenience init(width: Float, height: Float) {
            self.init(width: width, height: height, widthSegments: 1, heightSegments: 1)
        }
    }

    @objc(TSWCircleGeometry)
    public final class TSWCircleGeometry: TSWGeometry {
        @objc(initWithRadius:segments:thetaStart:thetaLength:)
        public init(radius: Float, segments: Float, thetaStart: Float, thetaLength: Float) {
            super.init(geometry: CircleGeometry(radius, segments, thetaStart, thetaLength))
        }
        @objc public convenience init(radius: Float) {
            self.init(radius: radius, segments: 32, thetaStart: 0, thetaLength: Float.pi * 2)
        }
    }

    @objc(TSWRingGeometry)
    public final class TSWRingGeometry: TSWGeometry {
        @objc(initWithInnerRadius:outerRadius:thetaSegments:phiSegments:thetaStart:thetaLength:)
        public init(
            innerRadius: Float,
            outerRadius: Float,
            thetaSegments: Float,
            phiSegments: Float,
            thetaStart: Float,
            thetaLength: Float,
        ) {
            super.init(
                geometry: RingGeometry(innerRadius, outerRadius, thetaSegments, phiSegments, thetaStart, thetaLength)
            )
        }
        @objc public convenience init(innerRadius: Float, outerRadius: Float) {
            self.init(
                innerRadius: innerRadius,
                outerRadius: outerRadius,
                thetaSegments: 32,
                phiSegments: 1,
                thetaStart: 0,
                thetaLength: Float.pi * 2,
            )
        }
    }

    @objc(TSWCylinderGeometry)
    public final class TSWCylinderGeometry: TSWGeometry {
        @objc(initWithRadiusTop:radiusBottom:height:radialSegments:heightSegments:openEnded:thetaStart:thetaLength:)
        public init(
            radiusTop: Float,
            radiusBottom: Float,
            height: Float,
            radialSegments: Float,
            heightSegments: Float,
            openEnded: Bool,
            thetaStart: Float,
            thetaLength: Float,
        ) {
            super.init(
                geometry: CylinderGeometry(
                    radiusTop,
                    radiusBottom,
                    height,
                    radialSegments,
                    heightSegments,
                    openEnded,
                    thetaStart,
                    thetaLength,
                )
            )
        }
        @objc public convenience init(radiusTop: Float, radiusBottom: Float, height: Float) {
            self.init(
                radiusTop: radiusTop,
                radiusBottom: radiusBottom,
                height: height,
                radialSegments: 32,
                heightSegments: 1,
                openEnded: false,
                thetaStart: 0,
                thetaLength: Float.pi * 2,
            )
        }
    }

    @objc(TSWConeGeometry)
    public final class TSWConeGeometry: TSWGeometry {
        @objc(initWithRadius:height:radialSegments:heightSegments:openEnded:thetaStart:thetaLength:)
        public init(
            radius: Float,
            height: Float,
            radialSegments: Float,
            heightSegments: Float,
            openEnded: Bool,
            thetaStart: Float,
            thetaLength: Float,
        ) {
            super.init(
                geometry: ConeGeometry(
                    radius,
                    height,
                    radialSegments,
                    heightSegments,
                    openEnded,
                    thetaStart,
                    thetaLength,
                )
            )
        }
        @objc public convenience init(radius: Float, height: Float) {
            self.init(
                radius: radius,
                height: height,
                radialSegments: 32,
                heightSegments: 1,
                openEnded: false,
                thetaStart: 0,
                thetaLength: Float.pi * 2,
            )
        }
    }

    @objc(TSWCapsuleGeometry)
    public final class TSWCapsuleGeometry: TSWGeometry {
        @objc(initWithRadius:height:capSegments:radialSegments:heightSegments:)
        public init(
            radius: Float,
            height: Float,
            capSegments: Float,
            radialSegments: Float,
            heightSegments: Float,
        ) {
            super.init(geometry: CapsuleGeometry(radius, height, capSegments, radialSegments, heightSegments))
        }
        @objc public convenience init(radius: Float, height: Float) {
            self.init(radius: radius, height: height, capSegments: 4, radialSegments: 8, heightSegments: 1)
        }
    }

    @objc(TSWTorusGeometry)
    public final class TSWTorusGeometry: TSWGeometry {
        @objc(initWithRadius:tube:radialSegments:tubularSegments:arc:thetaStart:thetaLength:)
        public init(
            radius: Float,
            tube: Float,
            radialSegments: Float,
            tubularSegments: Float,
            arc: Float,
            thetaStart: Float,
            thetaLength: Float,
        ) {
            super.init(
                geometry: TorusGeometry(radius, tube, radialSegments, tubularSegments, arc, thetaStart, thetaLength)
            )
        }
        @objc public convenience init(radius: Float, tube: Float) {
            self.init(
                radius: radius,
                tube: tube,
                radialSegments: 12,
                tubularSegments: 48,
                arc: Float.pi * 2,
                thetaStart: 0,
                thetaLength: Float.pi * 2,
            )
        }
    }

    @objc(TSWTorusKnotGeometry)
    public final class TSWTorusKnotGeometry: TSWGeometry {
        @objc(initWithRadius:tube:tubularSegments:radialSegments:p:q:)
        public init(
            radius: Float,
            tube: Float,
            tubularSegments: Float,
            radialSegments: Float,
            p: Float,
            q: Float,
        ) {
            super.init(geometry: TorusKnotGeometry(radius, tube, tubularSegments, radialSegments, p, q))
        }
        @objc public convenience init(radius: Float, tube: Float) {
            self.init(radius: radius, tube: tube, tubularSegments: 64, radialSegments: 8, p: 2, q: 3)
        }
    }

    @objc(TSWTetrahedronGeometry)
    public final class TSWTetrahedronGeometry: TSWGeometry {
        @objc(initWithRadius:detail:)
        public init(radius: Float, detail: Int) {
            super.init(geometry: TetrahedronGeometry(radius, detail))
        }
        @objc public convenience init(radius: Float) { self.init(radius: radius, detail: 0) }
    }

    @objc(TSWOctahedronGeometry)
    public final class TSWOctahedronGeometry: TSWGeometry {
        @objc(initWithRadius:detail:)
        public init(radius: Float, detail: Int) {
            super.init(geometry: OctahedronGeometry(radius, detail))
        }
        @objc public convenience init(radius: Float) { self.init(radius: radius, detail: 0) }
    }

    @objc(TSWDodecahedronGeometry)
    public final class TSWDodecahedronGeometry: TSWGeometry {
        @objc(initWithRadius:detail:)
        public init(radius: Float, detail: Int) {
            super.init(geometry: DodecahedronGeometry(radius, detail))
        }
        @objc public convenience init(radius: Float) { self.init(radius: radius, detail: 0) }
    }

    @objc(TSWIcosahedronGeometry)
    public final class TSWIcosahedronGeometry: TSWGeometry {
        @objc(initWithRadius:detail:)
        public init(radius: Float, detail: Int) {
            super.init(geometry: IcosahedronGeometry(radius, detail))
        }
        @objc public convenience init(radius: Float) { self.init(radius: radius, detail: 0) }
    }

    @objc(TSWEdgesGeometry)
    public final class TSWEdgesGeometry: TSWGeometry {
        @objc(initWithGeometry:thresholdAngle:)
        public init(geometry: TSWGeometry?, thresholdAngle: Float) {
            super.init(geometry: EdgesGeometry(geometry?.geometry, thresholdAngle))
        }
        @objc public convenience init(geometry: TSWGeometry?) {
            self.init(geometry: geometry, thresholdAngle: 1)
        }
    }

    @objc(TSWWireframeGeometry)
    public final class TSWWireframeGeometry: TSWGeometry {
        @objc(initWithGeometry:)
        public init(geometry: TSWGeometry?) {
            super.init(geometry: WireframeGeometry(geometry?.geometry))
        }
    }

    @objc(TSWLatheGeometry)
    public final class TSWLatheGeometry: TSWGeometry {
        @objc(initWithPoints:segments:phiStart:phiLength:)
        public init(points: [TSWVector2], segments: Float, phiStart: Float, phiLength: Float) {
            super.init(geometry: LatheGeometry(points.map(\.value), segments, phiStart, phiLength))
        }
    }

    @objc(TSWLoftGeometry)
    public final class TSWLoftGeometry: TSWGeometry {
        private var loftGeometry: LoftGeometry { geometry as! LoftGeometry }

        public override init() {
            super.init(geometry: LoftGeometry([], LoftGeometry.Options(closed: false)))
        }

        @objc(initWithSections:closed:capStart:capEnd:)
        public init(sections: [[TSWVector3]], closed: Bool, capStart: Bool, capEnd: Bool) {
            let values = sections.map { $0.map(\.value) }
            super.init(
                geometry: LoftGeometry(
                    values,
                    LoftGeometry.Options(closed: closed, capStart: capStart, capEnd: capEnd),
                )
            )
        }

        @objc public var closed: Bool { loftGeometry.parameters.closed }
        @objc public var capStart: Bool { loftGeometry.parameters.capStart }
        @objc public var capEnd: Bool { loftGeometry.parameters.capEnd }
    }

    @objc(TSWDecalGeometry)
    public final class TSWDecalGeometry: TSWGeometry {
        public override init() {
            super.init(geometry: DecalGeometry())
        }

        @objc(initWithMesh:position:orientation:size:)
        public init(mesh: TSWObject3D, position: TSWVector3, orientation: TSWEuler, size: TSWVector3) {
            let meshObject = (mesh.object as? Mesh) ?? Mesh()
            super.init(
                geometry: DecalGeometry(meshObject, position.value, orientation.value, size.value)
            )
        }
    }

    @objc(TSWBufferGeometryUtils)
    public final class TSWBufferGeometryUtils: NSObject {
        @objc(mergeGeometries:useGroups:)
        public static func mergeGeometries(_ geometries: [TSWGeometry], useGroups: Bool) -> TSWGeometry? {
            BufferGeometryUtils.mergeGeometries(geometries.map(\.geometry), useGroups: useGroups).map(
                TSWGeometry.init(geometry:)
            )
        }

        @objc(mergeVertices:tolerance:)
        public static func mergeVertices(_ geometry: TSWGeometry, tolerance: Float) -> TSWGeometry {
            TSWGeometry(geometry: BufferGeometryUtils.mergeVertices(geometry.geometry, tolerance: tolerance))
        }

        @objc(mergeGroups:)
        public static func mergeGroups(_ geometry: TSWGeometry) -> TSWGeometry {
            TSWGeometry(geometry: BufferGeometryUtils.mergeGroups(geometry.geometry))
        }

        @objc(estimateBytesUsed:)
        public static func estimateBytesUsed(_ geometry: TSWGeometry) -> Int {
            BufferGeometryUtils.estimateBytesUsed(geometry.geometry)
        }

        @objc(toCreasedNormals:creaseAngle:)
        public static func toCreasedNormals(_ geometry: TSWGeometry, creaseAngle: Float) -> TSWGeometry {
            TSWGeometry(geometry: BufferGeometryUtils.toCreasedNormals(geometry.geometry, creaseAngle: creaseAngle))
        }

        @objc(toTrianglesDrawMode:drawMode:)
        public static func toTrianglesDrawMode(_ geometry: TSWGeometry, drawMode: Int) -> TSWGeometry {
            TSWGeometry(geometry: BufferGeometryUtils.toTrianglesDrawMode(geometry.geometry, drawMode: drawMode))
        }
    }

    @objc(TSWGeometryCompressionUtils)
    public final class TSWGeometryCompressionUtils: NSObject {
        @objc(compressNormals:encodeMethod:)
        public static func compressNormals(_ geometry: TSWGeometry, encodeMethod: TSWAttributePackingMethod) {
            GeometryCompressionUtils.compressNormals(geometry.geometry, encodeMethod.value)
        }

        @objc(compressPositions:)
        public static func compressPositions(_ geometry: TSWGeometry) {
            GeometryCompressionUtils.compressPositions(geometry.geometry)
        }

        @objc(compressUvs:)
        public static func compressUvs(_ geometry: TSWGeometry) {
            GeometryCompressionUtils.compressUvs(geometry.geometry)
        }
    }

    @objc(TSWTessellateModifier)
    public final class TSWTessellateModifier: NSObject {
        private let modifier: TessellateModifier

        @objc(initWithMaxEdgeLength:maxIterations:)
        public init(maxEdgeLength: Float, maxIterations: Int) {
            modifier = TessellateModifier(maxEdgeLength: maxEdgeLength, maxIterations: maxIterations)
            super.init()
        }

        public override init() {
            modifier = TessellateModifier()
            super.init()
        }

        @objc public var maxEdgeLength: Float {
            get { modifier.maxEdgeLength }
            set { modifier.maxEdgeLength = newValue }
        }

        @objc public var maxIterations: Int {
            get { modifier.maxIterations }
            set { modifier.maxIterations = newValue }
        }

        @objc public func modify(_ geometry: TSWGeometry) -> TSWGeometry {
            TSWGeometry(geometry: modifier.modify(geometry.geometry))
        }
    }

    @objc(TSWEdgeSplitModifier)
    public final class TSWEdgeSplitModifier: NSObject {
        private let modifier = EdgeSplitModifier()

        @objc(modify:cutOffAngle:tryKeepNormals:)
        public func modify(_ geometry: TSWGeometry, cutOffAngle: Float, tryKeepNormals: Bool) -> TSWGeometry {
            TSWGeometry(geometry: modifier.modify(geometry.geometry, cutOffAngle, tryKeepNormals: tryKeepNormals))
        }
    }

    @objc(TSWLineSegmentsGeometry)
    public final class TSWLineSegmentsGeometry: TSWGeometry {
        private var segments: LineSegmentsGeometry { geometry as! LineSegmentsGeometry }

        public override init() {
            super.init(geometry: LineSegmentsGeometry())
        }

        @discardableResult @objc(setPositions:) public func setPositions(_ array: [Float]) -> TSWLineSegmentsGeometry {
            segments.setPositions(array)
            return self
        }

        @discardableResult @objc(setColors:) public func setColors(_ array: [Float]) -> TSWLineSegmentsGeometry {
            segments.setColors(array)
            return self
        }

        @discardableResult @objc public func fromWireframeGeometry(_ geometry: TSWGeometry) -> TSWLineSegmentsGeometry {
            segments.fromWireframeGeometry(WireframeGeometry(geometry.geometry))
            return self
        }

        @discardableResult @objc public func fromEdgesGeometry(_ geometry: TSWGeometry) -> TSWLineSegmentsGeometry {
            segments.fromEdgesGeometry(EdgesGeometry(geometry.geometry))
            return self
        }
    }

    @objc(TSWLineGeometry)
    public final class TSWLineGeometry: TSWGeometry {
        private var line: LineGeometry { geometry as! LineGeometry }

        public override init() {
            super.init(geometry: LineGeometry())
        }

        @discardableResult @objc(setPositions:) public func setPositions(_ array: [Float]) -> TSWLineGeometry {
            line.setPositions(array)
            return self
        }

        @discardableResult @objc(setColors:) public func setColors(_ array: [Float]) -> TSWLineGeometry {
            line.setColors(array)
            return self
        }

        @discardableResult @objc public func setFromPoints(_ points: [TSWVector3]) -> TSWLineGeometry {
            line.setFromPoints(points.map(\.value))
            return self
        }
    }

    @objc(TSWWireframeGeometry2)
    public final class TSWWireframeGeometry2: TSWGeometry {
        public override init() {
            super.init(geometry: WireframeGeometry2(BufferGeometry()))
        }

        @objc(initWithGeometry:)
        public init(geometry: TSWGeometry) {
            super.init(geometry: WireframeGeometry2(geometry.geometry))
        }
    }

    @objc(TSWRollerCoasterGeometry)
    public final class TSWRollerCoasterGeometry: TSWGeometry {
        @objc(initWithCurve:divisions:)
        public init(curve: TSWCurve3, divisions: Int) {
            super.init(geometry: RollerCoasterGeometry(curve.curve, divisions))
        }
    }

    @objc(TSWRollerCoasterLiftersGeometry)
    public final class TSWRollerCoasterLiftersGeometry: TSWGeometry {
        @objc(initWithCurve:divisions:)
        public init(curve: TSWCurve3, divisions: Int) {
            super.init(geometry: RollerCoasterLiftersGeometry(curve.curve, divisions))
        }
    }

    @objc(TSWRollerCoasterShadowGeometry)
    public final class TSWRollerCoasterShadowGeometry: TSWGeometry {
        @objc(initWithCurve:divisions:)
        public init(curve: TSWCurve3, divisions: Int) {
            super.init(geometry: RollerCoasterShadowGeometry(curve.curve, divisions))
        }
    }

    @objc(TSWSkyGeometry)
    public final class TSWSkyGeometry: TSWGeometry {
        public override init() {
            super.init(geometry: SkyGeometry())
        }
    }

    @objc(TSWTreesGeometry)
    public final class TSWTreesGeometry: TSWGeometry {
        @objc(initWithLandscape:)
        public init(landscape: TSWMesh) {
            super.init(geometry: TreesGeometry((landscape.object as? Mesh) ?? Mesh()))
        }
    }

    @objc(TSWTeapotGeometry)
    public final class TSWTeapotGeometry: TSWGeometry {
        public override init() {
            super.init(geometry: TeapotGeometry())
        }

        @objc(initWithSize:segments:bottom:lid:body:fitLid:blinn:)
        public init(size: Float, segments: Int, bottom: Bool, lid: Bool, body: Bool, fitLid: Bool, blinn: Bool) {
            super.init(
                geometry: TeapotGeometry(
                    size: size,
                    segments: segments,
                    bottom: bottom,
                    lid: lid,
                    body: body,
                    fitLid: fitLid,
                    blinn: blinn,
                )
            )
        }
    }
#endif
