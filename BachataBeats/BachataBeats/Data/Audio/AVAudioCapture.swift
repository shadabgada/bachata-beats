//
//  AVAudioCapture.swift
//  BachataBeats
//
//  Real-time audio capture using AVFoundation
//

import AVFoundation
import Foundation

/// Audio capture errors
enum AudioCaptureError: Error {
    case invalidFormat
    case captureNotStarted
    case engineFailed
}

/// Real-time audio capture using AVAudioEngine
actor AVAudioCapture: AudioCapturePort {
    private let audioEngine: AVAudioEngine
    private let inputNode: AVAudioInputNode
    private let audioFormat: AVAudioFormat

    private var frameCallback: ((AudioFrame) async -> Void)?
    private var isRunning = false

    /// Initialize audio capture
    /// - Parameters:
    ///   - sampleRate: Desired sample rate (default 44.1 kHz)
    ///   - frameSize: Audio buffer size (default 2048)
    init(sampleRate: Double = 44100.0, frameSize: UInt32 = 2048) throws {
        self.audioEngine = AVAudioEngine()
        self.inputNode = audioEngine.inputNode

        // Configure audio format: mono, 44.1kHz, Float32
        guard let format = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: sampleRate,
            channels: 1,
            interleaved: false
        ) else {
            throw AudioCaptureError.invalidFormat
        }

        self.audioFormat = format
    }

    /// Start audio capture
    /// - Parameter onFrame: Callback for each audio frame
    func start(onFrame: @escaping (AudioFrame) async -> Void) async throws {
        guard !isRunning else { return }

        self.frameCallback = onFrame

        // Install tap on input node
        inputNode.installTap(
            onBus: 0,
            bufferSize: 2048,
            format: audioFormat
        ) { [weak self] buffer, time in
            Task {
                await self?.handleAudioBuffer(buffer, time: time)
            }
        }

        // Start engine
        try audioEngine.start()
        isRunning = true
    }

    /// Stop audio capture
    func stop() async {
        guard isRunning else { return }

        inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        isRunning = false
    }

    // MARK: - Private Methods

    /// Handle incoming audio buffer
    private func handleAudioBuffer(_ buffer: AVAudioPCMBuffer, time: AVAudioTime) async {
        guard let channelData = buffer.floatChannelData else { return }

        // Extract mono samples
        let samples = Array(
            UnsafeBufferPointer(
                start: channelData[0],
                count: Int(buffer.frameLength)
            )
        )

        // Calculate timestamp
        let timestamp = time.sampleTime > 0
            ? Double(time.sampleTime) / buffer.format.sampleRate
            : CACurrentMediaTime()

        // Create audio frame
        let frame = AudioFrame(
            samples: samples,
            timestamp: timestamp,
            sampleRate: buffer.format.sampleRate
        )

        // Invoke callback
        await frameCallback?(frame)
    }
}
