// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// The quiz list, and the sync store and banner.
///
/// Only the app imports it. It imports other features' contracts, never their implementations.
let package = Package(
    name: "QuizzesImplementation",
    platforms: [.iOS(.v17)],
    products: [.library(name: "QuizzesImplementation", targets: ["QuizzesImplementation"])],
    dependencies: [
        .package(url: "https://github.com/seconddiff/BuildUI", exact: "0.3.1"),
        .package(path: "../QuizKit"),
        .package(path: "../Quizzes"),
    ],
    targets: [
        .target(
            name: "QuizzesImplementation",
            dependencies: [
                .product(name: "BuildUI", package: "BuildUI"),
                .product(name: "QuizKit", package: "QuizKit"),
                .product(name: "Quizzes", package: "Quizzes"),
            ],
            swiftSettings: settings
        ),
        .testTarget(
            name: "QuizzesImplementationTests",
            dependencies: [
                "QuizzesImplementation",
                .product(name: "BuildUI", package: "BuildUI"),
                .product(name: "BuildUITesting", package: "BuildUI"),
                .product(name: "QuizKit", package: "QuizKit"),
                .product(name: "Quizzes", package: "Quizzes"),
            ],
            swiftSettings: settings
        ),
    ]
)
