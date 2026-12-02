// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// Talking to a backend: `Server` builds requests, sends them, checks the answer and decodes it.
/// It knows no quizzes, so any module's data layer can use it.
let package = Package(
    name: "Networking",
    platforms: [.iOS(.v17)],
    products: [.library(name: "Networking", targets: ["Networking"])],
    targets: [
        .target(name: "Networking", swiftSettings: settings),
        .testTarget(name: "NetworkingTests", dependencies: ["Networking"], swiftSettings: settings),
    ]
)
