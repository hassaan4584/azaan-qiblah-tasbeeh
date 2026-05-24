// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "TasbeehCounter",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "TasbeehCounter",
            targets: ["TasbeehCounter"]
        )
    ],
    targets: [
        .target(name: "TasbeehCounter"),
        .testTarget(
            name: "TasbeehCounterTests",
            dependencies: ["TasbeehCounter"]
        )
    ]
)
