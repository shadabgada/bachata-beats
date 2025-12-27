//
//  BeatDetectionViewModel.swift
//  BachataBeats
//
//  ViewModel for beat detection UI
//

import Foundation
import SwiftUI

/// ViewModel managing beat detection state and UI updates
@MainActor
final class BeatDetectionViewModel: ObservableObject {
    // MARK: - Published State

    @Published private(set) var isDetecting: Bool = false
    @Published private(set) var currentBPM: Double = 0
    @Published private(set) var beatPhase: Int = 0
    @Published private(set) var confidence: Double = 0
    @Published private(set) var latency: TimeInterval = 0
    @Published private(set) var lastBeatTime: TimeInterval = 0

    // MARK: - Dependencies

    private let detectBeatsUseCase: DetectBeatsUseCase
    private let beatPublisher: BeatEventPublisher
    private var beatTask: Task<Void, Never>?

    // MARK: - Initialization

    init(
        detectBeatsUseCase: DetectBeatsUseCase,
        beatPublisher: BeatEventPublisher
    ) {
        self.detectBeatsUseCase = detectBeatsUseCase
        self.beatPublisher = beatPublisher
    }

    // MARK: - Public Methods

    /// Start beat detection
    func startDetection() {
        guard !isDetecting else { return }

        isDetecting = true

        // Start detection use case
        Task {
            do {
                try await detectBeatsUseCase.start()
            } catch {
                print("Failed to start detection: \(error)")
                isDetecting = false
            }
        }

        // Listen to beat events
        beatTask = Task { [weak self] in
            guard let self = self else { return }

            for await beat in await beatPublisher.beatStream {
                await self.handleBeat(beat)
            }
        }
    }

    /// Stop beat detection
    func stopDetection() {
        beatTask?.cancel()
        beatTask = nil

        Task {
            await detectBeatsUseCase.stop()
        }

        isDetecting = false
        resetMetrics()
    }

    /// Reset beat detector
    func reset() {
        Task {
            await detectBeatsUseCase.reset()
        }

        resetMetrics()
    }

    // MARK: - Private Methods

    /// Handle incoming beat event
    private func handleBeat(_ beat: Beat) async {
        // Update UI state
        currentBPM = beat.bpm
        beatPhase = beat.phase
        confidence = beat.confidence
        lastBeatTime = beat.timestamp

        // Calculate latency (current time - beat timestamp)
        let now = CACurrentMediaTime()
        latency = now - beat.timestamp
    }

    /// Reset metrics to initial state
    private func resetMetrics() {
        currentBPM = 0
        beatPhase = 0
        confidence = 0
        latency = 0
        lastBeatTime = 0
    }
}
