// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "QiblaFinder",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "QiblaFinder",
            targets: ["QiblaFinder"]
        )
    ],
    targets: [
        .target(name: "QiblaFinder"),
        .testTarget(
            name: "QiblaFinderTests",
            dependencies: ["QiblaFinder"]
        )
    ]
)
