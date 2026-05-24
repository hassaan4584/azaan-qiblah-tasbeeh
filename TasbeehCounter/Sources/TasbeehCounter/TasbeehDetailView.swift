//
//  TasbeehDetailView.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct TasbeehDetailView: View {
    @State private var viewModel: TasbeehDetailViewModel

    init(store: TasbeehStore, tasbeehID: UUID) {
        self._viewModel = State(
            initialValue: TasbeehDetailViewModel(store: store, tasbeehID: tasbeehID)
        )
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        Group {
            if let tasbeeh = viewModel.tasbeeh {
                ScrollView {
                    VStack(spacing: 28) {
                        TasbeehDetailEditSection(viewModel: viewModel)
                        CounterButton(tasbeeh: tasbeeh, increment: viewModel.increment)
                        resetButton
                    }
                    .padding(20)
                }
                .background(Color.secondary.opacity(0.08))
                .navigationTitle(tasbeeh.title)
                .inlineNavigationTitleWhenAvailable()
                .onAppear(perform: viewModel.loadDraftIfNeeded)
                .onDisappear(perform: viewModel.saveDraft)
                .toolbar {
                    ToolbarItem {
                        Button("Save", action: viewModel.saveDraft)
                    }
                }
            } else {
                ContentUnavailableView("Tasbeeh Not Found", systemImage: "circle.grid.2x2")
            }
        }
    }

    private var resetButton: some View {
        Button("Reset Counter", systemImage: "arrow.counterclockwise", role: .destructive, action: viewModel.reset)
            .frame(maxWidth: .infinity)
            .buttonStyle(.bordered)
            .controlSize(.large)
    }
}
