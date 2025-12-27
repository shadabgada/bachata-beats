//
//  BeatDetectorPort.swift
//  BachataBeats
//
//  Abstract interface for beat detection algorithms
//

import Foundation

/// Protocol for beat detection implementations
protocol BeatDetectorPort: Sendable {
    /// Process audio frame and return detected beats
    /// - Parameter frame: Audio frame to process
    /// - Returns: Array of detected beats (may be empty)
    func process(_ frame: AudioFrame) async -> [Beat]

    /// Reset internal state
    func reset() async

    /// Update detection parameters
    /// - Parameter config: New configuration
    func configure(_ config: BeatDetectorConfiguration) async
}
