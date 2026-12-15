import AVFoundation
import CoreGraphics
import Foundation
import Testing
import ThreeAudio
@_spi(ThreeSwiftInternal) import ThreeCore

final class TestClock {
    var now: Float = 0
}

enum AudioTestEnvironment {
    static let supportsOfflineRendering: Bool = {
        let engine = AVAudioEngine()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2) else {
            return false
        }
        do {
            try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 1024)
            engine.prepare()
            try engine.start()
            engine.stop()
            engine.disableManualRenderingMode()
            return true
        } catch {
            return false
        }
    }()
}
enum AudioTestSupportSupport {
    @MainActor
    @discardableResult
    static func makeAudioContext(
        format: AVAudioFormat? = nil,
        now: @escaping @MainActor () -> Float = { 0 },
    ) -> AudioContext {
        let context = AudioContext(format: format, now: now)
        AudioContext.setContext(context)
        return context
    }

    static func makeFormat(
        sampleRate: Double = 44_100,
        channels: AVAudioChannelCount = 1,
    ) -> AVAudioFormat {
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: channels) else {
            preconditionFailure("Unable to create test audio format")
        }
        return format
    }

    static func makeSineBuffer(
        sampleRate: Double = 44_100,
        channels: AVAudioChannelCount = 1,
        frameCount: AVAudioFrameCount = 1024,
        frequency: Double = 440,
        amplitude: Float = 0.5,
    ) -> AVAudioPCMBuffer {
        let format = AudioTestSupportSupport.makeFormat(sampleRate: sampleRate, channels: channels)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            preconditionFailure("Unable to create test audio buffer")
        }
        buffer.frameLength = frameCount
        if let channelData = buffer.floatChannelData {
            for channel in 0..<Int(channels) {
                for frame in 0..<Int(frameCount) {
                    let phase = 2 * Double.pi * frequency * Double(frame) / sampleRate
                    channelData[channel][frame] = Float(amplitude * Float(sin(phase)))
                }
            }
        }
        return buffer
    }

    static func makeSilenceBuffer(
        sampleRate: Double = 44_100,
        channels: AVAudioChannelCount = 1,
        frameCount: AVAudioFrameCount = 1024,
    ) -> AVAudioPCMBuffer {
        let format = AudioTestSupportSupport.makeFormat(sampleRate: sampleRate, channels: channels)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            preconditionFailure("Unable to create test audio buffer")
        }
        buffer.frameLength = frameCount
        return buffer
    }

    static func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
        let limit = tolerance * max(1, abs(expected))
        #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
    }
}
