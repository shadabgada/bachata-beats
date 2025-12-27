//
//  BeatDetectorConfiguration.swift
//  BachataBeats
//
//  Configuration parameters for beat detection
//

import Foundation

/// Configuration for beat detection algorithms (tunable for testing/optimization)
struct BeatDetectorConfiguration: Sendable {
    // MARK: - DSP Parameters

    /// FFT frame size (must be power of 2)
    let fftSize: Int

    /// Hop size between FFT frames
    let hopSize: Int

    /// Audio sample rate in Hz
    let sampleRate: Double

    // MARK: - Filter Parameters

    /// Bass frequency low cutoff (Hz)
    let bassLowCut: Double

    /// Bass frequency high cutoff (Hz)
    let bassHighCut: Double

    // MARK: - Onset Detection

    /// Onset threshold multiplier (higher = less sensitive)
    let onsetThresholdMultiplier: Double

    /// Number of flux values to track for adaptive threshold
    let onsetHistorySize: Int

    /// Minimum interval between onsets (prevents double triggers)
    let minimumOnsetInterval: TimeInterval

    // MARK: - Tempo Tracking

    /// Valid BPM range for bachata
    let bpmRange: ClosedRange<Double>

    /// Number of onsets to track for tempo estimation
    let tempoHistorySize: Int

    // MARK: - Pattern Matching

    /// Length of bachata pattern (always 8 beats)
    let patternLength: Int

    /// Energy ratio for TAP beats vs regular beats
    let tapEnergyRatio: Double

    // MARK: - Noise Filtering

    /// Enable noise floor estimation
    let noiseFloorEstimation: Bool

    /// Noise suppression factor (0.0-1.0)
    let noiseSuppression: Double

    // MARK: - Presets

    /// Default configuration optimized for bachata
    static let bachataDefault = BeatDetectorConfiguration(
        fftSize: 2048,
        hopSize: 512,
        sampleRate: 44100.0,
        bassLowCut: 60.0,
        bassHighCut: 250.0,
        onsetThresholdMultiplier: 1.5,
        onsetHistorySize: 100,
        minimumOnsetInterval: 0.2,
        bpmRange: 120...140,
        tempoHistorySize: 16,
        patternLength: 8,
        tapEnergyRatio: 1.2,
        noiseFloorEstimation: true,
        noiseSuppression: 0.3
    )

    /// High sensitivity configuration (for quiet environments)
    static let highSensitivity = BeatDetectorConfiguration(
        fftSize: 2048,
        hopSize: 512,
        sampleRate: 44100.0,
        bassLowCut: 60.0,
        bassHighCut: 250.0,
        onsetThresholdMultiplier: 1.2, // Lower threshold = more sensitive
        onsetHistorySize: 100,
        minimumOnsetInterval: 0.15,
        bpmRange: 120...140,
        tempoHistorySize: 16,
        patternLength: 8,
        tapEnergyRatio: 1.15,
        noiseFloorEstimation: true,
        noiseSuppression: 0.4
    )

    /// Low sensitivity configuration (for noisy club environments)
    static let lowSensitivity = BeatDetectorConfiguration(
        fftSize: 2048,
        hopSize: 512,
        sampleRate: 44100.0,
        bassLowCut: 60.0,
        bassHighCut: 250.0,
        onsetThresholdMultiplier: 2.0, // Higher threshold = less sensitive
        onsetHistorySize: 150,
        minimumOnsetInterval: 0.25,
        bpmRange: 120...140,
        tempoHistorySize: 20,
        patternLength: 8,
        tapEnergyRatio: 1.3,
        noiseFloorEstimation: true,
        noiseSuppression: 0.5
    )
}
