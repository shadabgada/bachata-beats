//
//  BeatEventPublisher.swift
//  BachataBeats
//
//  Publishes beat events using AsyncStream
//

import Foundation

/// Publishes beat events to subscribers
actor BeatEventPublisher {
    private var continuation: AsyncStream<Beat>.Continuation?
    private(set) var beatStream: AsyncStream<Beat>!

    init() {
        self.beatStream = AsyncStream { continuation in
            self.continuation = continuation
        }
    }

    /// Publish a beat event
    /// - Parameter beat: Beat to publish
    func publish(_ beat: Beat) {
        continuation?.yield(beat)
    }

    /// Finish publishing (cleanup)
    func finish() {
        continuation?.finish()
    }
}
