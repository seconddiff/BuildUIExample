// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// Creating a quiz: the 2-step sheet and its draft store.
///
/// Only the app imports it. It imports other features' contracts, never their implementations.
let package = Package(
    name: "CreateQuizImplementation",
    platforms: [.iOS(.v17)],
    products: [.library(name: "CreateQuizImplementation", targets: ["CreateQuizImplementation"])],
    dependencies: [
        .package(url: "https://github.com/seconddiff/BuildUI", exact: "0.3.1"),
        .package(path: "../QuizKit"),
        .package(path: "../CreateQuiz"),
    ],
    targets: [
        .target(
            name: "CreateQuizImplementation",
            dependencies: [
                .product(name: "BuildUI", package: "BuildUI"),
                .product(name: "QuizKit", package: "QuizKit"),
                .product(name: "CreateQuiz", package: "CreateQuiz"),
            ],
            swiftSettings: settings
        ),
        .testTarget(
            name: "CreateQuizImplementationTests",
            dependencies: [
                "CreateQuizImplementation",
                .product(name: "BuildUI", package: "BuildUI"),
                .product(name: "BuildUITesting", package: "BuildUI"),
                .product(name: "QuizKit", package: "QuizKit"),
                .product(name: "CreateQuiz", package: "CreateQuiz"),
            ],
            swiftSettings: settings
        ),
    ]
)
