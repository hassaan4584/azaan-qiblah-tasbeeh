//
//  TasbeehCounterViewModel.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Combine
import Foundation

@MainActor
public final class TasbeehCounterViewModel: ObservableObject {
    @Published var navigationPath: [UUID] = []

    let configuration: TasbeehConfiguration
    let store: TasbeehStore

    private var cancellables: Set<AnyCancellable> = []

    public init(configuration: TasbeehConfiguration = TasbeehConfiguration()) {
        self.configuration = configuration
        self.store = TasbeehStore(configuration: configuration)

        store.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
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
