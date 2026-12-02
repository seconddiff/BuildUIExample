// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// Where the quiz list can be opened, and where it leads.
///
/// Contracts: any feature may import it. It needs nothing, not even BuildUI.
let package = Package(
    name: "Quizzes",
    platforms: [.iOS(.v17)],
    products: [.library(name: "Quizzes", targets: ["Quizzes"])],
    targets: [
        .target(name: "Quizzes", swiftSettings: settings),
    ]
)
