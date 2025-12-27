//
//  MetricsView.swift
//  BachataBeats
//
//  Displays beat detection metrics
//

import SwiftUI

/// View displaying beat detection metrics
struct MetricsView: View {
    let bpm: Double
    let phase: Int
    let confidence: Double
    let latency: TimeInterval

    var body: some View {
        VStack(spacing: 20) {
            // BPM Display (largest)
            VStack(spacing: 5) {
                Text("\(Int(bpm))")
                    .font(.system(size: 72, weight: .bold))
                    .foregroundColor(.white)

                Text("BPM")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }

            // Phase Indicator
            HStack(spacing: 8) {
                ForEach(1...8, id: \.self) { beat in
                    Circle()
                        .fill(beat == phase ? Color.cyan : Color.white.opacity(0.3))
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(
                                    (beat == 4 || beat == 8) ? Color.pink : Color.clear,
                                    lineWidth: 2
                                )
                        )
                }
            }
            .padding(.horizontal)

            // Additional Metrics
            HStack(spacing: 40) {
                MetricItem(
                    label: "Confidence",
                    value: String(format: "%.0f%%", confidence * 100),
                    color: confidenceColor
                )

                MetricItem(
                    label: "Latency",
                    value: String(format: "%.0fms", latency * 1000),
                    color: latencyColor
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.1))
                .shadow(color: .black.opacity(0.3), radius: 10)
        )
        .padding(.horizontal)
    }

    private var confidenceColor: Color {
        if confidence > 0.8 {
            return .green
        } else if confidence > 0.5 {
            return .yellow
        } else {
            return .red
        }
    }

    private var latencyColor: Color {
        if latency < 0.03 {
            return .green
        } else if latency < 0.05 {
            return .yellow
        } else {
            return .red
        }
    }
}

/// Single metric item
struct MetricItem: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(color)

            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}
