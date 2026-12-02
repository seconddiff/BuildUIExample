// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// Where playing a quiz can be opened, and its screens.
///
/// Contracts: any feature may import it. It needs nothing, not even BuildUI.
let package = Package(
    name: "Play",
    platforms: [.iOS(.v17)],
    products: [.library(name: "Play", targets: ["Play"])],
    targets: [
        .target(name: "Play", swiftSettings: settings),
    ]
)
