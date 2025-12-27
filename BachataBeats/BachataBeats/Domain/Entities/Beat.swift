//
//  Beat.swift
//  BachataBeats
//
//  Core domain entity representing a detected beat event
//

import Foundation

/// Represents a detected beat event in bachata music
struct Beat: Equatable, Sendable {
    /// Precise timestamp when the beat occurred (in seconds)
    let timestamp: TimeInterval

    /// Detection confidence (0.0-1.0)
    let confidence: Double

    /// Position in the 8-beat bachata pattern (1-8)
    let phase: Int

    /// Current tempo estimate in beats per minute
    let bpm: Double

    /// Spectral energy of this beat
    let energy: Double

    /// Whether this is a strong "TAP" beat (beats 4 and 8 in bachata)
    var isStrongBeat: Bool {
        phase == 4 || phase == 8
    }

    /// Initialize a new beat event
    init(
        timestamp: TimeInterval,
        confidence: Double,
        phase: Int,
        bpm: Double,
        energy: Double
    ) {
        self.timestamp = timestamp
        self.confidence = min(max(confidence, 0.0), 1.0) // Clamp to 0-1
        self.phase = ((phase - 1) % 8) + 1 // Ensure 1-8 range
        self.bpm = bpm
        self.energy = energy
    }
}
