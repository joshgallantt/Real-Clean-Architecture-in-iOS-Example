// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AuthUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "AuthUI",
            targets: ["AuthUI"]
        ),
        .library(
            name: "AuthUITestSupport",
            targets: ["AuthUITestSupport"]
        ),
        .library(
            name: "AuthUIDI",
            targets: ["AuthUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Session"),
        .package(path: "../SheetUI"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "AuthUI",
            dependencies: [],
            path: "Sources/AuthUI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "AuthUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "AuthUI",
                .product(name: "Session", package: "Session"),
                .product(name: "SheetUI", package: "SheetUI")
            ],
            path: "Sources",
            exclude: ["AuthUI"],
            sources: ["AuthUIHost", "DI"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "AuthUITestSupport",
            dependencies: [
                .product(name: "Session", package: "Session"),
                "AuthUI",
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "AuthUIUnitTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "SheetUITestSupport", package: "SheetUI"),
                "AuthUITestSupport",
                .product(name: "SessionTestSupport", package: "Session"),
                "AuthUIDI",
                .product(name: "Session", package: "Session"),
                .product(name: "SheetUI", package: "SheetUI")
            ],
            path: "Tests/AuthUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "AuthUISnapshotTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "SheetUITestSupport", package: "SheetUI"),
                .product(name: "Session", package: "Session"),
                "AuthUIDI",
                .product(name: "SessionTestSupport", package: "Session"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/AuthUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
