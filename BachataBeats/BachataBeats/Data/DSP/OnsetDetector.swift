//
//  OnsetDetector.swift
//  BachataBeats
//
//  Detects onsets (beat candidates) using peak picking
//

import Foundation

/// Detects onsets from spectral flux using adaptive threshold and peak picking
actor OnsetDetector {
    private let adaptiveThreshold: AdaptiveThreshold
    private var lastOnsetTime: TimeInterval = 0
    private let minimumInterval: TimeInterval

    /// Initialize onset detector
    /// - Parameters:
    ///   - adaptiveThreshold: Adaptive threshold calculator
    ///   - minimumInterval: Minimum time between onsets (prevents double triggers)
    init(
        adaptiveThreshold: AdaptiveThreshold,
        minimumInterval: TimeInterval = 0.2
    ) {
        self.adaptiveThreshold = adaptiveThreshold
        self.minimumInterval = minimumInterval
    }

    /// Detect onset from spectral flux value
    /// - Parameters:
    ///   - flux: Spectral flux value
    ///   - timestamp: Current timestamp
    /// - Returns: True if onset detected
    func detectOnset(flux: Double, timestamp: TimeInterval) async -> Bool {
        let threshold = await adaptiveThreshold.threshold(for: flux)

        // Peak detected if flux exceeds adaptive threshold
        guard flux > threshold else {
            return false
        }

        // Debounce - prevent double triggers
        guard timestamp - lastOnsetTime > minimumInterval else {
            return false
        }

        lastOnsetTime = timestamp
        return true
    }

    /// Reset detector state
    func reset() async {
        await adaptiveThreshold.reset()
        lastOnsetTime = 0
    }
}
