//
//  CounterButton.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct CounterButton: View {
    let tasbeeh: TasbeehItem
    let increment: () -> Void

    var body: some View {
        Button(action: increment) {
            ZStack {
                Circle()
                    .fill(.background)

                Circle()
                    .stroke(.secondary.opacity(0.2), lineWidth: 2)

                if let progressFraction = tasbeeh.progressFraction {
                    Circle()
                        .trim(from: 0, to: progressFraction)
                        .stroke(
                            Color.green,
                            style: StrokeStyle(lineWidth: 2, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                }

                VStack(spacing: 10) {
                    Text("\(tasbeeh.count)")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .monospacedDigit()

                    Text(counterCaption)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .padding(28)
            }
            .frame(width: 240, height: 240)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Increment \(tasbeeh.title)")
        .accessibilityValue("\(tasbeeh.count)")
    }

    private var counterCaption: String {
        guard let maxCount = tasbeeh.maxCount else {
            return "Tap to count"
        }

        return "\(tasbeeh.count) of \(maxCount)"
    }
}
