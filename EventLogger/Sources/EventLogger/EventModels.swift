//
//  EventModels.swift
//  EventLogger
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

public struct EventLoggerConfiguration: Sendable {
    public let endpointURL: URL
    public let headers: [String: String]
    public let maxEventsPerTrigger: Int
    public let storageFileName: String

    public init(
        endpointURL: URL,
        headers: [String: String] = [:],
        maxEventsPerTrigger: Int = 10,
        storageFileName: String = "event-log-cache.json"
    ) {
        self.endpointURL = endpointURL
        self.headers = headers
        self.maxEventsPerTrigger = min(max(maxEventsPerTrigger, 1), 10)
        self.storageFileName = storageFileName
    }
}

public struct EventLogEvent: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let name: String
    public let occurredAt: Date
    public let parameters: [String: EventJSONValue]
    public let metadata: [String: EventJSONValue]

    public init(
        id: UUID = UUID(),
        name: String,
        occurredAt: Date = Date(),
        parameters: [String: EventJSONValue] = [:],
        metadata: [String: EventJSONValue] = [:]
    ) {
        self.id = id
        self.name = name
        self.occurredAt = occurredAt
        self.parameters = parameters
        self.metadata = metadata
    }
}

public struct EventLogPayload: Codable, Equatable, Sendable {
    public let events: [EventLogEvent]

    public init(events: [EventLogEvent]) {
        self.events = events
    }
}

public enum EventLogResult: Equatable, Sendable {
    case delivered(sentCount: Int)
    case cached(cachedCount: Int, attemptedCount: Int)
}

public enum EventLoggerError: Error, Equatable, Sendable {
    case invalidResponse
    case unsuccessfulStatusCode(Int)
}
