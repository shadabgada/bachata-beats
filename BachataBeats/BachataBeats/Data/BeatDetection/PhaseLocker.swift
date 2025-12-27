//
//  PhaseLocker.swift
//  BachataBeats
//
//  Determines beat phase (position in 8-beat pattern)
//

import Foundation

/// Determines position in 8-beat bachata pattern (1-2-3-TAP, 5-6-7-TAP)
actor PhaseLocker {
    private var beatPhase: Int = 1
    private var lastBeatTime: TimeInterval = 0
    private var beatInterval: TimeInterval = 0.461 // ~130 BPM default

    /// Determine beat phase from onset time and tempo
    /// - Parameters:
    ///   - onsetTime: Timestamp of onset
    ///   - bpm: Current BPM estimate
    /// - Returns: Beat phase (1-8)
    func determinePhase(onsetTime: TimeInterval, bpm: Double) -> Int {
        beatInterval = 60.0 / bpm

        // First beat - initialize
        if lastBeatTime == 0 {
            lastBeatTime = onsetTime
            beatPhase = 1
            return beatPhase
        }

        let timeSinceLastBeat = onsetTime - lastBeatTime

        // Expected time for next beat (with tolerance)
        let expectedMin = beatInterval * 0.8
        let expectedMax = beatInterval * 1.2

        if timeSinceLastBeat >= expectedMin && timeSinceLastBeat <= expectedMax {
            // Normal progression - advance phase
            beatPhase = (beatPhase % 8) + 1
            lastBeatTime = onsetTime
        } else if timeSinceLastBeat > expectedMax {
            // Missed beat(s) - estimate how many and adjust phase
            let missedBeats = Int(round(timeSinceLastBeat / beatInterval))
            beatPhase = ((beatPhase + missedBeats - 1) % 8) + 1
            lastBeatTime = onsetTime
        }
        // If timeSinceLastBeat < expectedMin, ignore (likely false positive)

        return beatPhase
    }

    /// Get current beat phase
    var currentPhase: Int {
        beatPhase
    }

    /// Reset phase locker
    func reset() {
        beatPhase = 1
        lastBeatTime = 0
        beatInterval = 0.461
    }

    /// Predict next beat time
    func predictNextBeat() -> TimeInterval {
        lastBeatTime + beatInterval
    }
}
