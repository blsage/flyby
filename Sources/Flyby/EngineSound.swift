import AVFoundation

enum Sputter {
    static let start = 0.50
    static let end = 0.64

    static func progress(at flightProgress: Double) -> Double? {
        guard flightProgress > start, flightProgress < end else { return nil }
        return (flightProgress - start) / (end - start)
    }
}

private final class EngineState: @unchecked Sendable {
    var phase = 0.0
    var propPhase = 0.0
    var frame = 0.0
}

final class EngineSound {
    private let engine = AVAudioEngine()
    private let configuration: FlybyConfiguration
    private var sourceNode: AVAudioSourceNode?

    init(configuration: FlybyConfiguration) {
        self.configuration = configuration
    }

    func start() {
        let sampleRate = engine.outputNode.inputFormat(forBus: 0).sampleRate
        guard sampleRate > 0, let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else { return }

        let state = EngineState()
        let configuration = self.configuration

        let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let elapsed = state.frame / sampleRate
                let flight = configuration.flightProgress(elapsed: elapsed)

                let doppler = 1.0 - 0.13 * tanh((flight - 0.5) * 7)
                var choke = 1.0
                var chokePitch = 1.0
                if let sputter = Sputter.progress(at: flight) {
                    let gate = sin(sputter * .pi * 13)
                    choke = gate > 0.1 ? 1.0 : 0.18
                    chokePitch = 1 - 0.3 * sin(sputter * .pi)
                }

                let frequency = 86.0 * doppler * chokePitch
                state.phase += 2 * .pi * frequency / sampleRate
                state.propPhase += 2 * .pi * (frequency / 4.2) / sampleRate

                let tone = sin(state.phase)
                    + 0.55 * sin(2 * state.phase)
                    + 0.35 * sin(3 * state.phase)
                    + 0.22 * sin(5 * state.phase)
                let chop = 0.45 + 0.55 * max(0, sin(state.propPhase))
                let envelope = exp(-pow((flight - 0.5) / 0.30, 2) * 2)
                let sample = Float(tone / 2.1 * 0.17 * envelope * chop * choke)

                let pan = min(max(flight * 2 - 1, -1), 1)
                let angle = (pan + 1) * .pi / 4
                let left = sample * Float(cos(angle))
                let right = sample * Float(sin(angle))

                if buffers.count > 1 {
                    buffers[0].mData?.assumingMemoryBound(to: Float.self)[frame] = left
                    buffers[1].mData?.assumingMemoryBound(to: Float.self)[frame] = right
                } else if let mono = buffers.first?.mData?.assumingMemoryBound(to: Float.self) {
                    mono[frame] = sample
                }

                state.frame += 1
            }
            return noErr
        }

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        try? engine.start()
        sourceNode = node
    }

    func stop() {
        engine.stop()
    }
}
