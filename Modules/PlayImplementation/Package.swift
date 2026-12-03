// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// Playing a quiz, and its results.
///
/// Only the app imports it. It imports other features' contracts, never their implementations.
let package = Package(
    name: "PlayImplementation",
    platforms: [.iOS(.v17)],
    products: [.library(name: "PlayImplementation", targets: ["PlayImplementation"])],
    dependencies: [
        .package(url: "https://github.com/seconddiff/BuildUI", exact: "0.3.3"),
        .package(path: "../QuizKit"),
        .package(path: "../Play"),
    ],
    targets: [
        .target(
            name: "PlayImplementation",
            dependencies: [
                .product(name: "BuildUI", package: "BuildUI"),
                .product(name: "QuizKit", package: "QuizKit"),
                .product(name: "Play", package: "Play"),
            ],
            swiftSettings: settings
        ),
        .testTarget(
            name: "PlayImplementationTests",
            dependencies: [
                "PlayImplementation",
                .product(name: "BuildUI", package: "BuildUI"),
                .product(name: "BuildUITesting", package: "BuildUI"),
                .product(name: "QuizKit", package: "QuizKit"),
                .product(name: "Play", package: "Play"),
            ],
            swiftSettings: settings
        ),
    ]
)
