//
//  ContentViewModel.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ContentViewModel {
    let tabs: [AppTab] = AppTab.allCases
}

enum AppTab: CaseIterable, Identifiable {
    case prayer
    case qibla
    case tasbeeh

    var id: Self { self }

    var title: String {
        switch self {
        case .prayer:
            "Prayer"
        case .qibla:
            "Qibla"
        case .tasbeeh:
            "Tasbeeh"
        }
    }

    var systemImage: String {
        switch self {
        case .prayer:
            "clock"
        case .qibla:
            "location.north.line"
        case .tasbeeh:
            "circle.grid.2x2"
        }
    }
}
