// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "OnboardingUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "OnboardingUI",
            targets: ["OnboardingUI"]
        ),
        .library(
            name: "OnboardingUIDI",
            targets: ["OnboardingUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../../Library/SnapshotTestSupport")
    ],
    targets: [
        .target(
            name: "OnboardingUI",
            dependencies: [],
            path: "Sources",
            exclude: ["DI"],
            sources: ["UI"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "OnboardingUIDI",
            dependencies: ["OnboardingUI"],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "OnboardingUISnapshotTests",
            dependencies: [
                "OnboardingUI",
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/OnboardingUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
