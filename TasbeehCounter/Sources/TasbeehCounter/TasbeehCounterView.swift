//
//  TasbeehCounterView.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI

public struct TasbeehCounterView: View {
    @State private var viewModel: TasbeehCounterViewModel

    public init(configuration: TasbeehConfiguration = TasbeehConfiguration()) {
        self._viewModel = State(initialValue: TasbeehCounterViewModel(configuration: configuration))
    }

    public var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack(path: $viewModel.navigationPath) {
            TasbeehHomeView(viewModel: viewModel)
                .background(Color.secondary.opacity(0.08))
                .navigationTitle(viewModel.configuration.navigationTitle)
                .toolbar {
                    ToolbarItem {
                        Button(
                            "New Tasbeeh",
                            systemImage: "plus",
                            action: viewModel.createCustomTasbeehAndOpen
                        )
                    }
                }
                .navigationDestination(for: UUID.self) { id in
                    TasbeehDetailView(store: viewModel.store, tasbeehID: id)
                }
        }
    }
}

#Preview {
    TasbeehCounterView()
}
