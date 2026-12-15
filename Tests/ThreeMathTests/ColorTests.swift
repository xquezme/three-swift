import CoreGraphics
import Foundation
import Testing

@_spi(ThreeSwiftInternal) @testable import ThreeMath

@Suite("Color")
struct ColorTests {
    @Test("Instancing")
    func instancing() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            #expect(c.r != 0)
            #expect(c.g != 0)
            #expect(c.b != 0)

            c = Color(1, 1, 1)
            #expect(c.r == 1)
            #expect(c.g == 1)
            #expect(c.b == 1)
        }
    }

    @Test("Color.NAMES")
    func colorNames() {
        TestSupportSupport.withColorManagement(false) {
            #expect(Color.NAMES["aliceblue"] == 0xF0F8FF)
        }
    }

    @Test("isColor")
    func isColor() {
        TestSupportSupport.withColorManagement(false) {
            let a = Color()
            #expect(a.isColor)
        }
    }

    @Test("set")
    func set() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color()
            let b = Color(0.5, 0, 0)
            let c = Color(0xFF0000)
            let d = Color(0, 1.0, 0)
            let e = Color(0.5, 0.5, 0.5)

            a.set(b)
            #expect(a.equals(b))

            a.set(0xFF0000)
            #expect(a.equals(c))

            a.set("rgb(0,255,0)")
            #expect(a.equals(d))

            a.set(0.5, 0.5, 0.5)
            #expect(a.equals(e))
        }
    }

    @Test("setScalar")
    func setScalar() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setScalar(0.5)
            #expect(c.r == 0.5)
            #expect(c.g == 0.5)
            #expect(c.b == 0.5)
        }
    }

    @Test("setHex")
    func setHex() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setHex(0xFA8072)
            #expect(c.getHex() == 0xFA8072)
            #expect(c.r == Float(0xFA) / 0xFF)
            #expect(c.g == Float(0x80) / 0xFF)
            #expect(c.b == Float(0x72) / 0xFF)
        }
    }

    @Test("setRGB")
    func setRGB() {
        TestSupportSupport.withColorManagement(true) {
            var c = Color()

            c.setRGB(0.3, 0.5, 0.7)
            TestSupportSupport.expectClose(c.r, 0.3)
            TestSupportSupport.expectClose(c.g, 0.5)
            TestSupportSupport.expectClose(c.b, 0.7)

            c.setRGB(0.3, 0.5, 0.7, SRGBColorSpace)
            #expect(ColorTestsPrivateSupport.fixed3(c.r) == "0.073")
            #expect(ColorTestsPrivateSupport.fixed3(c.g) == "0.214")
            #expect(ColorTestsPrivateSupport.fixed3(c.b) == "0.448")
        }
    }

    @Test("setHSL")
    func setHSL() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            var hsl = Color.HSL()
            c.setHSL(0.75, 1.0, 0.25)
            c.getHSL(&hsl)

            TestSupportSupport.expectClose(hsl.h, 0.75)
            TestSupportSupport.expectClose(hsl.s, 1.00)
            TestSupportSupport.expectClose(hsl.l, 0.25)
        }
    }

    @Test("setStyle")
    func setStyle() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color()

            var b = Color(8 / 255, 25 / 255, 178 / 255)
            a.setStyle("rgb(8,25,178)")
            #expect(a.equals(b))

            b = Color(8 / 255, 25 / 255, 178 / 255)
            a.setStyle("rgba(8,25,178,200)")
            #expect(a.equals(b))

            var hsl = Color.HSL()
            a.setStyle("hsl(270,50%,75%)")
            a.getHSL(&hsl)
            TestSupportSupport.expectClose(hsl.h, 0.75)
            TestSupportSupport.expectClose(hsl.s, 0.5)
            TestSupportSupport.expectClose(hsl.l, 0.75)

            hsl = Color.HSL()
            a.setStyle("hsl(270,50%,75%)")
            a.getHSL(&hsl)
            TestSupportSupport.expectClose(hsl.h, 0.75)
            TestSupportSupport.expectClose(hsl.s, 0.5)
            TestSupportSupport.expectClose(hsl.l, 0.75)

            a.setStyle("#F8A")
            #expect(a.r == Float(0xFF) / 255)
            #expect(a.g == Float(0x88) / 255)
            #expect(a.b == Float(0xAA) / 255)

            a.setStyle("#F8ABC1")
            #expect(a.r == Float(0xF8) / 255)
            #expect(a.g == Float(0xAB) / 255)
            #expect(a.b == Float(0xC1) / 255)

            a.setStyle("aliceblue")
            #expect(a.r == Float(0xF0) / 255)
            #expect(a.g == Float(0xF8) / 255)
            #expect(a.b == Float(0xFF) / 255)
        }
    }

    @Test("setColorName")
    func setColorName() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            let res = c.setColorName("aliceblue")
            #expect(c.getHex() == 0xF0F8FF)
            #expect(c == res)
        }
    }

    @Test("clone")
    func clone() {
        TestSupportSupport.withColorManagement(false) {
            let c = Color("teal")
            let c2 = c.clone()
            #expect(c2.getHex() == 0x008080)
        }
    }

    @Test("copy")
    func copy() {
        TestSupportSupport.withColorManagement(false) {
            let a = Color("teal")
            var b = Color()
            b.copy(a)
            #expect(b.r == 0)
            #expect(b.g == Float(0x80) / 255)
            #expect(b.b == Float(0x80) / 255)
        }
    }

    @Test("copySRGBToLinear")
    func copySRGBToLinear() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            var c2 = Color()
            c2.setRGB(0.3, 0.5, 0.9)
            c.copySRGBToLinear(c2)
            TestSupportSupport.expectClose(c.r, 0.07323895587043372)
            TestSupportSupport.expectClose(c.g, 0.2140411404715882)
            TestSupportSupport.expectClose(c.b, 0.7874122893910657)
        }
    }

    @Test("copyLinearToSRGB")
    func copyLinearToSRGB() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            var c2 = Color()
            c2.setRGB(0.09, 0.25, 0.81)
            c.copyLinearToSRGB(c2)
            TestSupportSupport.expectClose(c.r, 0.33183623133043544)
            TestSupportSupport.expectClose(c.g, 0.5371042026626895)
            TestSupportSupport.expectClose(c.b, 0.9113219120642658)
        }
    }

    @Test("convertSRGBToLinear")
    func convertSRGBToLinear() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setRGB(0.3, 0.5, 0.9)
            c.convertSRGBToLinear()
            TestSupportSupport.expectClose(c.r, 0.07323895587043372)
            TestSupportSupport.expectClose(c.g, 0.2140411404715882)
            TestSupportSupport.expectClose(c.b, 0.7874122893910657)
        }
    }

    @Test("convertLinearToSRGB")
    func convertLinearToSRGB() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setRGB(4, 9, 16)
            c.convertLinearToSRGB()
            TestSupportSupport.expectClose(c.r, 1.8247789223497013)
            TestSupportSupport.expectClose(c.g, 2.5804036531727284)
            TestSupportSupport.expectClose(c.b, 3.294354309867492)
        }
    }

    @Test("getHex")
    func getHex() {
        TestSupportSupport.withColorManagement(false) {
            let c = Color("red")
            #expect(c.getHex() == 0xFF0000)
        }
    }

    @Test("getHexString")
    func getHexString() {
        TestSupportSupport.withColorManagement(false) {
            let c = Color("tomato")
            #expect(c.getHexString() == "ff6347")
        }
    }

    @Test("getHSL")
    func getHSL() {
        TestSupportSupport.withColorManagement(false) {
            let c = Color(0x80ffff)
            var hsl = Color.HSL()
            c.getHSL(&hsl)

            #expect(abs(hsl.h - 0.5) <= eps)
            #expect(abs(hsl.s - 1.0) <= eps)
            #expect((hsl.l * 100).rounded() / 100 == 0.75)
        }
    }

    @Test("getRGB")
    func getRGB() {
        TestSupportSupport.withColorManagement(true) {
            let c = Color("plum")
            var t = Color()

            c.getRGB(&t)
            #expect(ColorTestsPrivateSupport.fixed3(t.r) == "0.723")
            #expect(ColorTestsPrivateSupport.fixed3(t.g) == "0.352")
            #expect(ColorTestsPrivateSupport.fixed3(t.b) == "0.723")

            c.getRGB(&t, SRGBColorSpace)
            #expect(ColorTestsPrivateSupport.fixed3(t.r) == ColorTestsPrivateSupport.fixed3(Float(221) / 255))
            #expect(ColorTestsPrivateSupport.fixed3(t.g) == ColorTestsPrivateSupport.fixed3(Float(160) / 255))
            #expect(ColorTestsPrivateSupport.fixed3(t.b) == ColorTestsPrivateSupport.fixed3(Float(221) / 255))
        }
    }

    @Test("getStyle")
    func getStyle() {
        TestSupportSupport.withColorManagement(true) {
            let c = Color("plum")
            #expect(c.getStyle() == "rgb(221,160,221)")
        }
    }

    @Test("offsetHSL")
    func offsetHSL() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color("hsl(120,50%,50%)")
            let b = Color(0.36, 0.84, 0.648)

            a.offsetHSL(0.1, 0.1, 0.1)
            #expect(abs(a.r - b.r) <= eps)
            #expect(abs(a.g - b.g) <= eps)
            #expect(abs(a.b - b.b) <= eps)
        }
    }

    @Test("add")
    func add() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color(0x0000FF)
            let b = Color(0xFF0000)
            let c = Color(0xFF00FF)

            a.add(b)
            #expect(a.equals(c))
        }
    }

    @Test("addColors")
    func addColors() {
        TestSupportSupport.withColorManagement(false) {
            let a = Color(0x0000FF)
            let b = Color(0xFF0000)
            let c = Color(0xFF00FF)
            var d = Color()

            d.addColors(a, b)
            #expect(d.equals(c))
        }
    }

    @Test("addScalar")
    func addScalar() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color(0.1, 0.0, 0.0)
            let b = Color(0.6, 0.5, 0.5)

            a.addScalar(0.5)
            #expect(a.equals(b))
        }
    }

    @Test("sub")
    func sub() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color(0x0000CC)
            let b = Color(0xFF0000)
            let c = Color(0x0000AA)

            a.sub(b)
            #expect(a.getHex() == 0xCC)

            a.sub(c)
            #expect(a.getHex() == 0x22)
        }
    }

    @Test("multiply")
    func multiply() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color(1, 0, 0.5)
            let b = Color(0.5, 1, 0.5)
            let c = Color(0.5, 0, 0.25)

            a.multiply(b)
            #expect(a.equals(c))
        }
    }

    @Test("multiplyScalar")
    func multiplyScalar() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color(0.25, 0, 0.5)
            let b = Color(0.5, 0, 1)

            a.multiplyScalar(2)
            #expect(a.equals(b))
        }
    }

    @Test("lerp")
    func lerp() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            let c2 = Color()
            c.setRGB(0, 0, 0)
            c.lerp(c2, 0.2)
            TestSupportSupport.expectClose(c.r, 0.2)
            TestSupportSupport.expectClose(c.g, 0.2)
            TestSupportSupport.expectClose(c.b, 0.2)
        }
    }

    @Test("equals")
    func equals() {
        TestSupportSupport.withColorManagement(false) {
            let a = Color(0.5, 0.0, 1.0)
            let b = Color(0.5, 1.0, 0.0)

            #expect(a.r == b.r)
            #expect(a.g != b.g)
            #expect(a.b != b.b)

            #expect(!a.equals(b))
            #expect(!b.equals(a))

            var c = a
            c.copy(b)
            #expect(c.r == b.r)
            #expect(c.g == b.g)
            #expect(c.b == b.b)
            #expect(c.equals(b))
            #expect(b.equals(c))
        }
    }

    @Test("fromArray")
    func fromArray() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color()
            let array: [Float] = [0.5, 0.6, 0.7, 0, 1, 0]

            a.fromArray(array)
            #expect(a.r == 0.5)
            #expect(a.g == 0.6)
            #expect(a.b == 0.7)

            a.fromArray(array, 3)
            #expect(a.r == 0)
            #expect(a.g == 1)
            #expect(a.b == 0)
        }
    }

    @Test("toArray")
    func toArray() {
        TestSupportSupport.withColorManagement(false) {
            let r: Float = 0.5
            let g: Float = 1.0
            let b: Float = 0.0
            let a = Color(r, g, b)

            var array = a.toArray()
            #expect(array[0] == r)
            #expect(array[1] == g)
            #expect(array[2] == b)

            array = []
            a.toArray(&array)
            #expect(array[0] == r)
            #expect(array[1] == g)
            #expect(array[2] == b)

            array = []
            a.toArray(&array, 1)
            #expect(array.count == 4)
            #expect(array[0] == 0)
            #expect(array[1] == r)
            #expect(array[2] == g)
            #expect(array[3] == b)
        }
    }

    @Test("toJSON")
    func toJSON() {
        TestSupportSupport.withColorManagement(false) {
            let a = Color(0.0, 0.0, 0.0)
            let b = Color(0.0, 0.5, 0.0)
            let c = Color(1.0, 0.0, 0.0)
            let d = Color(1.0, 1.0, 1.0)

            #expect(a.toJSON() == 0x000000)
            #expect(b.toJSON() == 0x008000)
            #expect(c.toJSON() == 0xFF0000)
            #expect(d.toJSON() == 0xFFFFFF)
        }
    }

    @Test("copyHex")
    func copyHex() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            let c2 = Color(0xF5FFFA)
            c.copy(c2)
            #expect(c.getHex() == c2.getHex())
        }
    }

    @Test("copyColorString")
    func copyColorString() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            let c2 = Color("ivory")
            c.copy(c2)
            #expect(c.getHex() == c2.getHex())
        }
    }

    @Test("setWithNum")
    func setWithNum() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.set(0xFF0000)
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setWithString")
    func setWithString() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.set("silver")
            #expect(c.getHex() == 0xC0C0C0)
        }
    }

    @Test("setStyleRGBRed")
    func setStyleRGBRed() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb(255,0,0)")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBARed")
    func setStyleRGBARed() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba(255,0,0,0.5)")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBRedWithSpaces")
    func setStyleRGBRedWithSpaces() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb( 255 , 0,   0 )")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBARedWithSpaces")
    func setStyleRGBARedWithSpaces() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba( 255,  0,  0  , 1 )")
            #expect(c.r == 1)
            #expect(c.g == 0)
            #expect(c.b == 0)
        }
    }

    @Test("setStyleRGBPercent")
    func setStyleRGBPercent() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb(100%,50%,10%)")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBAPercent")
    func setStyleRGBAPercent() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba(100%,50%,10%, 0.5)")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBPercentWithSpaces")
    func setStyleRGBPercentWithSpaces() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb( 100% ,50%  , 10% )")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBAPercentWithSpaces")
    func setStyleRGBAPercentWithSpaces() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgba( 100% ,50%  ,  10%, 0.5 )")
            #expect(c.r == 1)
            #expect(c.g == 0.5)
            #expect(c.b == 0.1)
        }
    }

    @Test("setStyleRGBPercentWithDecimals")
    func setStyleRGBPercentWithDecimals() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("rgb(100%,50.5%,10.25%)")
            #expect(c.r == 1)
            TestSupportSupport.expectClose(c.g, 0.505)
            TestSupportSupport.expectClose(c.b, 0.1025)
        }
    }

    @Test("setStyleHSLRed")
    func setStyleHSLRed() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(360,100%,50%)")
            TestSupportSupport.expectClose(c.r, 1)
            TestSupportSupport.expectClose(c.g, 0)
            TestSupportSupport.expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLARed")
    func setStyleHSLARed() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("hsla(360,100%,50%,0.5)")
            TestSupportSupport.expectClose(c.r, 1)
            TestSupportSupport.expectClose(c.g, 0)
            TestSupportSupport.expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLRedWithSpaces")
    func setStyleHSLRedWithSpaces() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(360,  100% , 50% )")
            TestSupportSupport.expectClose(c.r, 1)
            TestSupportSupport.expectClose(c.g, 0)
            TestSupportSupport.expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLNegativeHue")
    func setStyleHSLNegativeHue() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(-120,100%,50%)")
            TestSupportSupport.expectClose(c.r, 0)
            TestSupportSupport.expectClose(c.g, 0)
            TestSupportSupport.expectClose(c.b, 1)
        }
    }

    @Test("setStyleHSLARedWithSpaces")
    func setStyleHSLARedWithSpaces() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("hsla( 360,  100% , 50%,  0.5 )")
            TestSupportSupport.expectClose(c.r, 1)
            TestSupportSupport.expectClose(c.g, 0)
            TestSupportSupport.expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLRedWithDecimals")
    func setStyleHSLRedWithDecimals() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("hsl(360,100.0%,50.0%)")
            TestSupportSupport.expectClose(c.r, 1)
            TestSupportSupport.expectClose(c.g, 0)
            TestSupportSupport.expectClose(c.b, 0)
        }
    }

    @Test("setStyleHSLARedWithDecimals")
    func setStyleHSLARedWithDecimals() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("hsla(360,100.0%,50.0%,0.5)")
            TestSupportSupport.expectClose(c.r, 1)
            TestSupportSupport.expectClose(c.g, 0)
            TestSupportSupport.expectClose(c.b, 0)
        }
    }

    @Test("setStyleHexSkyBlue")
    func setStyleHexSkyBlue() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("#87CEEB")
            #expect(c.getHex() == 0x87CEEB)
        }
    }

    @Test("setStyleHexSkyBlueMixed")
    func setStyleHexSkyBlueMixed() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("#87cEeB")
            #expect(c.getHex() == 0x87CEEB)
        }
    }

    @Test("setStyleHex2Olive")
    func setStyleHex2Olive() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("#F00")
            #expect(c.getHex() == 0xFF0000)
        }
    }

    @Test("setStyleHex2OliveMixed")
    func setStyleHex2OliveMixed() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("#f00")
            #expect(c.getHex() == 0xFF0000)
        }
    }

    @Test("setStyleColorName")
    func setStyleColorName() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setStyle("powderblue")
            #expect(c.getHex() == 0xB0E0E6)
        }
    }

    @Test("setFromVector3")
    func setFromVector3() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            c.setFromVector3(Vector3(0.25, 0.5, 0.75))
            #expect(c.r == 0.25)
            #expect(c.g == 0.5)
            #expect(c.b == 0.75)
        }
    }

    @Test("applyMatrix3")
    func applyMatrix3() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color(0.25, 0.5, 0.75)
            let m = TestSupportSupport.withValue(Matrix3()) { $0.set(1, 0, 0, 0, 1, 0, 0, 0, 1) }
            c.applyMatrix3(m)
            #expect(c.r == 0.25)
            #expect(c.g == 0.5)
            #expect(c.b == 0.75)
        }
    }

    @Test("fromBufferAttribute")
    func fromBufferAttribute() {
        TestSupportSupport.withColorManagement(false) {
            var c = Color()
            let attr = TestBufferAttribute([0.25, 0.5, 0.75, 1, 0, 0], 3)
            c.fromBufferAttribute(attr, 0)
            #expect(c.r == 0.25)
            #expect(c.g == 0.5)
            #expect(c.b == 0.75)
        }
    }

    @Test("lerpColors")
    func lerpColors() {
        TestSupportSupport.withColorManagement(false) {
            let a = Color(0, 0, 0)
            let b = Color(1, 0.5, 0.25)
            var c = Color()
            c.lerpColors(a, b, 0.5)
            #expect(c.r == 0.5)
            #expect(c.g == 0.25)
            #expect(c.b == 0.125)
        }
    }

    @Test("lerpHSL")
    func lerpHSL() {
        TestSupportSupport.withColorManagement(false) {
            var a = Color("hsl(0,100%,50%)")
            let b = Color("hsl(120,100%,50%)")
            a.lerpHSL(b, 0.5)
            var hsl = Color.HSL()
            a.getHSL(&hsl)
            TestSupportSupport.expectClose(hsl.h, 60.0 / 360.0)
        }
    }

    @Test("iterable")
    func iterable() {
        TestSupportSupport.withColorManagement(false) {
            let c = Color(0.5, 0.75, 1)
            let array = Array(c)
            #expect(array[0] == 0.5)
            #expect(array[1] == 0.75)
            #expect(array[2] == 1)
        }
    }
}
private enum ColorTestsPrivateSupport {
    static func fixed3(_ value: Float) -> String {
        String(format: "%.3f", locale: Locale(identifier: "en_US_POSIX"), Double(value))
    }
}
