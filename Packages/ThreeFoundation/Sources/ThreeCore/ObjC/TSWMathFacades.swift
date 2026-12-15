#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCore
    import ThreeMath

    @objc(TSWColorMapStop)
    public final class TSWColorMapStop: NSObject {
        var stop: ColorMapStop

        public override init() {
            stop = ColorMapStop(0, 0)
            super.init()
        }

        init(value: ColorMapStop) {
            stop = value
            super.init()
        }

        @objc(initWithValue:color:)
        public init(value: Float, color: Int) {
            stop = ColorMapStop(value, color)
            super.init()
        }

        @objc public var value: Float {
            get { stop.value }
            set { stop.value = newValue }
        }

        @objc public var color: Int {
            get { stop.color }
            set { stop.color = newValue }
        }

        @objc(copyStop:) @discardableResult
        public func copy(_ other: TSWColorMapStop) -> TSWColorMapStop {
            stop = other.stop
            return self
        }

        @objc public func clone() -> TSWColorMapStop {
            TSWColorMapStop(value: stop)
        }

        @objc(equals:)
        public func equals(_ other: TSWColorMapStop) -> Bool {
            stop == other.stop
        }
    }

    @objc(TSWColorMapKeywords)
    public final class TSWColorMapKeywords: NSObject {
        @objc public static var rainbow: [TSWColorMapStop] {
            ColorMapKeywords.rainbow.map { TSWColorMapStop(value: $0) }
        }

        @objc public static var cooltowarm: [TSWColorMapStop] {
            ColorMapKeywords.cooltowarm.map { TSWColorMapStop(value: $0) }
        }

        @objc public static var blackbody: [TSWColorMapStop] {
            ColorMapKeywords.blackbody.map { TSWColorMapStop(value: $0) }
        }

        @objc public static var grayscale: [TSWColorMapStop] {
            ColorMapKeywords.grayscale.map { TSWColorMapStop(value: $0) }
        }
    }

    @objc(TSWColorTransfer)
    public final class TSWColorTransfer: NSObject {
        let value: ColorTransfer
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = ColorTransfer(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .linear
                valid = false
            }
            super.init()
        }

        init(value: ColorTransfer) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWColorTransfer) -> Bool {
            value == other.value
        }

        @objc public static var linear: TSWColorTransfer { TSWColorTransfer(value: .linear) }
        @objc public static var srgb: TSWColorTransfer { TSWColorTransfer(value: .srgb) }
        @objc public static var linearTransfer: TSWColorTransfer { TSWColorTransfer(value: LinearTransfer) }
        @objc public static var srgbTransfer: TSWColorTransfer { TSWColorTransfer(value: SRGBTransfer) }
    }

    @objc(TSWColorSpace)
    public final class TSWColorSpace: NSObject {
        let value: ColorSpace

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            value = ColorSpace(rawValue: rawValue) ?? .custom(rawValue)
            super.init()
        }

        init(value: ColorSpace) {
            self.value = value
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isNoColorSpace: Bool { value == .noColorSpace }
        @objc public var isSRGB: Bool { value == .srgb }
        @objc public var isLinearSRGB: Bool { value == .srgbLinear }

        @objc(equals:)
        public func equals(_ other: TSWColorSpace) -> Bool {
            value == other.value
        }

        @objc public static var noColorSpace: TSWColorSpace { TSWColorSpace(value: NoColorSpace) }
        @objc public static var srgb: TSWColorSpace { TSWColorSpace(value: SRGBColorSpace) }
        @objc public static var srgbLinear: TSWColorSpace { TSWColorSpace(value: LinearSRGBColorSpace) }
        @objc public static var displayP3: TSWColorSpace { TSWColorSpace(value: DisplayP3ColorSpace) }
        @objc public static var linearDisplayP3: TSWColorSpace { TSWColorSpace(value: LinearDisplayP3ColorSpace) }
        @objc public static var linearRec2020: TSWColorSpace { TSWColorSpace(value: LinearRec2020ColorSpace) }
        @objc public static var extendedSRGB: TSWColorSpace { TSWColorSpace(value: ExtendedSRGBColorSpace) }
    }

    @objc(TSWColorSpaceDefinition)
    public final class TSWColorSpaceDefinition: NSObject {
        var value: ColorSpaceDefinition

        public override init() {
            value = ColorSpaceDefinition(
                primaries: [],
                whitePoint: [],
                transfer: .linear,
                toXYZ: Matrix3(),
                fromXYZ: Matrix3(),
                luminanceCoefficients: [],
            )
            super.init()
        }

        init(value: ColorSpaceDefinition) {
            self.value = value
            super.init()
        }

        @objc(initWithPrimaries:whitePoint:transfer:toXYZ:fromXYZ:luminanceCoefficients:)
        public init(
            primaries: [Float],
            whitePoint: [Float],
            transfer: TSWColorTransfer,
            toXYZ: TSWMatrix3,
            fromXYZ: TSWMatrix3,
            luminanceCoefficients: [Float],
        ) {
            value = ColorSpaceDefinition(
                primaries: primaries,
                whitePoint: whitePoint,
                transfer: transfer.value,
                toXYZ: toXYZ.value,
                fromXYZ: fromXYZ.value,
                luminanceCoefficients: luminanceCoefficients,
            )
            super.init()
        }

        @objc public var primaries: [Float] {
            get { value.primaries }
            set { value.primaries = newValue }
        }

        @objc public var whitePoint: [Float] {
            get { value.whitePoint }
            set { value.whitePoint = newValue }
        }

        @objc public var transfer: TSWColorTransfer {
            get { TSWColorTransfer(value: value.transfer) }
            set { value.transfer = newValue.value }
        }

        @objc public var toXYZ: TSWMatrix3 {
            get { TSWMatrix3(value: value.toXYZ) }
            set { value.toXYZ = newValue.value }
        }

        @objc public var fromXYZ: TSWMatrix3 {
            get { TSWMatrix3(value: value.fromXYZ) }
            set { value.fromXYZ = newValue.value }
        }

        @objc public var luminanceCoefficients: [Float] {
            get { value.luminanceCoefficients }
            set { value.luminanceCoefficients = newValue }
        }

        @objc public var hasWorkingColorSpaceConfig: Bool {
            value.workingColorSpaceConfig != nil
        }

        @objc public var workingColorSpaceUnpackColorSpace: TSWColorSpace? {
            get { value.workingColorSpaceConfig.map { TSWColorSpace(value: $0.unpackColorSpace) } }
            set {
                value.workingColorSpaceConfig = newValue.map {
                    ColorSpaceDefinition.WorkingColorSpaceConfig(unpackColorSpace: $0.value)
                }
            }
        }

        @objc public var hasOutputColorSpaceConfig: Bool {
            value.outputColorSpaceConfig != nil
        }

        @objc public var outputDrawingBufferColorSpace: TSWColorSpace? {
            get { value.outputColorSpaceConfig.map { TSWColorSpace(value: $0.drawingBufferColorSpace) } }
            set {
                if let newValue {
                    let mode = value.outputColorSpaceConfig?.toneMappingMode ?? "standard"
                    value.outputColorSpaceConfig = ColorSpaceDefinition.OutputColorSpaceConfig(
                        drawingBufferColorSpace: newValue.value,
                        toneMappingMode: mode,
                    )
                } else {
                    value.outputColorSpaceConfig = nil
                }
            }
        }

        @objc public var outputToneMappingMode: String? {
            get { value.outputColorSpaceConfig?.toneMappingMode }
            set {
                if let newValue {
                    let drawing = value.outputColorSpaceConfig?.drawingBufferColorSpace ?? SRGBColorSpace
                    value.outputColorSpaceConfig = ColorSpaceDefinition.OutputColorSpaceConfig(
                        drawingBufferColorSpace: drawing,
                        toneMappingMode: newValue,
                    )
                } else {
                    value.outputColorSpaceConfig = nil
                }
            }
        }

        @objc(setWorkingColorSpaceConfigWithUnpackColorSpace:)
        public func setWorkingColorSpaceConfig(unpackColorSpace: TSWColorSpace) {
            value.workingColorSpaceConfig = ColorSpaceDefinition.WorkingColorSpaceConfig(
                unpackColorSpace: unpackColorSpace.value
            )
        }

        @objc public func clearWorkingColorSpaceConfig() {
            value.workingColorSpaceConfig = nil
        }

        @objc(setOutputColorSpaceConfigWithDrawingBufferColorSpace:toneMappingMode:)
        public func setOutputColorSpaceConfig(drawingBufferColorSpace: TSWColorSpace, toneMappingMode: String) {
            value.outputColorSpaceConfig = ColorSpaceDefinition.OutputColorSpaceConfig(
                drawingBufferColorSpace: drawingBufferColorSpace.value,
                toneMappingMode: toneMappingMode,
            )
        }

        @objc public func clearOutputColorSpaceConfig() {
            value.outputColorSpaceConfig = nil
        }

        @objc(equals:)
        public func equals(_ other: TSWColorSpaceDefinition) -> Bool {
            value == other.value
        }

        @objc public static var displayP3: TSWColorSpaceDefinition {
            TSWColorSpaceDefinition(value: DisplayP3ColorSpaceImpl)
        }

        @objc public static var linearDisplayP3: TSWColorSpaceDefinition {
            TSWColorSpaceDefinition(value: LinearDisplayP3ColorSpaceImpl)
        }

        @objc public static var linearRec2020: TSWColorSpaceDefinition {
            TSWColorSpaceDefinition(value: LinearRec2020ColorSpaceImpl)
        }

        @objc public static var extendedSRGB: TSWColorSpaceDefinition {
            TSWColorSpaceDefinition(value: ExtendedSRGBColorSpaceImpl)
        }
    }

    @objc(TSWColorManagement)
    public final class TSWColorManagement: NSObject {
        @objc public static var enabled: Bool {
            get { ColorManagement.enabled }
            set { ColorManagement.enabled = newValue }
        }

        @objc public static var workingColorSpace: TSWColorSpace {
            get { TSWColorSpace(value: ColorManagement.workingColorSpace) }
            set { ColorManagement.workingColorSpace = newValue.value }
        }

        @objc public static var spaces: [String: TSWColorSpaceDefinition] {
            get {
                var result: [String: TSWColorSpaceDefinition] = [:]
                for (space, definition) in ColorManagement.spaces {
                    result[space.rawValue] = TSWColorSpaceDefinition(value: definition)
                }
                return result
            }
            set {
                var result: [ColorSpace: ColorSpaceDefinition] = [:]
                for (key, definition) in newValue {
                    let space = ColorSpace(rawValue: key) ?? .custom(key)
                    result[space] = definition.value
                }
                ColorManagement.spaces = result
            }
        }

        @objc(convertColor:sourceColorSpace:targetColorSpace:) @discardableResult
        public static func convert(
            _ color: TSWColor,
            sourceColorSpace: TSWColorSpace,
            targetColorSpace: TSWColorSpace,
        ) -> TSWColor {
            var working = color.value
            ColorManagement.convert(&working, sourceColorSpace.value, targetColorSpace.value)
            color.value = working
            return color
        }

        @objc(workingToColorSpace:targetColorSpace:) @discardableResult
        public static func workingToColorSpace(_ color: TSWColor, targetColorSpace: TSWColorSpace) -> TSWColor {
            var working = color.value
            ColorManagement.workingToColorSpace(&working, targetColorSpace.value)
            color.value = working
            return color
        }

        @objc(colorSpaceToWorking:sourceColorSpace:) @discardableResult
        public static func colorSpaceToWorking(_ color: TSWColor, sourceColorSpace: TSWColorSpace) -> TSWColor {
            var working = color.value
            ColorManagement.colorSpaceToWorking(&working, sourceColorSpace.value)
            color.value = working
            return color
        }

        @objc(getPrimariesForColorSpace:)
        public static func getPrimaries(_ colorSpace: TSWColorSpace) -> [Float] {
            ColorManagement.getPrimaries(colorSpace.value)
        }

        @objc(getTransferForColorSpace:)
        public static func getTransfer(_ colorSpace: TSWColorSpace) -> TSWColorTransfer {
            TSWColorTransfer(value: ColorManagement.getTransfer(colorSpace.value))
        }

        @objc(getToneMappingModeForColorSpace:)
        public static func getToneMappingMode(_ colorSpace: TSWColorSpace) -> String {
            ColorManagement.getToneMappingMode(colorSpace.value)
        }

        @objc(luminanceCoefficientsForColorSpace:target:) @discardableResult
        public static func getLuminanceCoefficients(_ colorSpace: TSWColorSpace, target: TSWVector3) -> TSWVector3 {
            var output = Vector3()
            _ = ColorManagement.getLuminanceCoefficients(&output, colorSpace.value)
            target.value = output
            return target
        }

        @objc(luminanceCoefficientsWithTarget:) @discardableResult
        public static func getLuminanceCoefficients(_ target: TSWVector3) -> TSWVector3 {
            var output = Vector3()
            _ = ColorManagement.getLuminanceCoefficients(&output)
            target.value = output
            return target
        }

        @objc(defineSpaces:)
        public static func define(_ colorSpaces: [String: TSWColorSpaceDefinition]) {
            var mapped: [ColorSpace: ColorSpaceDefinition] = [:]
            for (key, definition) in colorSpaces {
                mapped[ColorSpace(rawValue: key) ?? .custom(key)] = definition.value
            }
            ColorManagement.define(mapped)
        }

        @objc(getMatrixForSourceColorSpace:targetColorSpace:target:) @discardableResult
        public static func getMatrix(
            _ sourceColorSpace: TSWColorSpace,
            _ targetColorSpace: TSWColorSpace,
            target: TSWMatrix3,
        ) -> TSWMatrix3 {
            var matrix = target.value
            ColorManagement._getMatrix(&matrix, sourceColorSpace.value, targetColorSpace.value)
            target.value = matrix
            return target
        }

        @objc(getDrawingBufferColorSpaceForColorSpace:)
        public static func getDrawingBufferColorSpace(_ colorSpace: TSWColorSpace) -> TSWColorSpace {
            TSWColorSpace(value: ColorManagement._getDrawingBufferColorSpace(colorSpace.value))
        }

        @objc public static func getUnpackColorSpace() -> TSWColorSpace {
            TSWColorSpace(value: ColorManagement._getUnpackColorSpace())
        }

        @objc(getUnpackColorSpaceForColorSpace:)
        public static func getUnpackColorSpace(_ colorSpace: TSWColorSpace) -> TSWColorSpace {
            TSWColorSpace(value: ColorManagement._getUnpackColorSpace(colorSpace.value))
        }
    }

    @objc(TSWCoordinateSystem)
    public final class TSWCoordinateSystem: NSObject {
        let value: CoordinateSystem
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: Int) {
            if let resolved = CoordinateSystem(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .standard
                valid = false
            }
            super.init()
        }

        init(value: CoordinateSystem) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: Int { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWCoordinateSystem) -> Bool {
            value == other.value
        }

        @objc public static var standard: TSWCoordinateSystem { TSWCoordinateSystem(value: .standard) }
        @objc public static var metal: TSWCoordinateSystem { TSWCoordinateSystem(value: .metal) }
    }

    @objc(TSWEulerOrder)
    public final class TSWEulerOrder: NSObject {
        let value: EulerOrder
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = EulerOrder(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .xyz
                valid = false
            }
            super.init()
        }

        init(value: EulerOrder) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWEulerOrder) -> Bool {
            value == other.value
        }

        @objc public static var xyz: TSWEulerOrder { TSWEulerOrder(value: .xyz) }
        @objc public static var yxz: TSWEulerOrder { TSWEulerOrder(value: .yxz) }
        @objc public static var zxy: TSWEulerOrder { TSWEulerOrder(value: .zxy) }
        @objc public static var zyx: TSWEulerOrder { TSWEulerOrder(value: .zyx) }
        @objc public static var yzx: TSWEulerOrder { TSWEulerOrder(value: .yzx) }
        @objc public static var xzy: TSWEulerOrder { TSWEulerOrder(value: .xzy) }
    }

    @objc(TSWInterpolantEnding)
    public final class TSWInterpolantEnding: NSObject {
        let value: InterpolantEnding
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: Int) {
            if let resolved = InterpolantEnding(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .zeroCurvature
                valid = false
            }
            super.init()
        }

        init(value: InterpolantEnding) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: Int { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWInterpolantEnding) -> Bool {
            value == other.value
        }

        @objc public static var zeroCurvature: TSWInterpolantEnding { TSWInterpolantEnding(value: .zeroCurvature) }
        @objc public static var zeroSlope: TSWInterpolantEnding { TSWInterpolantEnding(value: .zeroSlope) }
        @objc public static var wrapAround: TSWInterpolantEnding { TSWInterpolantEnding(value: .wrapAround) }
        @objc public static var zeroCurvatureEnding: TSWInterpolantEnding {
            TSWInterpolantEnding(value: ZeroCurvatureEnding)
        }
        @objc public static var zeroSlopeEnding: TSWInterpolantEnding { TSWInterpolantEnding(value: ZeroSlopeEnding) }
        @objc public static var wrapAroundEnding: TSWInterpolantEnding { TSWInterpolantEnding(value: WrapAroundEnding) }
    }

    @objc(TSWInterpolant)
    public final class TSWInterpolant: NSObject {
        var value: any Interpolant

        public override init() {
            value = LinearInterpolant([0, 1], [0, 1], 1)
            super.init()
        }

        init(value: any Interpolant) {
            self.value = value
            super.init()
        }

        @objc(initWithParameterPositions:sampleValues:sampleSize:)
        public init(parameterPositions: [Float], sampleValues: [Float], sampleSize: Int) {
            value = LinearInterpolant(parameterPositions, sampleValues, sampleSize)
            super.init()
        }

        @objc(initWithLinearInterpolant:)
        public init(linearInterpolant: TSWLinearInterpolant) {
            value = linearInterpolant.value
            super.init()
        }

        @objc(initWithCubicInterpolant:)
        public init(cubicInterpolant: TSWCubicInterpolant) {
            value = cubicInterpolant.value
            super.init()
        }

        @objc(initWithDiscreteInterpolant:)
        public init(discreteInterpolant: TSWDiscreteInterpolant) {
            value = discreteInterpolant.value
            super.init()
        }

        @objc(initWithQuaternionLinearInterpolant:)
        public init(quaternionLinearInterpolant: TSWQuaternionLinearInterpolant) {
            value = quaternionLinearInterpolant.value
            super.init()
        }

        @objc public var parameterPositions: [Float] {
            get { value.parameterPositions }
            set { value.parameterPositions = newValue }
        }

        @objc public var cachedIndex: Int {
            get { value._cachedIndex }
            set { value._cachedIndex = newValue }
        }

        @objc public var resultBuffer: [Float] {
            get { value.resultBuffer }
            set { value.resultBuffer = newValue }
        }

        @objc public var sampleValues: [Float] {
            get { value.sampleValues }
            set { value.sampleValues = newValue }
        }

        @objc public var valueSize: Int {
            get { value.valueSize }
            set { value.valueSize = newValue }
        }

        @objc public var settings: TSWInterpolantSettings? {
            get {
                guard let settings = value.settings else { return nil }
                let wrapper = TSWInterpolantSettings()
                wrapper.value = settings
                return wrapper
            }
            set { value.settings = newValue?.value }
        }

        @objc public var defaultSettings: TSWInterpolantSettings {
            let wrapper = TSWInterpolantSettings()
            wrapper.value = value.DefaultSettings_
            return wrapper
        }

        @objc public func getSettings() -> TSWInterpolantSettings {
            let wrapper = TSWInterpolantSettings()
            wrapper.value = value.getSettings_()
            return wrapper
        }

        @objc(evaluate:) @discardableResult
        public func evaluate(_ t: Float) -> [Float] {
            value.evaluate(t)
        }

        @objc(copySampleValueAtIndex:) @discardableResult
        public func copySampleValue(_ index: Int) -> [Float] {
            value.copySampleValue_(index)
        }

        @objc(interpolateWithI1:t0:t:t1:) @discardableResult
        public func interpolate(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float] {
            value.interpolate_(i1, t0, t, t1)
        }

        @objc(intervalChangedWithI1:t0:t1:)
        public func intervalChanged(_ i1: Int, _ t0: Float, _ t1: Float) {
            value.intervalChanged_(i1, t0, t1)
        }
    }

    private struct DefaultCameraMatrixSource: CameraMatrixSource {
        var matrixWorldInverse = Matrix4()
        var projectionMatrix = Matrix4()
        var projectionMatrixInverse = Matrix4()
        var matrixWorld = Matrix4()
    }

    private struct ExplicitCameraMatrixSource: CameraMatrixSource {
        var matrixWorldInverse: Matrix4
        var projectionMatrix: Matrix4
        var projectionMatrixInverse: Matrix4
        var matrixWorld: Matrix4
        var coordinateSystem: CoordinateSystem
        var reversedDepth: Bool
    }

    @objc(TSWCameraMatrixSource)
    public final class TSWCameraMatrixSource: NSObject {
        let value: any CameraMatrixSource

        public override init() {
            value = DefaultCameraMatrixSource()
            super.init()
        }

        init(value: any CameraMatrixSource) {
            self.value = value
            super.init()
        }

        @objc(initWithPerspectiveCamera:)
        public convenience init(perspectiveCamera: TSWPerspectiveCamera) {
            self.init(value: perspectiveCamera.camera as any CameraMatrixSource)
        }

        @objc(initWithOrthographicCamera:)
        public convenience init(orthographicCamera: TSWOrthographicCamera) {
            self.init(value: orthographicCamera.object as! OrthographicCamera as any CameraMatrixSource)
        }

        @objc(
            initWithMatrixWorld:
            matrixWorldInverse:
            projectionMatrix:
            projectionMatrixInverse:
            coordinateSystem:
            reversedDepth:
        )
        public init(
            matrixWorld: TSWMatrix4,
            matrixWorldInverse: TSWMatrix4,
            projectionMatrix: TSWMatrix4,
            projectionMatrixInverse: TSWMatrix4,
            coordinateSystem: TSWCoordinateSystem,
            reversedDepth: Bool,
        ) {
            value = ExplicitCameraMatrixSource(
                matrixWorldInverse: matrixWorldInverse.value,
                projectionMatrix: projectionMatrix.value,
                projectionMatrixInverse: projectionMatrixInverse.value,
                matrixWorld: matrixWorld.value,
                coordinateSystem: coordinateSystem.value,
                reversedDepth: reversedDepth,
            )
            super.init()
        }

        @objc public var matrixWorldInverse: TSWMatrix4 { TSWMatrix4(value: value.matrixWorldInverse) }
        @objc public var projectionMatrix: TSWMatrix4 { TSWMatrix4(value: value.projectionMatrix) }
        @objc public var projectionMatrixInverse: TSWMatrix4 { TSWMatrix4(value: value.projectionMatrixInverse) }
        @objc public var matrixWorld: TSWMatrix4 { TSWMatrix4(value: value.matrixWorld) }
        @objc public var coordinateSystem: TSWCoordinateSystem {
            TSWCoordinateSystem(value: value.coordinateSystem)
        }
        @objc public var reversedDepth: Bool { value.reversedDepth }
    }

    @objc(TSWArrayCameraSource)
    public final class TSWArrayCameraSource: NSObject {
        let cameraSources: [TSWCameraMatrixSource]

        @objc(initWithCameraSources:)
        public init(cameraSources: [TSWCameraMatrixSource]) {
            self.cameraSources = cameraSources
            super.init()
        }

        public override init() {
            cameraSources = []
            super.init()
        }

        @objc public var cameraCount: Int { cameraSources.count }

        @objc(cameraSourceAtIndex:)
        public func cameraSource(at index: Int) -> TSWCameraMatrixSource? {
            guard index >= 0 && index < cameraSources.count else { return nil }
            return cameraSources[index]
        }

        var arrayCameraSource: any ArrayCameraSource {
            ArrayCameraSourceAdapter(sources: cameraSources.map { $0.value })
        }
    }

    private struct ArrayCameraSourceAdapter: ArrayCameraSource {
        let sources: [any CameraMatrixSource]
        var cameraSources: [any CameraMatrixSource] { sources }
    }

    private struct DefaultBufferAttributeReadable: BufferAttributeReadable {
        var count: Int { 0 }
        func getX(_ index: Int) -> Float { 0 }
        func getY(_ index: Int) -> Float { 0 }
        func getZ(_ index: Int) -> Float { 0 }
        func getW(_ index: Int) -> Float { 0 }
    }

    @objc(TSWBufferAttributeReadable)
    public final class TSWBufferAttributeReadable: NSObject {
        let value: any BufferAttributeReadable

        public override init() {
            value = DefaultBufferAttributeReadable()
            super.init()
        }

        init(value: any BufferAttributeReadable) {
            self.value = value
            super.init()
        }

        @objc(initWithBufferAttribute:)
        public convenience init(bufferAttribute: TSWBufferAttribute) {
            self.init(value: bufferAttribute.attribute as any BufferAttributeReadable)
        }

        @objc public var count: Int { value.count }
        @objc(getXAtIndex:) public func getX(_ index: Int) -> Float { value.getX(index) }
        @objc(getYAtIndex:) public func getY(_ index: Int) -> Float { value.getY(index) }
        @objc(getZAtIndex:) public func getZ(_ index: Int) -> Float { value.getZ(index) }
        @objc(getWAtIndex:) public func getW(_ index: Int) -> Float { value.getW(index) }
    }

    private struct EmptyObject3DBoundsSource: Object3DBoundsSource {
        var matrixWorld: Matrix4 { Matrix4() }
    }

    @objc(TSWObject3DBoundsSource)
    public final class TSWObject3DBoundsSource: NSObject {
        let value: any Object3DBoundsSource

        public override init() {
            value = EmptyObject3DBoundsSource()
            super.init()
        }

        init(value: any Object3DBoundsSource) {
            self.value = value
            super.init()
        }

        @objc(initWithObject:)
        public convenience init(object: TSWObject3D) {
            self.init(value: object.object as any Object3DBoundsSource)
        }

        @objc public var matrixWorld: TSWMatrix4 { TSWMatrix4(value: value.matrixWorld) }
        @objc public var boundsIsMesh: Bool { value.boundsIsMesh }
        @objc public var boundsIsInstancedMesh: Bool { value.boundsIsInstancedMesh }
        @objc public var boundsIsBatchedMesh: Bool { value.boundsIsBatchedMesh }
        @objc public var boundsBoundingBox: TSWBox3? { value.boundsBoundingBox.map { TSWBox3(value: $0) } }
        @objc public var boundsGeometryBoundingBox: TSWBox3? {
            value.boundsGeometryBoundingBox.map { TSWBox3(value: $0) }
        }
        @objc public var boundsBoundingSphere: TSWSphere? {
            value.boundsBoundingSphere.map { TSWSphere(value: $0) }
        }
        @objc public var boundsGeometryBoundingSphere: TSWSphere? {
            value.boundsGeometryBoundingSphere.map { TSWSphere(value: $0) }
        }
        @objc public var boundsPositionAttribute: TSWBufferAttributeReadable? {
            value.boundsPositionAttribute.map { TSWBufferAttributeReadable(value: $0) }
        }
        @objc public var boundsChildren: [TSWObject3DBoundsSource] {
            value.boundsChildren.map { TSWObject3DBoundsSource(value: $0) }
        }

        @objc(updateBoundsWorldMatrix:updateChildren:)
        public func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool) {
            value.updateBoundsWorldMatrix(updateParents, updateChildren)
        }

        @objc(boundsVertexPosition:target:) @discardableResult
        public func boundsVertexPosition(_ index: Int, target: TSWVector3) -> TSWVector3 {
            var output = Vector3()
            value.boundsVertexPosition(index, &output)
            target.value = output
            return target
        }
    }

    private struct SimpleSpriteFrustumSource: SpriteFrustumSource {
        var center: Vector2
        var matrixWorld: Matrix4
    }

    @objc(TSWSpriteFrustumSource)
    public final class TSWSpriteFrustumSource: NSObject {
        let value: any SpriteFrustumSource

        public override init() {
            value = SimpleSpriteFrustumSource(center: Vector2(), matrixWorld: Matrix4())
            super.init()
        }

        init(value: any SpriteFrustumSource) {
            self.value = value
            super.init()
        }

        @objc(initWithSprite:)
        public convenience init(sprite: TSWSprite) {
            self.init(value: sprite.object as! Sprite as any SpriteFrustumSource)
        }

        @objc(initWithCenter:matrixWorld:)
        public init(center: TSWVector2, matrixWorld: TSWMatrix4) {
            value = SimpleSpriteFrustumSource(center: center.value, matrixWorld: matrixWorld.value)
            super.init()
        }

        @objc public var center: TSWVector2 { TSWVector2(value: value.center) }
        @objc public var matrixWorld: TSWMatrix4 { TSWMatrix4(value: value.matrixWorld) }
    }

    @objc(TSWFrustumArray)
    public final class TSWFrustumArray: NSObject {
        var value: FrustumArray

        public override init() {
            value = FrustumArray()
            super.init()
        }

        @objc public var coordinateSystem: TSWCoordinateSystem {
            get { TSWCoordinateSystem(value: value.coordinateSystem) }
            set { value.coordinateSystem = newValue.value }
        }

        @objc(setFromArrayCamera:) @discardableResult
        public func setFromArrayCamera(_ cameraArray: TSWArrayCameraSource) -> TSWFrustumArray {
            value.setFromArrayCamera(cameraArray.arrayCameraSource)
            return self
        }

        @objc(getFrustumAtIndex:)
        public func getFrustum(_ index: Int) -> TSWFrustum? {
            guard let frustum = value.getFrustum(index) else { return nil }
            let wrapper = TSWFrustum()
            wrapper.value = frustum
            return wrapper
        }

        @objc(intersectsObject:)
        public func intersectsObject(_ object: TSWObject3DBoundsSource) -> Bool {
            value.intersectsObject(object.value)
        }

        @objc(intersectsSprite:)
        public func intersectsSprite(_ sprite: TSWSpriteFrustumSource) -> Bool {
            value.intersectsSprite(sprite.value)
        }

        @objc(intersectsSphere:)
        public func intersectsSphere(_ sphere: TSWSphere) -> Bool {
            value.intersectsSphere(sphere.value)
        }

        @objc(intersectsBox:)
        public func intersectsBox(_ box: TSWBox3) -> Bool {
            value.intersectsBox(box.value)
        }

        @objc(containsPoint:)
        public func containsPoint(_ point: TSWVector3) -> Bool {
            value.containsPoint(point.value)
        }

        @objc(copy:) @discardableResult
        public func copy(_ source: TSWFrustumArray) -> TSWFrustumArray {
            value.copy(source.value)
            return self
        }

        @objc public func clone() -> TSWFrustumArray {
            let copy = TSWFrustumArray()
            copy.value = value.clone()
            return copy
        }

        @objc(equals:)
        public func equals(_ other: TSWFrustumArray) -> Bool {
            value == other.value
        }
    }
#endif
