//
//  TasbeehTabView.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI

#if canImport(TasbeehCounter)
import TasbeehCounter
#endif

struct TasbeehTabView: View {
    @StateObject private var viewModel = TasbeehTabViewModel()

    var body: some View {
        #if canImport(TasbeehCounter)
        TasbeehCounterView(configuration: viewModel.configuration)
        #else
        NavigationStack {
            ContentUnavailableView {
                Label(viewModel.unavailableTitle, systemImage: viewModel.systemImage)
            } description: {
                Text(viewModel.unavailableMessage)
            }
            .navigationTitle(viewModel.navigationTitle)
        }
        #endif
    }
}

#Preview {
    TasbeehTabView()
}
