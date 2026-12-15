#if THREE_SWIFT_OBJC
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

    @objc(TSWCarGeneratorCar)
    public final class TSWCarGeneratorCar: NSObject {
        var value: CarGenerator.Car
        public override init() {
            value = CarGenerator.Car(color: Color(0xffffff))
            super.init()
        }
        @objc(initWithColor:matrix:) public init(color: TSWColor, matrix: TSWMatrix4) {
            value = CarGenerator.Car(color: color.value, matrix: matrix.value)
            super.init()
        }
        @objc public var color: TSWColor {
            get { TSWColor(value: value.color) }
            set { value.color = newValue.value }
        }
        @objc public var matrix: TSWMatrix4 {
            get {
                let m = TSWMatrix4(value: value.matrix)
                return m
            }
            set { value.matrix = newValue.value }
        }
    }

    @objc(TSWCarGenerator)
    public final class TSWCarGenerator: NSObject {
        let value = CarGenerator()
        public override init() { super.init() }
        @objc public static var taxiColor: Int { CarGenerator.taxiColor }
        @objc(build:) public func build(_ cars: [TSWCarGeneratorCar]) -> TSWGroup {
            TSWGroup(group: value.build(cars.map(\.value)))
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
