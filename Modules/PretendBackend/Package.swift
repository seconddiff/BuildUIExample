// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// Stands in for the quiz server, so the app runs without one. Like a real server, it speaks only
/// JSON and shares no types with the app. Delete it once there is a real server.
let package = Package(
    name: "PretendBackend",
    platforms: [.iOS(.v17)],
    products: [.library(name: "PretendBackend", targets: ["PretendBackend"])],
    targets: [
        .target(name: "PretendBackend", swiftSettings: settings),
        .testTarget(name: "PretendBackendTests", dependencies: ["PretendBackend"], swiftSettings: settings),
    ]
)
