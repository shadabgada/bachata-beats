//
//  DetectBeatsUseCase.swift
//  BachataBeats
//
//  Orchestrates beat detection workflow
//

import Foundation

/// Use case that orchestrates the entire beat detection process
actor DetectBeatsUseCase {
    private let audioCapture: AVAudioCapture
    private let beatDetector: BachataBeatDetector
    private let beatPublisher: BeatEventPublisher
    private let audioSessionManager: AudioSessionManager

    private var isRunning = false

    /// Initialize use case
    /// - Parameters:
    ///   - audioCapture: Audio capture implementation
    ///   - beatDetector: Beat detector implementation
    ///   - beatPublisher: Beat event publisher
    ///   - audioSessionManager: Audio session manager
    init(
        audioCapture: AVAudioCapture,
        beatDetector: BachataBeatDetector,
        beatPublisher: BeatEventPublisher,
        audioSessionManager: AudioSessionManager = .shared
    ) {
        self.audioCapture = audioCapture
        self.beatDetector = beatDetector
        self.beatPublisher = beatPublisher
        self.audioSessionManager = audioSessionManager
    }

    /// Start beat detection
    func start() async throws {
        guard !isRunning else { return }

        // Configure audio session
        try audioSessionManager.configureForBeatDetection()

        // Request microphone permission if needed
        let hasPermission = await audioSessionManager.requestMicrophonePermission()
        guard hasPermission else {
            throw AudioCaptureError.captureNotStarted
        }

        // Start audio capture with beat detection callback
        try await audioCapture.start { [weak self] frame in
            await self?.processAudioFrame(frame)
        }

        isRunning = true
    }

    /// Stop beat detection
    func stop() async {
        guard isRunning else { return }

        await audioCapture.stop()

        // Deactivate audio session
        try? audioSessionManager.deactivate()

        isRunning = false
    }

    /// Reset beat detector
    func reset() async {
        await beatDetector.reset()
    }

    // MARK: - Private Methods

    /// Process audio frame through beat detector
    private func processAudioFrame(_ frame: AudioFrame) async {
        // Detect beats in frame
        let beats = await beatDetector.process(frame)

        // Publish detected beats
        for beat in beats {
            await beatPublisher.publish(beat)
        }
    }
}
