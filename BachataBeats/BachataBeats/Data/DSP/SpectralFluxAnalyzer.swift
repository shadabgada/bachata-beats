//
//  SpectralFluxAnalyzer.swift
//  BachataBeats
//
//  Analyzes spectral flux for onset detection
//

import Foundation

/// Analyzes spectral flux (energy increase) to detect onsets
actor SpectralFluxAnalyzer {
    private var previousMagnitudes: [Float]?
    private let bassRange: ClosedRange<Int>
    private let sampleRate: Double
    private let fftSize: Int

    /// Initialize spectral flux analyzer
    /// - Parameters:
    ///   - sampleRate: Audio sample rate
    ///   - fftSize: FFT frame size
    ///   - bassLowCut: Low frequency cutoff for bass (Hz)
    ///   - bassHighCut: High frequency cutoff for bass (Hz)
    init(
        sampleRate: Double = 44100.0,
        fftSize: Int = 2048,
        bassLowCut: Double = 60.0,
        bassHighCut: Double = 250.0
    ) {
        self.sampleRate = sampleRate
        self.fftSize = fftSize

        // Calculate bass frequency bin range
        let binHz = sampleRate / Double(fftSize)
        let lowBin = Int(bassLowCut / binHz)
        let highBin = min(Int(bassHighCut / binHz), fftSize / 2 - 1)
        self.bassRange = lowBin...highBin
    }

    /// Calculate spectral flux (energy increase) in bass range
    /// - Parameter magnitudes: Current magnitude spectrum
    /// - Returns: Spectral flux value
    func analyze(_ magnitudes: [Float]) -> Double {
        guard let prev = previousMagnitudes else {
            previousMagnitudes = magnitudes
            return 0.0
        }

        var flux: Float = 0.0

        // Sum positive differences in bass range (half-wave rectification)
        // This emphasizes energy increases while ignoring decreases
        for bin in bassRange where bin < min(magnitudes.count, prev.count) {
            let diff = magnitudes[bin] - prev[bin]
            if diff > 0 {
                flux += diff
            }
        }

        previousMagnitudes = magnitudes
        return Double(flux)
    }

    /// Reset analyzer state
    func reset() {
        previousMagnitudes = nil
    }
}
