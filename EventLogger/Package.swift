// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "EventLogger",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "EventLogger",
            targets: ["EventLogger"]
        )
    ],
    targets: [
        .target(name: "EventLogger"),
        .testTarget(
            name: "EventLoggerTests",
            dependencies: ["EventLogger"]
        )
    ]
)
