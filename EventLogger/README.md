# EventLogger

Independent Swift Package module for sending JSON event logs to a REST endpoint.

## Behavior

- Sends events as `POST` JSON:

```json
{
  "events": [
    {
      "id": "...",
      "name": "event_name",
      "occurredAt": "...",
      "parameters": {},
      "metadata": {}
    }
  ]
}
```

- A response with status code `200` is treated as success.
- Network failures, missing responses, encoding failures, and non-`200` status codes cache the attempted events locally.
- The cache is a stack. Failed events are retried in first-in, last-out order.
- A single `log` trigger sends at most `10` events total: the newly triggered event plus up to `9` cached events.

## Usage

```swift
let logger = EventLogger(
    configuration: EventLoggerConfiguration(
        endpointURL: URL(string: "https://example.com/events")!,
        headers: ["Authorization": "Bearer token"]
    )
)

await logger.log(
    name: "prayer_notification_enabled",
    parameters: ["prayer": "fajr"],
    metadata: ["source": "prayer_tab"]
)
```

