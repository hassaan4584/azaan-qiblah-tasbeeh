//
//  EventLogCache.swift
//  EventLogger
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

public protocol EventLogCachePersisting: Sendable {
    func loadEvents() throws -> [EventLogEvent]
    func saveEvents(_ events: [EventLogEvent]) throws
}

public struct EventLogFileCache: EventLogCachePersisting {
    private let fileURL: URL

    public init(storageFileName: String) {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        self.fileURL = directory
            .appendingPathComponent("EventLogger", isDirectory: true)
            .appendingPathComponent(storageFileName)
    }

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func loadEvents() throws -> [EventLogEvent] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder.eventLoggerDecoder.decode([EventLogEvent].self, from: data)
    }

    public func saveEvents(_ events: [EventLogEvent]) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder.eventLoggerEncoder.encode(events)
        try data.write(to: fileURL, options: [.atomic])
    }
}

public struct EventLogStack: Equatable, Sendable {
    private var events: [EventLogEvent]

    public init(events: [EventLogEvent] = []) {
        self.events = events
    }

    public var count: Int {
        events.count
    }

    public var allEvents: [EventLogEvent] {
        events
    }

    public mutating func push(_ event: EventLogEvent) {
        events.append(event)
    }

    public mutating func push(contentsOf newEvents: [EventLogEvent]) {
        events.append(contentsOf: newEvents)
    }

    public mutating func pop(maxCount: Int) -> [EventLogEvent] {
        guard maxCount > 0 else {
            return []
        }

        let count = min(maxCount, events.count)
        let poppedEvents = events.suffix(count).reversed()
        events.removeLast(count)
        return Array(poppedEvents)
    }
}

extension JSONEncoder {
    static var eventLoggerEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var eventLoggerDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
