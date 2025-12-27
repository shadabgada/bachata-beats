//
//  ControlPanelView.swift
//  BachataBeats
//
//  Control panel for start/stop/reset
//

import SwiftUI

/// Control panel with start/stop/reset buttons
struct ControlPanelView: View {
    let isDetecting: Bool
    let onStart: () -> Void
    let onStop: () -> Void
    let onReset: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            // Main Start/Stop Button
            Button(action: {
                if isDetecting {
                    onStop()
                } else {
                    onStart()
                }
            }) {
                HStack(spacing: 12) {
                    Image(systemName: isDetecting ? "stop.fill" : "play.fill")
                        .font(.system(size: 24))

                    Text(isDetecting ? "Stop Detection" : "Start Detection")
                        .font(.system(size: 20, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(isDetecting ? Color.red : Color.cyan)
                        .shadow(color: (isDetecting ? Color.red : Color.cyan).opacity(0.5), radius: 10)
                )
            }
            .padding(.horizontal)

            // Reset Button
            if isDetecting {
                Button(action: onReset) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 18))

                        Text("Reset")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.white.opacity(0.9))
                    .padding(.vertical, 12)
                    .padding(.horizontal, 30)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.2))
                    )
                }
            }
        }
    }
}
