//
//  TempoTracker.swift
//  BachataBeats
//
//  Tracks tempo (BPM) from onset times
//

import Foundation

/// Tracks tempo by analyzing inter-onset intervals
actor TempoTracker {
    private var onsetTimes: [TimeInterval] = []
    private let historySize: Int
    private let bpmRange: ClosedRange<Double>
    private var currentBPM: Double

    /// Initialize tempo tracker
    /// - Parameters:
    ///   - bpmRange: Valid BPM range (typically 120-140 for bachata)
    ///   - historySize: Number of onsets to track
    ///   - initialBPM: Initial BPM estimate
    init(
        bpmRange: ClosedRange<Double>,
        historySize: Int = 16,
        initialBPM: Double = 130.0
    ) {
        self.bpmRange = bpmRange
        self.historySize = historySize
        self.currentBPM = initialBPM
    }

    /// Update tempo with new onset
    /// - Parameter onsetTime: Timestamp of detected onset
    /// - Returns: Updated BPM estimate
    func update(onsetTime: TimeInterval) -> Double {
        onsetTimes.append(onsetTime)

        // Limit history size
        if onsetTimes.count > historySize {
            onsetTimes.removeFirst()
        }

        // Need at least 4 onsets for reliable estimate
        guard onsetTimes.count >= 4 else {
            return currentBPM
        }

        // Calculate inter-onset intervals (IOIs)
        var intervals: [TimeInterval] = []
        for i in 1..<onsetTimes.count {
            intervals.append(onsetTimes[i] - onsetTimes[i - 1])
        }

        // Use median IOI (robust to outliers)
        let sortedIntervals = intervals.sorted()
        let medianInterval = sortedIntervals[sortedIntervals.count / 2]

        // Convert to BPM
        let estimatedBPM = 60.0 / medianInterval

        // Clamp to valid range
        if bpmRange.contains(estimatedBPM) {
            currentBPM = estimatedBPM
        } else {
            // Try to find correct beat multiple
            currentBPM = findNearestValidBPM(estimatedBPM)
        }

        return currentBPM
    }

    /// Get current BPM estimate
    var bpm: Double {
        currentBPM
    }

    /// Calculate tempo stability (0.0-1.0)
    var stability: Double {
        guard onsetTimes.count > 2 else { return 0.0 }

        var intervals: [TimeInterval] = []
        for i in 1..<onsetTimes.count {
            intervals.append(onsetTimes[i] - onsetTimes[i - 1])
        }

        let mean = intervals.reduce(0, +) / Double(intervals.count)
        let variance = intervals.map { pow($0 - mean, 2) }.reduce(0, +) / Double(intervals.count)
        let stdDev = sqrt(variance)

        // Convert to stability score (0-1)
        return max(0, 1.0 - (stdDev / mean))
    }

    /// Reset tracker
    func reset() {
        onsetTimes.removeAll()
        currentBPM = 130.0
    }

    // MARK: - Private Methods

    /// Find nearest valid BPM by checking beat multiples/divisions
    private func findNearestValidBPM(_ estimatedBPM: Double) -> Double {
        // Check if double-time or half-time fits
        let candidates = [
            estimatedBPM,
            estimatedBPM / 2.0,
            estimatedBPM * 2.0,
            estimatedBPM / 3.0,
            estimatedBPM * 3.0
        ]

        // Find closest candidate within valid range
        let validCandidates = candidates.filter { bpmRange.contains($0) }

        if let closest = validCandidates.min(by: { abs($0 - 130.0) < abs($1 - 130.0) }) {
            return closest
        }

        return currentBPM // Keep current if no valid candidate
    }
}
