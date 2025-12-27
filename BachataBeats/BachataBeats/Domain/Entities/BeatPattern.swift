//
//  BeatPattern.swift
//  BachataBeats
//
//  Represents a complete 8-beat bachata pattern
//

import Foundation

/// Represents a complete 8-beat bachata pattern (1-2-3-TAP, 5-6-7-TAP)
struct BeatPattern: Sendable {
    /// The 8 beats in the pattern
    let beats: [Beat]

    /// Start time of the pattern
    let startTime: TimeInterval

    /// Average BPM across the pattern
    let averageBPM: Double

    /// Tempo consistency measure (0.0-1.0)
    let stability: Double

    /// Whether this pattern is valid (has 8 beats and good stability)
    var isValid: Bool {
        beats.count == 8 && stability > 0.85
    }

    /// Calculate average BPM from beats
    static func calculateAverageBPM(_ beats: [Beat]) -> Double {
        guard !beats.isEmpty else { return 0 }
        return beats.map(\.bpm).reduce(0, +) / Double(beats.count)
    }

    /// Calculate stability (inverse of tempo variance)
    static func calculateStability(_ beats: [Beat]) -> Double {
        guard beats.count > 1 else { return 0 }

        let bpms = beats.map(\.bpm)
        let mean = bpms.reduce(0, +) / Double(bpms.count)
        let variance = bpms.map { pow($0 - mean, 2) }.reduce(0, +) / Double(bpms.count)
        let standardDeviation = sqrt(variance)

        // Convert to stability score (lower deviation = higher stability)
        return max(0, 1.0 - (standardDeviation / mean))
    }
}
