//
//  DependencyContainer.swift
//  BachataBeats
//
//  Dependency injection container
//

import Foundation
import SwiftUI

/// Dependency injection container for the app
@MainActor
final class DependencyContainer: ObservableObject {
    // MARK: - Configuration

    @Published var configuration: BeatDetectorConfiguration

    // MARK: - Singletons

    let audioSessionManager: AudioSessionManager = .shared

    // MARK: - Actors & Components

    private(set) lazy var audioCapture: AVAudioCapture = {
        try! AVAudioCapture(sampleRate: 44100.0, frameSize: 2048)
    }()

    private(set) lazy var beatDetector: BachataBeatDetector = {
        BachataBeatDetector(configuration: configuration)
    }()

    private(set) lazy var beatPublisher: BeatEventPublisher = {
        BeatEventPublisher()
    }()

    // MARK: - Use Cases

    private(set) lazy var detectBeatsUseCase: DetectBeatsUseCase = {
        DetectBeatsUseCase(
            audioCapture: audioCapture,
            beatDetector: beatDetector,
            beatPublisher: beatPublisher,
            audioSessionManager: audioSessionManager
        )
    }()

    // MARK: - ViewModels

    private(set) lazy var beatDetectionViewModel: BeatDetectionViewModel = {
        BeatDetectionViewModel(
            detectBeatsUseCase: detectBeatsUseCase,
            beatPublisher: beatPublisher
        )
    }()

    // MARK: - Initialization

    init(configuration: BeatDetectorConfiguration = .bachataDefault) {
        self.configuration = configuration
    }

    /// Reconfigure beat detector (for sensitivity adjustments)
    func updateConfiguration(_ newConfig: BeatDetectorConfiguration) {
        self.configuration = newConfig

        Task {
            await beatDetector.configure(newConfig)
        }
    }
}
