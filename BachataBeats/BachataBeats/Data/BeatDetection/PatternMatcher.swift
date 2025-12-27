//
//  PatternMatcher.swift
//  BachataBeats
//
//  Validates bachata 8-beat pattern structure
//

import Foundation

/// Validates and analyzes bachata 8-beat patterns
actor PatternMatcher {
    private var currentPattern: [Beat] = []
    private let patternLength: Int
    private let tapEnergyRatio: Double

    /// Initialize pattern matcher
    /// - Parameters:
    ///   - patternLength: Length of pattern (always 8 for bachata)
    ///   - tapEnergyRatio: Expected energy ratio for TAP beats
    init(patternLength: Int = 8, tapEnergyRatio: Double = 1.2) {
        self.patternLength = patternLength
        self.tapEnergyRatio = tapEnergyRatio
    }

    /// Add beat to pattern
    /// - Parameter beat: Detected beat
    func addBeat(_ beat: Beat) async {
        currentPattern.append(beat)

        // Keep sliding window of one pattern length
        if currentPattern.count > patternLength {
            currentPattern.removeFirst()
        }

        // Validate when we have a full pattern
        if currentPattern.count == patternLength {
            await validatePattern()
        }
    }

    /// Get current pattern confidence (0.0-1.0)
    var patternConfidence: Double {
        guard currentPattern.count == patternLength else { return 0.0 }

        // Check if TAP beats (4 and 8) have higher energy
        let tapBeats = currentPattern.filter { $0.isStrongBeat }
        let nonTapBeats = currentPattern.filter { !$0.isStrongBeat }

        guard !tapBeats.isEmpty && !nonTapBeats.isEmpty else { return 0.0 }

        let avgTapEnergy = tapBeats.map(\.energy).reduce(0, +) / Double(tapBeats.count)
        let avgNonTapEnergy = nonTapBeats.map(\.energy).reduce(0, +) / Double(nonTapBeats.count)

        // Calculate how well energy ratio matches expected
        let actualRatio = avgNonTapEnergy > 0 ? avgTapEnergy / avgNonTapEnergy : 0
        let ratioMatch = 1.0 - min(abs(actualRatio - tapEnergyRatio) / tapEnergyRatio, 1.0)

        return ratioMatch
    }

    /// Reset pattern matcher
    func reset() {
        currentPattern.removeAll()
    }

    // MARK: - Private Methods

    /// Validate current pattern
    private func validatePattern() async {
        let confidence = patternConfidence

        // If pattern confidence is high, could boost beat confidence scores
        // For now, just tracking - can be used for phase correction later

        if confidence < 0.5 {
            // Low confidence - might indicate phase misalignment
            // Could trigger phase recalibration in future enhancement
        }
    }
}
