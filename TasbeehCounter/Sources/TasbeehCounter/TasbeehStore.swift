//
//  TasbeehStore.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Combine
import Foundation

public protocol TasbeehPersisting: Sendable {
    func loadTasbeehs() throws -> [TasbeehItem]
    func saveTasbeehs(_ tasbeehs: [TasbeehItem]) throws
}

public struct TasbeehFilePersistence: TasbeehPersisting {
    private let fileURL: URL

    public init(storageFileName: String) {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        self.fileURL = directory
            .appendingPathComponent("TasbeehCounter", isDirectory: true)
            .appendingPathComponent(storageFileName)
    }

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func loadTasbeehs() throws -> [TasbeehItem] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder.tasbeehDecoder.decode([TasbeehItem].self, from: data)
    }

    public func saveTasbeehs(_ tasbeehs: [TasbeehItem]) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder.tasbeehEncoder.encode(tasbeehs)
        try data.write(to: fileURL, options: [.atomic])
    }
}

@MainActor
public final class TasbeehStore: ObservableObject {
    @Published public private(set) var tasbeehs: [TasbeehItem]
    @Published public private(set) var persistenceError: String?

    private let persistence: any TasbeehPersisting

    public init(persistence: any TasbeehPersisting) {
        self.persistence = persistence
        do {
            self.tasbeehs = try persistence.loadTasbeehs().sortedForDisplay()
            self.persistenceError = nil
        } catch {
            self.tasbeehs = []
            self.persistenceError = error.localizedDescription
        }
    }

    public convenience init(configuration: TasbeehConfiguration) {
        self.init(persistence: TasbeehFilePersistence(storageFileName: configuration.storageFileName))
    }

    public func addTemplate(_ template: TasbeehTemplate) -> UUID {
        let item = TasbeehItem(
            title: template.title,
            maxCount: template.defaultMaxCount,
            isCustom: false
        )
        tasbeehs.insert(item, at: 0)
        persist()
        return item.id
    }

    public func createCustomTasbeeh(title: String = "New Tasbeeh") -> UUID {
        let sanitizedTitle = sanitized(title: title)
        let item = TasbeehItem(title: sanitizedTitle, isCustom: true)
        tasbeehs.insert(item, at: 0)
        persist()
        return item.id
    }

    public func increment(_ id: UUID) {
        guard let index = tasbeehs.firstIndex(where: { $0.id == id }) else {
            return
        }

        tasbeehs[index].count += 1
        persist()
    }

    public func reset(_ id: UUID) {
        guard let index = tasbeehs.firstIndex(where: { $0.id == id }) else {
            return
        }

        tasbeehs[index].count = 0
        persist()
    }

    public func update(_ id: UUID, title: String, maxCount: Int?) {
        guard let index = tasbeehs.firstIndex(where: { $0.id == id }) else {
            return
        }

        tasbeehs[index].title = sanitized(title: title)
        tasbeehs[index].maxCount = TasbeehProgress.clampedMaxCount(maxCount)
        persist()
    }

    public func item(for id: UUID) -> TasbeehItem? {
        tasbeehs.first { $0.id == id }
    }

    public var customTasbeehs: [TasbeehItem] {
        tasbeehs.filter(\.isCustom)
    }

    private func sanitized(title: String) -> String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "New Tasbeeh" : trimmed
    }

    private func persist() {
        do {
            try persistence.saveTasbeehs(tasbeehs.sortedForDisplay())
            tasbeehs = tasbeehs.sortedForDisplay()
            persistenceError = nil
        } catch {
            persistenceError = error.localizedDescription
        }
    }
}

private extension Array where Element == TasbeehItem {
    func sortedForDisplay() -> [TasbeehItem] {
        sorted { first, second in
            first.createdAt > second.createdAt
        }
    }
}

private extension JSONEncoder {
    static var tasbeehEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

private extension JSONDecoder {
    static var tasbeehDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
