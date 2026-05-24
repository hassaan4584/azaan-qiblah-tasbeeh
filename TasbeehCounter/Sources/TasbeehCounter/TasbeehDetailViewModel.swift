//
//  TasbeehDetailViewModel.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Combine
import Foundation

@MainActor
final class TasbeehDetailViewModel: ObservableObject {
    @Published var title = ""
    @Published var maxCountEnabled = false
    @Published var maxCount = 33

    private let store: TasbeehStore
    private let tasbeehID: UUID
    private var didLoadDraft = false
    private var cancellables: Set<AnyCancellable> = []

    init(store: TasbeehStore, tasbeehID: UUID) {
        self.store = store
        self.tasbeehID = tasbeehID

        store.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    var tasbeeh: TasbeehItem? {
        store.item(for: tasbeehID)
    }

    func loadDraftIfNeeded() {
        guard !didLoadDraft, let tasbeeh else {
            return
        }

        title = tasbeeh.title
        maxCountEnabled = tasbeeh.maxCount != nil
        maxCount = tasbeeh.maxCount ?? 33
        didLoadDraft = true
    }

    func saveDraft() {
        store.update(tasbeehID, title: title, maxCount: maxCountEnabled ? maxCount : nil)
    }

    func increment() {
        store.increment(tasbeehID)
    }

    func reset() {
        store.reset(tasbeehID)
    }
}
