//
//  EventLogger.swift
//  EventLogger
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

public actor EventLogger {
    private let configuration: EventLoggerConfiguration
    private let transport: any EventLogTransport
    private let cachePersistence: any EventLogCachePersisting
    private let encoder: JSONEncoder

    public init(
        configuration: EventLoggerConfiguration,
        transport: any EventLogTransport = URLSessionEventLogTransport(),
        cachePersistence: (any EventLogCachePersisting)? = nil
    ) {
        self.configuration = configuration
        self.transport = transport
        self.cachePersistence = cachePersistence
            ?? EventLogFileCache(storageFileName: configuration.storageFileName)
        self.encoder = .eventLoggerEncoder
    }

    @discardableResult
    public func log(
        name: String,
        parameters: [String: EventJSONValue] = [:],
        metadata: [String: EventJSONValue] = [:]
    ) async -> EventLogResult {
        let event = EventLogEvent(
            name: name,
            parameters: parameters,
            metadata: metadata
        )
        return await log(event)
    }

    @discardableResult
    public func log(_ event: EventLogEvent) async -> EventLogResult {
        var stack = loadStack()
        let cachedEvents = stack.pop(maxCount: configuration.maxEventsPerTrigger - 1)
        let batch = [event] + cachedEvents

        do {
            let data = try encoder.encode(EventLogPayload(events: batch))
            let response = try await transport.send(
                data: data,
                endpointURL: configuration.endpointURL,
                headers: configuration.headers
            )

            guard response.statusCode == 200 else {
                throw EventLoggerError.unsuccessfulStatusCode(response.statusCode)
            }

            persist(stack)
            return .delivered(sentCount: batch.count)
        } catch {
            stack.push(contentsOf: cachedEvents.reversed())
            stack.push(event)
            persist(stack)
            return .cached(cachedCount: stack.count, attemptedCount: batch.count)
        }
    }

    public func cachedEventCount() -> Int {
        loadStack().count
    }

    public func cachedEvents() -> [EventLogEvent] {
        loadStack().allEvents
    }

    private func loadStack() -> EventLogStack {
        do {
            return EventLogStack(events: try cachePersistence.loadEvents())
        } catch {
            return EventLogStack()
        }
    }

    private func persist(_ stack: EventLogStack) {
        try? cachePersistence.saveEvents(stack.allEvents)
    }
}
