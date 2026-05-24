//
//  ContentView.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()

    var body: some View {
        TabView {
            ForEach(viewModel.tabs) { tab in
                tabContent(for: tab)
                    .tabItem {
                        Label(tab.title, systemImage: tab.systemImage)
                    }
            }
        }
    }

    @ViewBuilder
    private func tabContent(for tab: AppTab) -> some View {
        switch tab {
        case .prayer:
            PrayerTimesView()
        case .qibla:
            QiblaDirectionTabView()
        case .tasbeeh:
            TasbeehTabView()
        }
    }
}

#Preview {
    ContentView()
}
