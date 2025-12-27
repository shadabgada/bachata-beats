//
//  AdaptiveThreshold.swift
//  BachataBeats
//
//  Adaptive threshold calculation for robust onset detection
//

import Foundation

/// Calculates adaptive threshold based on recent history
/// Uses median + median absolute deviation for robustness to outliers
actor AdaptiveThreshold {
    private var history: [Double] = []
    private let historySize: Int
    private let multiplier: Double

    /// Initialize adaptive threshold calculator
    /// - Parameters:
    ///   - historySize: Number of recent values to track
    ///   - multiplier: Threshold multiplier (higher = less sensitive)
    init(historySize: Int = 100, multiplier: Double = 1.5) {
        self.historySize = historySize
        self.multiplier = multiplier
    }

    /// Calculate adaptive threshold from recent history
    /// - Parameter currentValue: Current spectral flux value
    /// - Returns: Adaptive threshold
    func threshold(for currentValue: Double) -> Double {
        history.append(currentValue)
        if history.count > historySize {
            history.removeFirst()
        }

        guard history.count > 10 else {
            return currentValue * 0.5
        }

        // Use median + MAD (robust to outliers)
        let sorted = history.sorted()
        let median = sorted[sorted.count / 2]
        let delta = calculateMedianAbsoluteDeviation(sorted, median: median)

        return median + (delta * multiplier)
    }

    /// Calculate Median Absolute Deviation (MAD)
    private func calculateMedianAbsoluteDeviation(_ sorted: [Double], median: Double) -> Double {
        let deviations = sorted.map { abs($0 - median) }.sorted()
        guard !deviations.isEmpty else { return 0 }
        return deviations[deviations.count / 2]
    }

    /// Reset history
    func reset() {
        history.removeAll()
    }

    /// Update multiplier (sensitivity)
    func updateMultiplier(_ newMultiplier: Double) async {
        // Will be used for future sensitivity adjustments
    }
}
