// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SnackbarUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "SnackbarUI",
            targets: ["SnackbarUI"]
        ),
        .library(
            name: "SnackbarUITestSupport",
            targets: ["SnackbarUITestSupport"]
        ),
        .library(
            name: "SnackbarUIDI",
            targets: ["SnackbarUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../../Library/SnapshotTestSupport")
    ],
    targets: [
        .target(
            name: "SnackbarUI",
            dependencies: [],
            path: "Sources/SnackbarUI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SnackbarUITestSupport",
            dependencies: ["SnackbarUI"],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SnackbarUIDI",
            dependencies: ["SnackbarUI"],
            path: "Sources",
            exclude: ["SnackbarUI", "TestSupport"],
            sources: ["SnackbarUIHost", "SnackbarUIDI"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SnackbarUISnapshotTests",
            dependencies: [
                "SnackbarUI",
                "SnackbarUIDI",
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/SnackbarUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
