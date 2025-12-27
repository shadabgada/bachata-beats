//
//  FFTProcessorTests.swift
//  BachataBeatsTests
//
//  Tests for FFT processor
//

import XCTest
@testable import BachataBeats

final class FFTProcessorTests: XCTestCase {
    var processor: FFTProcessor!

    override func setUp() async throws {
        processor = FFTProcessor()
    }

    override func tearDown() async throws {
        processor = nil
    }

    /// Test that FFT correctly identifies frequency of a pure sine wave
    func testSineWaveFrequencyDetection() async throws {
        // Generate 120 Hz sine wave (bass frequency typical in bachata)
        let frequency = 120.0
        let sampleRate = 44100.0
        let samples = TestAudioGenerator.generateSineWave(
            frequency: frequency,
            sampleRate: sampleRate,
            samples: 2048
        )

        // Transform
        let magnitudes = await processor.transform(samples)

        // Find peak frequency bin
        guard let (peakBin, _) = magnitudes.enumerated().max(by: { $0.1 < $1.1 }) else {
            XCTFail("No peak found in spectrum")
            return
        }

        let peakFrequency = await processor.frequency(forBin: peakBin)

        // Assert within 5 Hz tolerance
        XCTAssertEqual(
            peakFrequency,
            frequency,
            accuracy: 5.0,
            "Peak frequency should be close to input frequency"
        )
    }

    /// Test FFT with multiple frequencies
    func testMultipleFrequencies() async throws {
        let sampleRate = 44100.0
        let freq1 = 100.0
        let freq2 = 200.0

        // Generate composite signal
        let samples1 = TestAudioGenerator.generateSineWave(
            frequency: freq1,
            sampleRate: sampleRate,
            samples: 2048,
            amplitude: 0.5
        )

        let samples2 = TestAudioGenerator.generateSineWave(
            frequency: freq2,
            sampleRate: sampleRate,
            samples: 2048,
            amplitude: 0.5
        )

        // Add signals
        let combined = zip(samples1, samples2).map { $0 + $1 }

        // Transform
        let magnitudes = await processor.transform(combined)

        // Find bins for both frequencies
        let bin1 = await processor.bin(forFrequency: freq1)
        let bin2 = await processor.bin(forFrequency: freq2)

        // Both bins should have significant energy
        XCTAssertGreaterThan(
            magnitudes[bin1],
            50.0,
            "Bin for \(freq1) Hz should have energy"
        )
        XCTAssertGreaterThan(
            magnitudes[bin2],
            50.0,
            "Bin for \(freq2) Hz should have energy"
        )
    }

    /// Test that DC component (0 Hz) is handled correctly
    func testDCComponent() async throws {
        // Signal with DC offset
        let samples = [Float](repeating: 1.0, count: 2048)

        let magnitudes = await processor.transform(samples)

        // DC component should be in bin 0
        XCTAssertGreaterThan(
            magnitudes[0],
            magnitudes[10],
            "DC component should dominate bin 0"
        )
    }

    /// Test bin/frequency conversion
    func testBinFrequencyConversion() async {
        let testFreq = 440.0 // A4 note

        let bin = await processor.bin(forFrequency: testFreq)
        let reconstructedFreq = await processor.frequency(forBin: bin)

        // Should be close (within bin resolution)
        let binResolution = 44100.0 / 2048.0 // ~21.5 Hz
        XCTAssertEqual(
            reconstructedFreq,
            testFreq,
            accuracy: binResolution,
            "Bin/frequency conversion should round-trip"
        )
    }
}
