//
//  TasbeehCounterView.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI

public struct TasbeehCounterView: View {
    @StateObject private var viewModel: TasbeehCounterViewModel

    public init(configuration: TasbeehConfiguration = TasbeehConfiguration()) {
        self._viewModel = StateObject(wrappedValue: TasbeehCounterViewModel(configuration: configuration))
    }

    public var body: some View {
        NavigationStack(path: $viewModel.navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    commonTasbeehSection
                    customTasbeehSection
                    tasbeehListSection
                }
                .padding(20)
            }
            .background(Color.secondary.opacity(0.08))
            .navigationTitle(viewModel.configuration.navigationTitle)
            .toolbar {
                ToolbarItem {
                    Button {
                        viewModel.createCustomTasbeehAndOpen()
                    } label: {
                        Label("New Tasbeeh", systemImage: "plus")
                    }
                }
            }
            .navigationDestination(for: UUID.self) { id in
                TasbeehDetailView(store: viewModel.store, tasbeehID: id)
            }
        }
    }

    private var commonTasbeehSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Common Tasbeehs")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(viewModel.commonTasbeehs) { template in
                        Button {
                            viewModel.addTemplateAndOpen(template)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(template.title)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.8)

                                Text(template.defaultMaxCount.map { "Target \($0)" } ?? "No target")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(width: 150, height: 84, alignment: .leading)
                            .padding(12)
                            .background(.background, in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var customTasbeehSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Your Custom Tasbeehs")

            if viewModel.customTasbeehs.isEmpty {
                Button {
                    viewModel.createCustomTasbeehAndOpen()
                } label: {
                    Label("Create Custom Tasbeeh", systemImage: "plus.circle")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.bordered)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.customTasbeehs) { tasbeeh in
                            NavigationLink(value: tasbeeh.id) {
                                TasbeehSummaryCard(tasbeeh: tasbeeh)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var tasbeehListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "All Tasbeehs")

            if viewModel.tasbeehs.isEmpty {
                ContentUnavailableView(
                    "No Tasbeehs",
                    systemImage: "circle.grid.2x2",
                    description: Text("Choose a common tasbeeh or create a custom one.")
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(viewModel.tasbeehs) { tasbeeh in
                        NavigationLink(value: tasbeeh.id) {
                            TasbeehRow(tasbeeh: tasbeeh)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if let persistenceError = viewModel.persistenceError {
                Label(persistenceError, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        }
    }
}

private struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.secondary)
    }
}

private struct TasbeehSummaryCard: View {
    let tasbeeh: TasbeehItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tasbeeh.title)
                .font(.headline)
                .lineLimit(2)
                .minimumScaleFactor(0.82)

            Spacer(minLength: 0)

            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("\(tasbeeh.count)")
                    .font(.title2.weight(.semibold))
                    .monospacedDigit()

                if let maxCount = tasbeeh.maxCount {
                    Text("/ \(maxCount)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
        }
        .frame(width: 156, height: 112, alignment: .leading)
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct TasbeehRow: View {
    let tasbeeh: TasbeehItem

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: tasbeeh.isCustom ? "circle.grid.2x2" : "sparkles")
                .font(.title3)
                .foregroundStyle(tasbeeh.isCustom ? Color.accentColor : Color.green)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(tasbeeh.title)
                    .font(.headline)
                    .lineLimit(1)

                Text(tasbeeh.maxCount.map { "Target \($0)" } ?? "No target")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 12)

            Text("\(tasbeeh.count)")
                .font(.title3.weight(.semibold))
                .monospacedDigit()

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct TasbeehDetailView: View {
    @StateObject private var viewModel: TasbeehDetailViewModel

    init(store: TasbeehStore, tasbeehID: UUID) {
        self._viewModel = StateObject(
            wrappedValue: TasbeehDetailViewModel(store: store, tasbeehID: tasbeehID)
        )
    }

    var body: some View {
        Group {
            if let tasbeeh = viewModel.tasbeeh {
                ScrollView {
                    VStack(spacing: 28) {
                        editSection
                        CounterButton(tasbeeh: tasbeeh) {
                            viewModel.increment()
                        }
                        resetSection
                    }
                    .padding(20)
                }
                .background(Color.secondary.opacity(0.08))
                .navigationTitle(tasbeeh.title)
                .inlineNavigationTitleWhenAvailable()
                .onAppear {
                    viewModel.loadDraftIfNeeded()
                }
                .onDisappear(perform: viewModel.saveDraft)
                .toolbar {
                    ToolbarItem {
                        Button("Save") {
                            viewModel.saveDraft()
                        }
                    }
                }
            } else {
                ContentUnavailableView("Tasbeeh Not Found", systemImage: "circle.grid.2x2")
            }
        }
    }

    private var editSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            TextField("Title", text: $viewModel.title)
                .textFieldStyle(.roundedBorder)
                .font(.headline)
                .onSubmit(viewModel.saveDraft)

            Toggle("Set Max Count", isOn: $viewModel.maxCountEnabled)
                .onChange(of: viewModel.maxCountEnabled) {
                    viewModel.saveDraft()
                }

            if viewModel.maxCountEnabled {
                Stepper(value: $viewModel.maxCount, in: 1...1_000) {
                    LabeledContent("Max Count", value: "\(viewModel.maxCount)")
                }
                .onChange(of: viewModel.maxCount) {
                    viewModel.saveDraft()
                }
            }
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }

    private var resetSection: some View {
        Button(role: .destructive) {
            viewModel.reset()
        } label: {
            Label("Reset Counter", systemImage: "arrow.counterclockwise")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }
}

private struct CounterButton: View {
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

#Preview {
    TasbeehCounterView()
}

private extension View {
    @ViewBuilder
    func inlineNavigationTitleWhenAvailable() -> some View {
        #if os(iOS)
        navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
}
