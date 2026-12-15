import AVFoundation
import CoreGraphics
import Foundation
import os

let audioLogger = Logger(subsystem: "ThreeSwift", category: "ThreeAudio")

extension String {
    func audioWarn() {
        audioLogger.warning("\(self, privacy: .public)")
    }
}

enum AudioPCM: Sendable {
    static func duration(of buffer: AVAudioPCMBuffer) -> Float {
        let sampleRate = buffer.format.sampleRate
        guard sampleRate > 0 else { return 0 }
        return Float(buffer.frameLength) / Float(sampleRate)
    }

    static func monoSamples(from buffer: AVAudioPCMBuffer) -> [Float]? {
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 0 else { return [] }
        let channelCount = Int(buffer.format.channelCount)
        guard channelCount > 0 else { return nil }
        var mono = [Float](repeating: 0, count: frameCount)

        if let channels = buffer.floatChannelData {
            for channel in 0..<channelCount {
                let source = channels[channel]
                for frame in 0..<frameCount {
                    mono[frame] += Float(source[frame])
                }
            }
        } else if let channels = buffer.int16ChannelData {
            for channel in 0..<channelCount {
                let source = channels[channel]
                for frame in 0..<frameCount {
                    mono[frame] += Float(source[frame]) / Float(Int16.max)
                }
            }
        } else if let channels = buffer.int32ChannelData {
            for channel in 0..<channelCount {
                let source = channels[channel]
                for frame in 0..<frameCount {
                    mono[frame] += Float(source[frame]) / Float(Int32.max)
                }
            }
        } else {
            return nil
        }

        if channelCount > 1 {
            let scale = 1 / Float(channelCount)
            for frame in 0..<frameCount {
                mono[frame] *= scale
            }
        }
        return mono
    }

    static func slice(
        _ buffer: AVAudioPCMBuffer,
        from startFrame: Int,
        to endFrame: Int,
    ) -> AVAudioPCMBuffer? {
        let frameCount = Int(buffer.frameLength)
        let start = Swift.max(0, Swift.min(startFrame, frameCount))
        let end = Swift.max(start, Swift.min(endFrame, frameCount))
        let length = end - start
        guard length > 0 else { return nil }
        if start == 0 && length == frameCount {
            return buffer
        }
        guard
            let output = AVAudioPCMBuffer(
                pcmFormat: buffer.format,
                frameCapacity: AVAudioFrameCount(length),
            )
        else {
            return nil
        }
        output.frameLength = AVAudioFrameCount(length)
        let channelCount = Int(buffer.format.channelCount)

        if let source = buffer.floatChannelData, let target = output.floatChannelData {
            for channel in 0..<channelCount {
                target[channel].update(from: source[channel].advanced(by: start), count: length)
            }
            return output
        }
        if let source = buffer.int16ChannelData, let target = output.int16ChannelData {
            for channel in 0..<channelCount {
                target[channel].update(from: source[channel].advanced(by: start), count: length)
            }
            return output
        }
        if let source = buffer.int32ChannelData, let target = output.int32ChannelData {
            for channel in 0..<channelCount {
                target[channel].update(from: source[channel].advanced(by: start), count: length)
            }
            return output
        }
        return nil
    }
}
