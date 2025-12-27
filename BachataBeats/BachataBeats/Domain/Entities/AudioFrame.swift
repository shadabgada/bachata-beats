//
//  AudioFrame.swift
//  BachataBeats
//
//  Represents a buffer of audio samples for processing
//

import Foundation

/// A time-stamped buffer of audio samples
struct AudioFrame: Sendable {
    /// Audio samples (mono, Float32)
    let samples: [Float]

    /// Timestamp of the first sample in the buffer
    let timestamp: TimeInterval

    /// Sample rate (typically 44100 Hz)
    let sampleRate: Double

    /// Duration of this frame in seconds
    var duration: TimeInterval {
        Double(samples.count) / sampleRate
    }

    /// Number of samples in this frame
    var frameLength: Int {
        samples.count
    }

    init(samples: [Float], timestamp: TimeInterval, sampleRate: Double = 44100.0) {
        self.samples = samples
        self.timestamp = timestamp
        self.sampleRate = sampleRate
    }
}
