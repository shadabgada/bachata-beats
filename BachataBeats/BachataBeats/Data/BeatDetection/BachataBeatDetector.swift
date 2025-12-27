//
//  BachataBeatDetector.swift
//  BachataBeats
//
//  Main beat detection engine for bachata music
//

import Foundation

/// Main beat detection implementation optimized for bachata
actor BachataBeatDetector: BeatDetectorPort {
    // DSP Components
    private let fftProcessor: FFTProcessor
    private let spectralFlux: SpectralFluxAnalyzer
    private let adaptiveThreshold: AdaptiveThreshold
    private let onsetDetector: OnsetDetector

    // Beat Detection Components
    private let tempoTracker: TempoTracker
    private let phaseLocker: PhaseLocker
    private let patternMatcher: PatternMatcher

    // Configuration
    private var configuration: BeatDetectorConfiguration

    /// Initialize bachata beat detector
    /// - Parameter configuration: Detection configuration
    init(configuration: BeatDetectorConfiguration = .bachataDefault) {
        self.configuration = configuration

        // Initialize DSP chain
        self.fftProcessor = FFTProcessor(
            frameSize: configuration.fftSize,
            sampleRate: configuration.sampleRate
        )

        self.spectralFlux = SpectralFluxAnalyzer(
            sampleRate: configuration.sampleRate,
            fftSize: configuration.fftSize,
            bassLowCut: configuration.bassLowCut,
            bassHighCut: configuration.bassHighCut
        )

        self.adaptiveThreshold = AdaptiveThreshold(
            historySize: configuration.onsetHistorySize,
            multiplier: configuration.onsetThresholdMultiplier
        )

        self.onsetDetector = OnsetDetector(
            adaptiveThreshold: adaptiveThreshold,
            minimumInterval: configuration.minimumOnsetInterval
        )

        // Initialize beat detection components
        self.tempoTracker = TempoTracker(
            bpmRange: configuration.bpmRange,
            historySize: configuration.tempoHistorySize,
            initialBPM: 130.0
        )

        self.phaseLocker = PhaseLocker()

        self.patternMatcher = PatternMatcher(
            patternLength: configuration.patternLength,
            tapEnergyRatio: configuration.tapEnergyRatio
        )
    }

    /// Process audio frame through beat detection pipeline
    /// - Parameter frame: Audio frame to process
    /// - Returns: Array of detected beats (typically 0 or 1 beat per frame)
    func process(_ frame: AudioFrame) async -> [Beat] {
        // 1. FFT - Convert to frequency domain
        let magnitudes = await fftProcessor.transform(frame.samples)

        // 2. Spectral Flux - Calculate onset strength in bass range
        let flux = await spectralFlux.analyze(magnitudes)

        // 3. Onset Detection - Peak picking with adaptive threshold
        let isOnset = await onsetDetector.detectOnset(
            flux: flux,
            timestamp: frame.timestamp
        )

        guard isOnset else {
            return [] // No beat detected
        }

        // 4. Tempo Tracking - Update BPM estimate
        let bpm = await tempoTracker.update(onsetTime: frame.timestamp)

        // 5. Phase Locking - Determine position in 8-beat pattern
        let phase = await phaseLocker.determinePhase(
            onsetTime: frame.timestamp,
            bpm: bpm
        )

        // 6. Calculate confidence
        let confidence = await calculateConfidence(flux: flux, bpm: bpm)

        // 7. Create beat event
        let beat = Beat(
            timestamp: frame.timestamp,
            confidence: confidence,
            phase: phase,
            bpm: bpm,
            energy: flux
        )

        // 8. Add to pattern matcher for validation
        await patternMatcher.addBeat(beat)

        return [beat]
    }

    /// Reset all internal state
    func reset() async {
        await spectralFlux.reset()
        await onsetDetector.reset()
        await tempoTracker.reset()
        await phaseLocker.reset()
        await patternMatcher.reset()
    }

    /// Update configuration
    /// - Parameter config: New configuration
    func configure(_ config: BeatDetectorConfiguration) async {
        self.configuration = config
        // Note: Some components would need to be recreated to apply new config
        // For simplicity, updating threshold multiplier as example
        await adaptiveThreshold.updateMultiplier(config.onsetThresholdMultiplier)
    }

    // MARK: - Private Methods

    /// Calculate beat confidence score
    /// - Parameters:
    ///   - flux: Spectral flux value
    ///   - bpm: Current BPM estimate
    /// - Returns: Confidence score (0.0-1.0)
    private func calculateConfidence(flux: Double, bpm: Double) async -> Double {
        // Confidence based on multiple factors:

        // 1. Onset strength (flux magnitude)
        let fluxConfidence = min(flux / 1000.0, 1.0)

        // 2. Tempo stability
        let tempoStability = await tempoTracker.stability

        // 3. BPM within expected range
        let bpmConfidence = configuration.bpmRange.contains(bpm) ? 1.0 : 0.5

        // 4. Pattern matching confidence
        let patternConfidence = await patternMatcher.patternConfidence

        // Weighted average
        let weights = [0.3, 0.2, 0.2, 0.3] // flux, stability, bpm, pattern
        let values = [fluxConfidence, tempoStability, bpmConfidence, patternConfidence]

        let weightedSum = zip(weights, values).map(*).reduce(0, +)
        return weightedSum
    }
}
