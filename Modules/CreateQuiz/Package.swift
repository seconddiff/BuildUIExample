// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// The steps of creating a quiz.
///
/// Contracts: any feature may import it. It needs nothing, not even BuildUI.
let package = Package(
    name: "CreateQuiz",
    platforms: [.iOS(.v17)],
    products: [.library(name: "CreateQuiz", targets: ["CreateQuiz"])],
    targets: [
        .target(name: "CreateQuiz", swiftSettings: settings),
    ]
)
