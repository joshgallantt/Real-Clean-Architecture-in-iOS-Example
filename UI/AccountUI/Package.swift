// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AccountUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "AccountUI",
            targets: ["AccountUI"]
        ),
        .library(
            name: "AccountUITestSupport",
            targets: ["AccountUITestSupport"]
        ),
        .library(
            name: "AccountUIDI",
            targets: ["AccountUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Session"),
        .package(path: "../AuthUI"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "AccountUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Session", package: "Session")
            ],
            path: "Sources",
            exclude: ["DI"],
            sources: ["UI", "Navigation"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "AccountUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "AccountUI",
                .product(name: "Session", package: "Session"),
                .product(name: "AuthUIDI", package: "AuthUI")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "AccountUITestSupport",
            dependencies: [
                "AccountUI",
                .product(name: "Session", package: "Session"),
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "AccountUIUnitTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                "AccountUITestSupport",
                .product(name: "SessionTestSupport", package: "Session"),
                "AccountUI",
                .product(name: "Session", package: "Session")
            ],
            path: "Tests/AccountUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "AccountUISnapshotTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "SessionTestSupport", package: "Session"),
                "AccountUI",
                "AccountUITestSupport",
                .product(name: "Session", package: "Session"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/AccountUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
