// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SearchUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "SearchUI",
            targets: ["SearchUI"]
        ),
        .library(
            name: "SearchUIDI",
            targets: ["SearchUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Money"),
        .package(path: "../../Component/SearchHistory"),
        .package(path: "../ProductUI"),
        .package(path: "../SnackbarUI"),
        .package(path: "../WishlistUI"),
        .package(path: "../ProductActionsUI"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "SearchUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Product", package: "Product"),
                .product(name: "SearchHistory", package: "SearchHistory"),
                .product(name: "ProductUI", package: "ProductUI"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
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
            name: "SearchUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "SearchUI",
                .product(name: "Product", package: "Product"),
                .product(name: "SearchHistory", package: "SearchHistory"),
                .product(name: "SnackbarUI", package: "SnackbarUI"),
                .product(name: "WishlistUIDI", package: "WishlistUI"),
                .product(name: "ProductActionsUIDI", package: "ProductActionsUI")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SearchUIUnitTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "SearchHistoryTestSupport", package: "SearchHistory"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                "SearchUI",
                .product(name: "Product", package: "Product"),
                .product(name: "SearchHistory", package: "SearchHistory"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
            ],
            path: "Tests/SearchUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SearchUISnapshotTests",
            dependencies: [
                "SearchUI",
                .product(name: "Product", package: "Product"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/SearchUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
