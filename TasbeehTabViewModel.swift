//
//  TasbeehTabViewModel.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Observation

#if canImport(TasbeehCounter)
import TasbeehCounter
#endif

@MainActor
@Observable
final class TasbeehTabViewModel {
    let navigationTitle = "Tasbeeh"
    let systemImage = "circle.grid.2x2"
    let unavailableTitle = "TasbeehCounter Package"
    let unavailableMessage = "Add the local TasbeehCounter Swift package to this app target to enable the independent Tasbeeh module."

    #if canImport(TasbeehCounter)
    var configuration: TasbeehConfiguration {
        TasbeehConfiguration(navigationTitle: navigationTitle)
    }
    #endif
}
