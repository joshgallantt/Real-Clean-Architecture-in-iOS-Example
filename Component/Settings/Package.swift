// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Settings",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "SettingsTestSupport",
            targets: ["SettingsTestSupport"]
        ),
        .library(
            name: "Settings",
            targets: ["Settings"]
        ),
        .library(
            name: "SettingsData",
            targets: ["SettingsData"]
        ),
        .library(
            name: "SettingsDI",
            targets: ["SettingsDI"]
        )
    ],
    dependencies: [
        .package(path: "../Session"),
        .package(path: "../../Library/Broadcast"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "SettingsTestSupport",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "TestClock", package: "TestClock"),
                "Settings"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "Settings",
            dependencies: [
                .product(name: "Session", package: "Session")
            ],
            path: "Sources",
            exclude: ["DI", "Data", "TestSupport"],
            sources: ["Domain"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SettingsData",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                "Settings",
                .product(name: "Session", package: "Session")
            ],
            path: "Sources",
            exclude: ["Domain", "DI", "TestSupport"],
            sources: ["Data"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SettingsDI",
            dependencies: [
                "Settings",
                "SettingsData",
                .product(name: "Session", package: "Session")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SettingsUnitTests",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "SessionTestSupport", package: "Session"),
                "Settings",
                "SettingsData",
                .product(name: "Session", package: "Session")
            ],
            path: "Tests/SettingsUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SettingsAcceptanceTests",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "SessionTestSupport", package: "Session"),
                "Settings",
                "SettingsDI",
                "SettingsData",
                .product(name: "Session", package: "Session")
            ],
            path: "Tests/SettingsAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
