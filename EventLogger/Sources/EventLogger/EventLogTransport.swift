//
//  EventLogTransport.swift
//  EventLogger
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

public struct EventLogTransportResponse: Equatable, Sendable {
    public let statusCode: Int

    public init(statusCode: Int) {
        self.statusCode = statusCode
    }
}

public protocol EventLogTransport: Sendable {
    func send(
        data: Data,
        endpointURL: URL,
        headers: [String: String]
    ) async throws -> EventLogTransportResponse
}

public struct URLSessionEventLogTransport: EventLogTransport {
    public init() {}

    public func send(
        data: Data,
        endpointURL: URL,
        headers: [String: String]
    ) async throws -> EventLogTransportResponse {
        var request = URLRequest(url: endpointURL)
        request.httpMethod = "POST"
        request.httpBody = data
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        for (header, value) in headers {
            request.setValue(value, forHTTPHeaderField: header)
        }

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw EventLoggerError.invalidResponse
        }

        return EventLogTransportResponse(statusCode: httpResponse.statusCode)
    }
}
