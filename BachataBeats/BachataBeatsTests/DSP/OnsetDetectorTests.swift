//
//  OnsetDetectorTests.swift
//  BachataBeatsTests
//
//  Tests for onset detection
//

import XCTest
@testable import BachataBeats

final class OnsetDetectorTests: XCTestCase {
    /// Test that onsets are detected at expected intervals
    func testOnsetDetectionAtConstantInterval() async throws {
        let threshold = AdaptiveThreshold(historySize: 10, multiplier: 1.0)
        let detector = OnsetDetector(
            adaptiveThreshold: threshold,
            minimumInterval: 0.1
        )

        let bpm = 130.0
        let expectedInterval = 60.0 / bpm // ~0.461 seconds

        var detectedOnsets: [TimeInterval] = []

        // Simulate 10 beats
        for i in 0..<10 {
            let timestamp = Double(i) * expectedInterval

            // Strong flux at beat positions, low flux elsewhere
            for j in 0..<10 {
                let t = timestamp + (Double(j) * 0.04)
                let flux = (j == 0) ? 1000.0 : 10.0 // Strong onset, then quiet

                let detected = await detector.detectOnset(flux: flux, timestamp: t)
                if detected {
                    detectedOnsets.append(t)
                }
            }
        }

        // Should detect ~10 onsets
        XCTAssertEqual(
            detectedOnsets.count,
            10,
            accuracy: 1,
            "Should detect approximately 10 onsets"
        )

        // Check intervals between onsets
        if detectedOnsets.count > 1 {
            let intervals = zip(detectedOnsets.dropFirst(), detectedOnsets).map { $0 - $1 }
            let avgInterval = intervals.reduce(0, +) / Double(intervals.count)

            XCTAssertEqual(
                avgInterval,
                expectedInterval,
                accuracy: 0.1,
                "Average interval should match expected"
            )
        }
    }

    /// Test that minimum interval prevents double triggers
    func testMinimumIntervalPreventsDoubleTriggers() async throws {
        let threshold = AdaptiveThreshold(historySize: 10, multiplier: 0.5)
        let detector = OnsetDetector(
            adaptiveThreshold: threshold,
            minimumInterval: 0.2
        )

        // Two strong onsets very close together
        let onset1 = await detector.detectOnset(flux: 1000.0, timestamp: 0.0)
        let onset2 = await detector.detectOnset(flux: 1000.0, timestamp: 0.1) // Too soon

        XCTAssertTrue(onset1, "First onset should be detected")
        XCTAssertFalse(onset2, "Second onset should be blocked (too soon)")

        // After minimum interval, should detect again
        let onset3 = await detector.detectOnset(flux: 1000.0, timestamp: 0.3)
        XCTAssertTrue(onset3, "Third onset should be detected")
    }

    /// Test that low flux values don't trigger onsets
    func testLowFluxNoOnset() async throws {
        let threshold = AdaptiveThreshold(historySize: 10, multiplier: 1.5)
        let detector = OnsetDetector(
            adaptiveThreshold: threshold,
            minimumInterval: 0.1
        )

        // Build up history with moderate values
        for i in 0..<15 {
            _ = await detector.detectOnset(flux: 100.0, timestamp: Double(i) * 0.1)
        }

        // Low flux should not trigger
        let detected = await detector.detectOnset(flux: 50.0, timestamp: 2.0)
        XCTAssertFalse(detected, "Low flux should not trigger onset")
    }
}
