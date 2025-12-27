//
//  AudioSessionManager.swift
//  BachataBeats
//
//  Manages audio session configuration for low-latency recording
//

import AVFoundation
import Foundation

/// Manages audio session configuration
final class AudioSessionManager {
    static let shared = AudioSessionManager()

    private init() {}

    /// Configure audio session for beat detection (low-latency recording)
    func configureForBeatDetection() throws {
        let session = AVAudioSession.sharedInstance()

        // Set category to record with measurement mode for low latency
        try session.setCategory(
            .record,
            mode: .measurement, // Low-latency mode
            options: []
        )

        // Request low IO buffer duration (~5ms target)
        try session.setPreferredIOBufferDuration(0.005)

        // Request 44.1 kHz sample rate
        try session.setPreferredSampleRate(44100.0)

        // Activate session
        try session.setActive(true)
    }

    /// Deactivate audio session
    func deactivate() throws {
        try AVAudioSession.sharedInstance().setActive(false)
    }

    /// Request microphone permission
    /// - Returns: Whether permission was granted
    func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }
}
