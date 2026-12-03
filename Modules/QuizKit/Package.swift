// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// What every feature shares: the quiz model, the ticker, and `QuizStore`, a
/// `DependencyInterface` whose live value is in `QuizKitImplementation`.
let package = Package(
    name: "QuizKit",
    platforms: [.iOS(.v17)],
    products: [.library(name: "QuizKit", targets: ["QuizKit"])],
    dependencies: [
        .package(url: "https://github.com/seconddiff/BuildUI", exact: "0.3.2"),
    ],
    targets: [
        .target(
            name: "QuizKit",
            dependencies: [.product(name: "BuildUI", package: "BuildUI")],
            swiftSettings: settings
        ),
        .testTarget(name: "QuizKitTests", dependencies: ["QuizKit"], swiftSettings: settings),
    ]
)
