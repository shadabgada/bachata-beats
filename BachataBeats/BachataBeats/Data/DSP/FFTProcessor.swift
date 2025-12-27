//
//  FFTProcessor.swift
//  BachataBeats
//
//  Fast Fourier Transform processor using Accelerate framework
//

import Accelerate
import Foundation

/// High-performance FFT processor using vDSP from Accelerate framework
actor FFTProcessor {
    private let fftSetup: vDSP_DFT_Setup?
    private let frameSize: Int
    private let sampleRate: Double

    private var realBuffer: [Float]
    private var imagBuffer: [Float]
    private var magnitudes: [Float]
    private var window: [Float]

    /// Initialize FFT processor
    /// - Parameters:
    ///   - frameSize: FFT size (must be power of 2), default 2048
    ///   - sampleRate: Audio sample rate, default 44100 Hz
    init(frameSize: Int = 2048, sampleRate: Double = 44100.0) {
        self.frameSize = frameSize
        self.sampleRate = sampleRate

        // Create vDSP FFT setup
        self.fftSetup = vDSP_DFT_zop_CreateSetup(
            nil,
            vDSP_Length(frameSize),
            vDSP_DFT_Direction.FORWARD
        )

        // Pre-allocate buffers
        self.realBuffer = [Float](repeating: 0, count: frameSize)
        self.imagBuffer = [Float](repeating: 0, count: frameSize)
        self.magnitudes = [Float](repeating: 0, count: frameSize / 2)

        // Pre-compute Hann window
        self.window = [Float](repeating: 0, count: frameSize)
        vDSP_hann_window(&self.window, vDSP_Length(frameSize), Int32(vDSP_HANN_NORM))
    }

    /// Perform FFT and return magnitude spectrum
    /// - Parameter samples: Input audio samples (should be frameSize length)
    /// - Returns: Magnitude spectrum (frameSize/2 length)
    func transform(_ samples: [Float]) -> [Float] {
        guard let fftSetup = fftSetup else {
            return magnitudes
        }

        var inputSamples = samples

        // Ensure correct size
        if inputSamples.count < frameSize {
            inputSamples.append(contentsOf: [Float](repeating: 0, count: frameSize - inputSamples.count))
        } else if inputSamples.count > frameSize {
            inputSamples = Array(inputSamples.prefix(frameSize))
        }

        // Apply Hann window to reduce spectral leakage
        var windowed = [Float](repeating: 0, count: frameSize)
        vDSP_vmul(inputSamples, 1, window, 1, &windowed, 1, vDSP_Length(frameSize))

        // Perform FFT
        vDSP_DFT_Execute(fftSetup, windowed, nil, &realBuffer, &imagBuffer)

        // Calculate magnitude spectrum
        var complex = DSPSplitComplex(realp: &realBuffer, imagp: &imagBuffer)
        vDSP_zvabs(&complex, 1, &magnitudes, 1, vDSP_Length(frameSize / 2))

        return magnitudes
    }

    /// Get frequency for a given bin index
    /// - Parameter bin: Bin index
    /// - Returns: Frequency in Hz
    func frequency(forBin bin: Int) -> Double {
        Double(bin) * sampleRate / Double(frameSize)
    }

    /// Get bin index for a given frequency
    /// - Parameter frequency: Frequency in Hz
    /// - Returns: Bin index
    func bin(forFrequency frequency: Double) -> Int {
        Int(frequency * Double(frameSize) / sampleRate)
    }

    deinit {
        if let setup = fftSetup {
            vDSP_DFT_DestroySetup(setup)
        }
    }
}
