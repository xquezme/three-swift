import CoreGraphics
import CoreVideo
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

@testable import ThreeTextures

enum TestSupportSupport {
    @MainActor
    static func makeCGImage(width: Int = 2, height: Int = 2) -> CGImage {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard
            let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else { preconditionFailure("Unable to create test graphics context") }
        context.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        guard let image = context.makeImage() else { preconditionFailure("Unable to create test image") }
        return image
    }

    static func makePixelBuffer(width: Int = 2, height: Int = 2) -> CVPixelBuffer {
        var buffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(
            kCFAllocatorDefault,
            width,
            height,
            kCVPixelFormatType_32BGRA,
            nil,
            &buffer,
        )
        precondition(status == kCVReturnSuccess && buffer != nil)
        guard let buffer else { preconditionFailure("Unable to create test pixel buffer") }
        return buffer
    }

    static func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
        let limit = tolerance * max(1, abs(expected))
        #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
    }

    static func expectClose(_ actual: Vector2, _ expected: Vector2, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
    }

    static func expectClose(_ actual: Vector3, _ expected: Vector3, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.z, expected.z, tolerance: tolerance)
    }
}
