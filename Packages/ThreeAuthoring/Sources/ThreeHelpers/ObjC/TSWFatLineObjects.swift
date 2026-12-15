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

    @objc(TSWLineMaterial)
    public final class TSWLineMaterial: NSObject {
        let value = LineMaterial()
        public override init() { super.init() }
        @objc public var linewidth: Float {
            get { value.linewidth }
            set { value.linewidth = newValue }
        }
        @objc public var worldUnits: Bool {
            get { value.worldUnits }
            set { value.worldUnits = newValue }
        }
        @objc public var dashed: Bool {
            get { value.dashed }
            set { value.dashed = newValue }
        }
        @objc public var dashScale: Float {
            get { value.dashScale }
            set { value.dashScale = newValue }
        }
        @objc public var dashSize: Float {
            get { value.dashSize }
            set { value.dashSize = newValue }
        }
        @objc public var gapSize: Float {
            get { value.gapSize }
            set { value.gapSize = newValue }
        }
        @objc public var dashOffset: Float {
            get { value.dashOffset }
            set { value.dashOffset = newValue }
        }
        @objc public var alphaToCoverage: Bool {
            get { value.alphaToCoverage }
            set { value.alphaToCoverage = newValue }
        }
        @objc public var opacity: Float {
            get { value.opacity }
            set { value.opacity = newValue }
        }
        @objc public var color: TSWColor {
            get { TSWColor(value: value.color) }
            set { value.color = newValue.value }
        }
        @objc public var resolution: TSWVector2 { TSWVector2(value: value.resolution) }
    }

    @objc(TSWLineSegments2)
    public final class TSWLineSegments2: TSWObject3D {
        private var fat: LineSegments2 { object as! LineSegments2 }
        public override init() { super.init(object: LineSegments2()) }
        @objc(initWithMaterial:) public init(material: TSWLineMaterial) {
            super.init(object: LineSegments2(geometry: LineSegmentsGeometry(), material: material.value))
        }
        @objc public var isLineSegments2: Bool { fat.isLineSegments2 }
        @objc(setPositions:) public func setPositions(_ positions: [Float]) { fat.setPositions(positions) }
        @objc(setColors:) public func setColors(_ colors: [Float]) { fat.setColors(colors) }
        @objc public func computeLineDistances() { fat.computeLineDistances() }
        @objc public var lineDistances: [Float] { fat.lineDistances }
    }

    @objc(TSWLine2)
    public final class TSWLine2: TSWObject3D {
        private var line: Line2 { object as! Line2 }
        public override init() { super.init(object: Line2()) }
        @objc(initWithMaterial:) public init(material: TSWLineMaterial) {
            super.init(object: Line2(geometry: LineGeometry(), material: material.value))
        }
        @objc public var isLine2: Bool { line.isLine2 }
        @objc(setPositions:) public func setPositions(_ positions: [Float]) { line.setPositions(positions) }
        @objc(setColors:) public func setColors(_ colors: [Float]) { line.setColors(colors) }
        @objc public var lineDistances: [Float] { line.lineDistances }
    }

    @objc(TSWWireframe)
    public final class TSWWireframe: TSWObject3D {
        private var wire: Wireframe { object as! Wireframe }
        public override init() { super.init(object: Wireframe()) }
        @objc(initWithGeometry:material:) public init(geometry: TSWGeometry, material: TSWLineMaterial) {
            super.init(object: Wireframe(geometry: geometry.geometry, material: material.value))
        }
        @objc public var isWireframe: Bool { wire.isWireframe }
        @objc(setPositions:) public func setPositions(_ positions: [Float]) { wire.setPositions(positions) }
        @objc(setColors:) public func setColors(_ colors: [Float]) { wire.setColors(colors) }
    }
#endif
