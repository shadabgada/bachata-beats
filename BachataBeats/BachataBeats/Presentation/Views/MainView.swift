//
//  MainView.swift
//  BachataBeats
//
//  Main app view
//

import SwiftUI

/// Main view of the app
struct MainView: View {
    @StateObject private var viewModel: BeatDetectionViewModel
    @StateObject private var container: DependencyContainer

    init(container: DependencyContainer) {
        _container = StateObject(wrappedValue: container)
        _viewModel = StateObject(wrappedValue: container.beatDetectionViewModel)
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.05, blue: 0.2),
                    Color(red: 0.2, green: 0.1, blue: 0.3)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                // App Title
                Text("Bachata Beats")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 60)

                Spacer()

                // Metrics Display
                MetricsView(
                    bpm: viewModel.currentBPM,
                    phase: viewModel.beatPhase,
                    confidence: viewModel.confidence,
                    latency: viewModel.latency
                )

                Spacer()

                // Controls
                ControlPanelView(
                    isDetecting: viewModel.isDetecting,
                    onStart: { viewModel.startDetection() },
                    onStop: { viewModel.stopDetection() },
                    onReset: { viewModel.reset() }
                )
                .padding(.bottom, 60)
            }
        }
    }
}
