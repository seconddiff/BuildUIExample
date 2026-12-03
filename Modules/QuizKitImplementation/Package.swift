// swift-tools-version: 6.2
import PackageDescription

// Compiled like the app: main actor by default, with approachable concurrency.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// `QuizStore`'s live value: the server. Only the app links it, so features never do.
let package = Package(
    name: "QuizKitImplementation",
    platforms: [.iOS(.v17)],
    products: [.library(name: "QuizKitImplementation", targets: ["QuizKitImplementation"])],
    dependencies: [
        .package(url: "https://github.com/seconddiff/BuildUI", exact: "0.3.2"),
        .package(path: "../Networking"),
        .package(path: "../PretendBackend"),
        .package(path: "../QuizKit"),
    ],
    targets: [
        .target(
            name: "QuizKitImplementation",
            dependencies: [
                .product(name: "BuildUI", package: "BuildUI"),
                .product(name: "Networking", package: "Networking"),
                .product(name: "PretendBackend", package: "PretendBackend"),
                .product(name: "QuizKit", package: "QuizKit"),
            ],
            swiftSettings: settings
        ),
        .testTarget(
            name: "QuizKitImplementationTests",
            dependencies: [
                "QuizKitImplementation",
                .product(name: "Networking", package: "Networking"),
                .product(name: "PretendBackend", package: "PretendBackend"),
                .product(name: "QuizKit", package: "QuizKit"),
            ],
            swiftSettings: settings
        ),
    ]
)
