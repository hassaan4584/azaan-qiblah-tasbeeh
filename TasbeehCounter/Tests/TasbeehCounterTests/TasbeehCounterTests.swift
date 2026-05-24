//
//  TasbeehCounterTests.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Testing
@testable import TasbeehCounter

struct TasbeehCounterTests {
    @Test func test_tasbeehProgress_whenCountExceedsMax_shouldClampFractionToOne() {
        let fraction = TasbeehProgress.fraction(count: 44, maxCount: 33)

        #expect(fraction == 1.0)
    }

    @Test func test_tasbeehProgress_whenMaxCountIsOverLimit_shouldClampToOneThousand() {
        let maxCount = TasbeehProgress.clampedMaxCount(1_500)

        #expect(maxCount == 1_000)
    }

    @MainActor
    @Test func test_tasbeehStore_whenIncrementingTasbeeh_shouldPersistUpdatedCount() {
        let persistence = InMemoryTasbeehPersistence()
        let store = TasbeehStore(persistence: persistence)
        let id = store.createCustomTasbeeh(title: "Morning Tasbeeh")

        store.increment(id)
        store.increment(id)

        #expect(store.item(for: id)?.count == 2)
        #expect(persistence.savedTasbeehs.first?.count == 2)
    }
}

private final class InMemoryTasbeehPersistence: TasbeehPersisting, @unchecked Sendable {
    private let lock = NSLock()
    private var tasbeehs: [TasbeehItem] = []

    var savedTasbeehs: [TasbeehItem] {
        lock.withLock {
            tasbeehs
        }
    }

    func loadTasbeehs() throws -> [TasbeehItem] {
        lock.withLock {
            tasbeehs
        }
    }

    func saveTasbeehs(_ tasbeehs: [TasbeehItem]) throws {
        lock.withLock {
            self.tasbeehs = tasbeehs
        }
    }
}
