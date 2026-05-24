//
//  QiblaDirectionTabView.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI

#if canImport(QiblaFinder)
import QiblaFinder
#endif

struct QiblaDirectionTabView: View {
    @StateObject private var viewModel = QiblaDirectionTabViewModel()

    var body: some View {
        #if canImport(QiblaFinder)
        QiblaFinderView(configuration: viewModel.configuration)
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
    QiblaDirectionTabView()
}
