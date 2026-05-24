//
//  TasbeehCounterViewModel.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Observation

@MainActor
@Observable
public final class TasbeehCounterViewModel {
    var navigationPath: [UUID] = []

    let configuration: TasbeehConfiguration
    let store: TasbeehStore

    public init(configuration: TasbeehConfiguration = TasbeehConfiguration()) {
        self.configuration = configuration
        self.store = TasbeehStore(configuration: configuration)
    }

    var commonTasbeehs: [TasbeehTemplate] {
        configuration.commonTasbeehs
    }

    var customTasbeehs: [TasbeehItem] {
        store.customTasbeehs
    }

    var tasbeehs: [TasbeehItem] {
        store.tasbeehs
    }

    var persistenceError: String? {
        store.persistenceError
    }

    func addTemplateAndOpen(_ template: TasbeehTemplate) {
        let id = store.addTemplate(template)
        navigationPath.append(id)
    }

    func createCustomTasbeehAndOpen() {
        let id = store.createCustomTasbeeh()
        navigationPath.append(id)
    }
}
