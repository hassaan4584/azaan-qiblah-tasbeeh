//
//  EventLoggerTests.swift
//  EventLogger
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Testing
@testable import EventLogger

struct EventLoggerTests {
    @Test func test_eventLogger_whenServerReturnsTwoHundred_shouldDeliverEventWithoutCaching() async {
        let persistence = InMemoryEventLogCache()
        let transport = RecordingEventLogTransport(results: [.success(EventLogTransportResponse(statusCode: 200))])
        let logger = EventLogger(
            configuration: configuration(),
            transport: transport,
            cachePersistence: persistence
        )

        let result = await logger.log(
            name: "prayer_tab_opened",
            parameters: ["tab": "prayer"],
            metadata: ["appVersion": "1.0"]
        )

        let payloads = await transport.payloads
        #expect(result == .delivered(sentCount: 1))
        #expect(payloads.first?.events.map(\.name) == ["prayer_tab_opened"])
        #expect(persistence.savedEvents.isEmpty)
    }

    @Test func test_eventLogger_whenTransportThrows_shouldCacheEventInStack() async {
        let persistence = InMemoryEventLogCache()
        let transport = RecordingEventLogTransport(results: [.failure(MockEventLogError.noResponse)])
        let logger = EventLogger(
            configuration: configuration(),
            transport: transport,
            cachePersistence: persistence
        )

        let result = await logger.log(name: "notification_enabled")

        #expect(result == .cached(cachedCount: 1, attemptedCount: 1))
        #expect(persistence.savedEvents.map(\.name) == ["notification_enabled"])
    }

    @Test func test_eventLogger_whenCachedEventsExist_shouldSendNewEventPlusMostRecentCachedEvents() async {
        let cachedEvents = (1...12).map { index in
            EventLogEvent(name: "cached_\(index)", metadata: ["index": .number(Double(index))])
        }
        let persistence = InMemoryEventLogCache(events: cachedEvents)
        let transport = RecordingEventLogTransport(results: [.success(EventLogTransportResponse(statusCode: 200))])
        let logger = EventLogger(
            configuration: configuration(),
            transport: transport,
            cachePersistence: persistence
        )

        let result = await logger.log(name: "new_event")

        let payloads = await transport.payloads
        let sentNames = payloads.first?.events.map(\.name)
        #expect(result == .delivered(sentCount: 10))
        #expect(sentNames == [
            "new_event",
            "cached_12",
            "cached_11",
            "cached_10",
            "cached_9",
            "cached_8",
            "cached_7",
            "cached_6",
            "cached_5",
            "cached_4"
        ])
        #expect(persistence.savedEvents.map(\.name) == ["cached_1", "cached_2", "cached_3"])
    }

    @Test func test_eventLogger_whenServerReturnsNonTwoHundred_shouldRestorePoppedEventsAndPushNewEventLast() async {
        let persistence = InMemoryEventLogCache(events: [
            EventLogEvent(name: "cached_1"),
            EventLogEvent(name: "cached_2"),
            EventLogEvent(name: "cached_3")
        ])
        let transport = RecordingEventLogTransport(results: [.success(EventLogTransportResponse(statusCode: 500))])
        let logger = EventLogger(
            configuration: configuration(),
            transport: transport,
            cachePersistence: persistence
        )

        let result = await logger.log(name: "new_event")

        #expect(result == .cached(cachedCount: 4, attemptedCount: 4))
        #expect(persistence.savedEvents.map(\.name) == ["cached_1", "cached_2", "cached_3", "new_event"])
    }

    private func configuration(maxEventsPerTrigger: Int = 10) -> EventLoggerConfiguration {
        EventLoggerConfiguration(
            endpointURL: URL(string: "https://example.com/events")!,
            headers: ["Authorization": "Bearer token"],
            maxEventsPerTrigger: maxEventsPerTrigger
        )
    }
}

private final class InMemoryEventLogCache: EventLogCachePersisting, @unchecked Sendable {
    private let lock = NSLock()
    private var events: [EventLogEvent]

    init(events: [EventLogEvent] = []) {
        self.events = events
    }

    var savedEvents: [EventLogEvent] {
        lock.withLock {
            events
        }
    }

    func loadEvents() throws -> [EventLogEvent] {
        lock.withLock {
            events
        }
    }

    func saveEvents(_ events: [EventLogEvent]) throws {
        lock.withLock {
            self.events = events
        }
    }
}

private actor RecordingEventLogTransport: EventLogTransport {
    private(set) var payloads: [EventLogPayload] = []
    private var results: [Result<EventLogTransportResponse, Error>]

    init(results: [Result<EventLogTransportResponse, Error>]) {
        self.results = results
    }

    func send(
        data: Data,
        endpointURL: URL,
        headers: [String: String]
    ) async throws -> EventLogTransportResponse {
        let payload = try JSONDecoder.eventLoggerDecoder.decode(EventLogPayload.self, from: data)
        payloads.append(payload)

        guard !results.isEmpty else {
            return EventLogTransportResponse(statusCode: 200)
        }

        return try results.removeFirst().get()
    }
}

private enum MockEventLogError: Error {
    case noResponse
}
