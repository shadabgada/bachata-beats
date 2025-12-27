//
//  TempoTrackerTests.swift
//  BachataBeatsTests
//
//  Tests for tempo tracking
//

import XCTest
@testable import BachataBeats

final class TempoTrackerTests: XCTestCase {
    /// Test constant tempo tracking
    func testConstantTempo130BPM() async throws {
        let tracker = TempoTracker(
            bpmRange: 120...140,
            historySize: 16,
            initialBPM: 130.0
        )

        let targetBPM = 130.0
        let interval = 60.0 / targetBPM // ~0.461 seconds

        var estimatedBPMs: [Double] = []

        // Simulate 16 beats at constant tempo
        for i in 0..<16 {
            let time = Double(i) * interval
            let bpm = await tracker.update(onsetTime: time)
            estimatedBPMs.append(bpm)
        }

        // After initial beats, should converge to target BPM
        let finalEstimates = estimatedBPMs.suffix(5)
        let avgFinalBPM = finalEstimates.reduce(0, +) / Double(finalEstimates.count)

        XCTAssertEqual(
            avgFinalBPM,
            targetBPM,
            accuracy: 2.0,
            "Final BPM estimate should be within ±2 of target"
        )
    }

    /// Test tempo change adaptation
    func testTempoChange() async throws {
        let tracker = TempoTracker(
            bpmRange: 120...140,
            historySize: 16
        )

        // Start at 125 BPM
        let bpm1 = 125.0
        let interval1 = 60.0 / bpm1

        for i in 0..<10 {
            _ = await tracker.update(onsetTime: Double(i) * interval1)
        }

        let estimatedBPM1 = await tracker.bpm
        XCTAssertEqual(estimatedBPM1, bpm1, accuracy: 3.0)

        // Change to 135 BPM
        let bpm2 = 135.0
        let interval2 = 60.0 / bpm2
        let startTime = 10.0 * interval1

        for i in 0..<10 {
            let time = startTime + (Double(i) * interval2)
            _ = await tracker.update(onsetTime: time)
        }

        let estimatedBPM2 = await tracker.bpm

        // Should adapt to new tempo
        XCTAssertEqual(
            estimatedBPM2,
            bpm2,
            accuracy: 3.0,
            "Should adapt to tempo change"
        )
    }

    /// Test stability calculation
    func testStabilityCalculation() async throws {
        let tracker = TempoTracker(bpmRange: 120...140)

        // Perfect tempo - high stability
        let perfectInterval = 60.0 / 130.0
        for i in 0..<10 {
            _ = await tracker.update(onsetTime: Double(i) * perfectInterval)
        }

        let perfectStability = await tracker.stability
        XCTAssertGreaterThan(
            perfectStability,
            0.95,
            "Perfect tempo should have high stability"
        )
    }

    /// Test out of range BPM handling
    func testOutOfRangeBPM() async throws {
        let tracker = TempoTracker(bpmRange: 120...140)

        // Simulate very fast tempo (double-time: 260 BPM)
        let fastInterval = 60.0 / 260.0

        for i in 0..<10 {
            _ = await tracker.update(onsetTime: Double(i) * fastInterval)
        }

        let bpm = await tracker.bpm

        // Should correct to half-time (130 BPM)
        XCTAssertGreaterThanOrEqual(bpm, 120.0)
        XCTAssertLessThanOrEqual(bpm, 140.0)
    }

    /// Test reset functionality
    func testReset() async throws {
        let tracker = TempoTracker(bpmRange: 120...140)

        // Add some onsets
        for i in 0..<5 {
            _ = await tracker.update(onsetTime: Double(i) * 0.5)
        }

        // Reset
        await tracker.reset()

        let bpm = await tracker.bpm
        let stability = await tracker.stability

        // Should return to initial state
        XCTAssertEqual(bpm, 130.0, "BPM should reset to initial")
        XCTAssertEqual(stability, 0.0, "Stability should reset to 0")
    }
}
