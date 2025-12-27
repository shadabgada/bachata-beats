//
//  AudioCapturePort.swift
//  BachataBeats
//
//  Abstract interface for audio capture
//

import Foundation

/// Protocol for audio capture implementations
protocol AudioCapturePort: Sendable {
    /// Start audio capture
    /// - Parameter onFrame: Callback for each audio frame
    func start(onFrame: @escaping (AudioFrame) async -> Void) async throws

    /// Stop audio capture
    func stop() async
}
