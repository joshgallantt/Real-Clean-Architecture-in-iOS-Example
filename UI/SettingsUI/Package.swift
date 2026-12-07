// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SettingsUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "SettingsUI",
            targets: ["SettingsUI"]
        ),
        .library(
            name: "SettingsUIDI",
            targets: ["SettingsUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Settings"),
        .package(path: "../../Library/Broadcast"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "SettingsUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Settings", package: "Settings")
            ],
            path: "Sources",
            exclude: ["DI"],
            sources: ["UI"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SettingsUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "SettingsUI",
                .product(name: "Settings", package: "Settings")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SettingsUIUnitTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "SettingsTestSupport", package: "Settings"),
                "SettingsUI",
                .product(name: "Settings", package: "Settings")
            ],
            path: "Tests/SettingsUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SettingsUIAcceptanceTests",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "SettingsTestSupport", package: "Settings"),
                "SettingsUI",
                .product(name: "Settings", package: "Settings")
            ],
            path: "Tests/SettingsUIAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SettingsUISnapshotTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "SettingsTestSupport", package: "Settings"),
                "SettingsUI",
                .product(name: "Settings", package: "Settings"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/SettingsUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
