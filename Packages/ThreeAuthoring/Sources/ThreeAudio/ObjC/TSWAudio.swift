#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeAudio
    import ThreeObjects
    import ThreeCore
    import ThreeMath

    @objc(TSWAudioListener)
    public final class TSWAudioListener: TSWObject3D {
        private var listener: AudioListener { object as! AudioListener }
        public override init() {
            super.init(object: AudioListener())
        }
        @objc public func getMasterVolume() -> Float { listener.getMasterVolume() }
        @objc(setMasterVolume:) public func setMasterVolume(_ value: Float) { listener.setMasterVolume(value) }
    }

    @objc(TSWAudio)
    public class TSWAudio: TSWObject3D {
        var audio: Audio { object as! Audio }
        public override init() {
            super.init(object: Audio())
        }
        init(audio: Audio) {
            super.init(object: audio)
        }
        @objc public var autoplay: Bool {
            get { audio.autoplay }
            set { audio.autoplay = newValue }
        }
        @objc public var detune: Float {
            get { audio.detune }
            set { audio.detune = newValue }
        }
        @objc public var loop: Bool {
            get { audio.loop }
            set { audio.loop = newValue }
        }
        @objc public var loopStart: Float {
            get { audio.loopStart }
            set { audio.loopStart = newValue }
        }
        @objc public var loopEnd: Float {
            get { audio.loopEnd }
            set { audio.loopEnd = newValue }
        }
        @objc public var offset: Float {
            get { audio.offset }
            set { audio.offset = newValue }
        }
        @objc public var playbackRate: Float {
            get { audio.playbackRate }
            set { audio.playbackRate = newValue }
        }
        @objc public var volume: Float {
            get { audio.volume }
            set { audio.volume = newValue }
        }
        @objc public var duration: Float {
            get { audio.duration ?? 0 }
            set { audio.duration = newValue }
        }
        @objc public func play() { audio.play(0) }
        @objc public func pause() { audio.pause() }
        @objc public func stop() { audio.stop(0) }
        @objc public func getFilters() -> [AnyObject] { audio.getFilters() }
        @objc public func onEnded() { audio.onEnded() }
    }

    @objc(TSWPositionalAudio)
    public final class TSWPositionalAudio: TSWAudio {
        private var positional: PositionalAudio { object as! PositionalAudio }
        public override init() {
            super.init(audio: PositionalAudio())
        }
        @objc public func getRefDistance() -> Float { positional.getRefDistance() }
        @objc(setRefDistance:) public func setRefDistance(_ value: Float) { positional.setRefDistance(value) }
        @objc public func getRolloffFactor() -> Float { positional.getRolloffFactor() }
        @objc(setRolloffFactor:) public func setRolloffFactor(_ value: Float) { positional.setRolloffFactor(value) }
        @objc public func getMaxDistance() -> Float { positional.getMaxDistance() }
        @objc(setMaxDistance:) public func setMaxDistance(_ value: Float) { positional.setMaxDistance(value) }
        @objc public func getConeInnerAngle() -> Float { positional.getConeInnerAngle() }
        @objc public func getConeOuterAngle() -> Float { positional.getConeOuterAngle() }
        @objc public func getConeOuterGain() -> Float { positional.getConeOuterGain() }
        @objc(setDirectionalConeWithInnerAngle:outerAngle:outerGain:) public func setDirectionalCone(
            _ innerAngle: Float,
            _ outerAngle: Float,
            _ outerGain: Float,
        ) {
            positional.setDirectionalCone(innerAngle, outerAngle, outerGain)
        }
    }

    @objc(TSWAudioAnalyser)
    public final class TSWAudioAnalyser: NSObject {
        let analyser: AudioAnalyser
        @objc(initWithAudio:fftSize:)
        public init(audio: TSWAudio, fftSize: Int) {
            analyser = AudioAnalyser(audio.audio, fftSize)
            super.init()
        }
        @objc public var fftSize: Int {
            get { analyser.fftSize }
            set { analyser.fftSize = newValue }
        }
        @objc public var frequencyBinCount: Int { analyser.frequencyBinCount }
        @objc public var smoothingTimeConstant: Float {
            get { analyser.smoothingTimeConstant }
            set { analyser.smoothingTimeConstant = newValue }
        }
        @objc public func getFrequencyData() -> [UInt8] { analyser.getFrequencyData() }
        @objc public func getAverageFrequency() -> Float { analyser.getAverageFrequency() }
        @objc public func getByteFrequencyData() -> [UInt8] { analyser.getByteFrequencyData() }
        @objc public func getFloatFrequencyData() -> [Float] { analyser.getFloatFrequencyData() }
        @objc public func getTimeDomainData() -> [Float] { analyser.getTimeDomainData() }
    }
#endif
