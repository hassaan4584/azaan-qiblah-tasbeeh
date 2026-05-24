//
//  QiblaFinderView.swift
//  QiblaFinder
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI

public struct QiblaFinderView: View {
    @AppStorage private var hasCompletedIntro: Bool
    @StateObject private var viewModel: QiblaFinderViewModel

    private let configuration: QiblaFinderConfiguration

    public init(configuration: QiblaFinderConfiguration = QiblaFinderConfiguration()) {
        self.configuration = configuration
        self._hasCompletedIntro = AppStorage(
            wrappedValue: false,
            configuration.introCompletionStorageKey
        )
        self._viewModel = StateObject(
            wrappedValue: QiblaFinderViewModel(configuration: configuration)
        )
    }

    public var body: some View {
        NavigationStack {
            Group {
                if hasCompletedIntro {
                    finderContent
                } else {
                    introContent
                }
            }
            .navigationTitle(configuration.navigationTitle)
        }
    }

    private var introContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "location.north.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.green)

                Text(configuration.introTitle)
                    .font(.largeTitle.weight(.bold))
                    .fixedSize(horizontal: false, vertical: true)

                Text(configuration.introMessage)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Button {
                hasCompletedIntro = true
                Task {
                    await viewModel.startFindingDirection()
                }
            } label: {
                Label(configuration.findButtonTitle, systemImage: "location.north.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(24)
    }

    private var finderContent: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.clear,
                    Color.green.opacity(0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                QiblaStatusPanel(
                    phase: viewModel.phase,
                    snapshot: viewModel.snapshot,
                    cameraPermissionGranted: viewModel.cameraPermissionGranted
                )

                QiblaCompassView(snapshot: viewModel.snapshot)

                Spacer(minLength: 0)
            }
            .padding(20)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                Task {
                    await viewModel.startFindingDirection()
                }
            } label: {
                Label(configuration.findButtonTitle, systemImage: "location.north.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background(.bar)
        }
    }
}

private struct QiblaStatusPanel: View {
    let phase: QiblaFinderPhase
    let snapshot: QiblaDirectionSnapshot?
    let cameraPermissionGranted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: statusSymbol)
                    .foregroundStyle(statusColor)
                    .frame(width: 24)

                Text(phase.statusText)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let snapshot {
                Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 8) {
                    GridRow {
                        Text("Qibla")
                            .foregroundStyle(.secondary)
                        Text("\(snapshot.qiblaBearing, format: .number.precision(.fractionLength(0))) degrees")
                            .monospacedDigit()
                    }

                    GridRow {
                        Text("Heading")
                            .foregroundStyle(.secondary)
                        Text(headingText(snapshot.deviceHeading))
                            .monospacedDigit()
                    }
                }
                .font(.subheadline)
            }

            if cameraPermissionGranted {
                Label("Camera permission ready", systemImage: "camera.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }

    private var statusSymbol: String {
        switch phase {
        case .idle:
            "location.north.line"
        case .requestingPermissions, .locating:
            "hourglass"
        case .finding:
            "location.north.fill"
        case .unavailable:
            "exclamationmark.triangle.fill"
        }
    }

    private var statusColor: Color {
        switch phase {
        case .idle, .requestingPermissions, .locating:
            .secondary
        case .finding:
            .green
        case .unavailable:
            .orange
        }
    }

    private func headingText(_ heading: Double?) -> String {
        guard let heading else {
            return "Waiting"
        }

        return "\(heading.formatted(.number.precision(.fractionLength(0)))) degrees"
    }
}

private struct QiblaCompassView: View {
    let snapshot: QiblaDirectionSnapshot?

    var body: some View {
        ZStack {
            Circle()
                .fill(.background)

            Circle()
                .stroke(.secondary.opacity(0.25), lineWidth: 2)

            ForEach(0..<24, id: \.self) { tick in
                Rectangle()
                    .fill(tick.isMultiple(of: 6) ? Color.primary : Color.secondary.opacity(0.45))
                    .frame(width: tick.isMultiple(of: 6) ? 3 : 1, height: tick.isMultiple(of: 6) ? 18 : 10)
                    .offset(y: -132)
                    .rotationEffect(.degrees(Double(tick) * 15.0))
            }

            VStack(spacing: 8) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 88, weight: .bold))
                    .foregroundStyle(snapshot?.relativeAngle == nil ? Color.secondary : Color.green)
                    .rotationEffect(.degrees(snapshot?.relativeAngle ?? 0.0))

                Text(directionText)
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()
            }
        }
        .frame(width: 300, height: 300)
        .accessibilityLabel("Qibla compass")
        .accessibilityValue(directionText)
    }

    private var directionText: String {
        guard let relativeAngle = snapshot?.relativeAngle else {
            return "Waiting for heading"
        }

        if abs(relativeAngle) < 3.0 {
            return "Aligned"
        }

        let direction = relativeAngle > 0.0 ? "right" : "left"
        return "\(abs(relativeAngle).formatted(.number.precision(.fractionLength(0)))) degrees \(direction)"
    }
}

#Preview {
    QiblaFinderView()
}
