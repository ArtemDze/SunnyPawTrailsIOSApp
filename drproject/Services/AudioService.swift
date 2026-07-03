//
//  AudioService.swift
//  Sunny Paw Trails
//

import AVFoundation

@MainActor
final class AudioService {
    static let shared = AudioService()

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?

    private init() {
        configureSession()
    }

    private func configureSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Silent fail — audio is optional enhancement
        }
    }

    /// Plays a short clicker tone (~800 Hz, 50 ms).
    func playClicker() {
        let sampleRate: Double = 44100
        let duration: Double = 0.05
        let frequency: Double = 880
        let frameCount = AVAudioFrameCount(sampleRate * duration)

        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else { return }

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        guard let channelData = buffer.floatChannelData?[0] else { return }
        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let envelope = 1.0 - (time / duration)
            channelData[frame] = Float(sin(2.0 * .pi * frequency * time) * envelope * 0.6)
        }

        let engine = AVAudioEngine()
        let node = AVAudioPlayerNode()
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)

        do {
            try engine.start()
            node.scheduleBuffer(buffer, at: nil, options: .interrupts)
            node.play()
            audioEngine = engine
            playerNode = node
        } catch {
            // Silent fail
        }
    }

    func playSuccessCue() {
        playClicker()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            self?.playTone(frequency: 1175, duration: 0.06)
        }
    }

    private func playTone(frequency: Double, duration: Double) {
        let sampleRate: Double = 44100
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount
        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let envelope = 1.0 - (time / duration)
            channelData[frame] = Float(sin(2.0 * .pi * frequency * time) * envelope * 0.4)
        }
        let engine = AVAudioEngine()
        let node = AVAudioPlayerNode()
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        try? engine.start()
        node.scheduleBuffer(buffer, at: nil, options: .interrupts)
        node.play()
    }
}
