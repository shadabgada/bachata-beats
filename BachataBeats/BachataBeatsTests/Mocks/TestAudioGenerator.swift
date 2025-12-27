//
//  TestAudioGenerator.swift
//  BachataBeatsTests
//
//  Generates synthetic audio for testing
//

import Foundation

/// Generates synthetic audio signals for testing
struct TestAudioGenerator {
    /// Generate a pure sine wave
    /// - Parameters:
    ///   - frequency: Frequency in Hz
    ///   - sampleRate: Sample rate in Hz
    ///   - samples: Number of samples to generate
    ///   - amplitude: Amplitude (0.0-1.0)
    /// - Returns: Array of audio samples
    static func generateSineWave(
        frequency: Double,
        sampleRate: Double = 44100.0,
        samples: Int,
        amplitude: Float = 1.0
    ) -> [Float] {
        let omega = 2.0 * Double.pi * frequency / sampleRate
        return (0..<samples).map { i in
            amplitude * Float(sin(omega * Double(i)))
        }
    }

    /// Generate bachata-like beats (kick drum simulation)
    /// - Parameters:
    ///   - bpm: Beats per minute
    ///   - sampleRate: Sample rate in Hz
    ///   - duration: Duration in seconds
    ///   - bassFrequency: Bass drum frequency in Hz
    /// - Returns: Array of audio samples with beats
    static func generateBachataBeats(
        bpm: Double,
        sampleRate: Double = 44100.0,
        duration: TimeInterval,
        bassFrequency: Double = 120.0
    ) -> [Float] {
        let totalSamples = Int(duration * sampleRate)
        var output = [Float](repeating: 0, count: totalSamples)

        let beatInterval = 60.0 / bpm // seconds per beat
        let beatIntervalSamples = Int(beatInterval * sampleRate)

        // Generate beats
        for beatNumber in 0..<Int(duration / beatInterval) {
            let beatPosition = beatNumber * beatIntervalSamples

            // Kick drum envelope: quick attack, exponential decay
            let kickDuration = Int(0.2 * sampleRate) // 200ms kick
            let kickSamples = min(kickDuration, totalSamples - beatPosition)

            for i in 0..<kickSamples {
                let t = Double(i) / sampleRate
                let envelope = Float(exp(-t * 15.0)) // Exponential decay

                // Sine wave with pitch drop (simulates real kick)
                let freq = bassFrequency * (1.0 + exp(-t * 10.0))
                let phase = 2.0 * Double.pi * freq * t
                let sample = Float(sin(phase)) * envelope * 0.8

                if beatPosition + i < totalSamples {
                    output[beatPosition + i] += sample
                }
            }
        }

        return output
    }

    /// Generate bachata 8-beat pattern with TAP emphasis
    /// - Parameters:
    ///   - bpm: Beats per minute
    ///   - sampleRate: Sample rate in Hz
    ///   - patterns: Number of 8-beat patterns to generate
    ///   - bassFrequency: Bass frequency in Hz
    /// - Returns: Array of audio samples with patterns
    static func generateBachataPattern(
        bpm: Double,
        sampleRate: Double = 44100.0,
        patterns: Int = 4,
        bassFrequency: Double = 120.0
    ) -> [Float] {
        let beatInterval = 60.0 / bpm
        let patternDuration = beatInterval * 8.0
        let totalDuration = patternDuration * Double(patterns)
        let totalSamples = Int(totalDuration * sampleRate)
        var output = [Float](repeating: 0, count: totalSamples)

        for patternNum in 0..<patterns {
            for beat in 1...8 {
                let beatTime = (Double(patternNum) * 8.0 + Double(beat - 1)) * beatInterval
                let beatPosition = Int(beatTime * sampleRate)

                // TAP beats (4 and 8) are stronger
                let amplitude: Float = (beat == 4 || beat == 8) ? 1.0 : 0.7

                // Generate kick
                let kickDuration = Int(0.2 * sampleRate)
                let kickSamples = min(kickDuration, totalSamples - beatPosition)

                for i in 0..<kickSamples {
                    let t = Double(i) / sampleRate
                    let envelope = Float(exp(-t * 15.0)) * amplitude

                    let freq = bassFrequency * (1.0 + exp(-t * 10.0))
                    let phase = 2.0 * Double.pi * freq * t
                    let sample = Float(sin(phase)) * envelope * 0.8

                    if beatPosition + i < totalSamples {
                        output[beatPosition + i] += sample
                    }
                }
            }
        }

        return output
    }

    /// Add white noise to a signal
    /// - Parameters:
    ///   - signal: Input signal
    ///   - noiseLevel: Noise amplitude (0.0-1.0)
    /// - Returns: Signal with added noise
    static func addNoise(_ signal: [Float], noiseLevel: Float = 0.1) -> [Float] {
        signal.map { sample in
            let noise = Float.random(in: -noiseLevel...noiseLevel)
            return sample + noise
        }
    }

    /// Generate timestamps for beats at a given BPM
    /// - Parameters:
    ///   - bpm: Beats per minute
    ///   - count: Number of beats
    /// - Returns: Array of beat timestamps
    static func generateBeatTimestamps(bpm: Double, count: Int) -> [TimeInterval] {
        let interval = 60.0 / bpm
        return (0..<count).map { Double($0) * interval }
    }
}
