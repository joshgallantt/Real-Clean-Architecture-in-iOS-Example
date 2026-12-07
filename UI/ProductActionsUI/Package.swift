// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ProductActionsUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "ProductActionsUI",
            targets: ["ProductActionsUI"]
        ),
        .library(
            name: "ProductActionsUITestSupport",
            targets: ["ProductActionsUITestSupport"]
        ),
        .library(
            name: "ProductActionsUIDI",
            targets: ["ProductActionsUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Wishlist"),
        .package(path: "../../Component/Bag"),
        .package(path: "../../Component/StockAlert"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Money"),
        .package(path: "../../Component/Session"),
        .package(path: "../AuthUI"),
        .package(path: "../SnackbarUI"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "ProductActionsUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "StockAlert", package: "StockAlert"),
                .product(name: "Product", package: "Product"),
                .product(name: "AuthUI", package: "AuthUI"),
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
            name: "ProductActionsUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                "ProductActionsUI",
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "StockAlert", package: "StockAlert"),
                .product(name: "Product", package: "Product"),
                .product(name: "AuthUI", package: "AuthUI"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "ProductActionsUIAcceptanceTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "SessionTestSupport", package: "Session"),
                .product(name: "AuthUITestSupport", package: "AuthUI"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                .product(name: "StockAlertTestSupport", package: "StockAlert"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "BagTestSupport", package: "Bag"),
                "ProductActionsUI",
                .product(name: "Session", package: "Session"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "StockAlert", package: "StockAlert"),
                .product(name: "Product", package: "Product"),
                .product(name: "AuthUI", package: "AuthUI"),
                .product(name: "SnackbarUI", package: "SnackbarUI"),
                "ProductActionsUITestSupport"
            ],
            path: "Tests/ProductActionsUIAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "ProductActionsUITestSupport",
            dependencies: [
                "ProductActionsUI"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "ProductActionsUIUnitTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "AuthUITestSupport", package: "AuthUI"),
                .product(name: "WishlistTestSupport", package: "Wishlist"),
                .product(name: "StockAlertTestSupport", package: "StockAlert"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "BagTestSupport", package: "Bag"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                "ProductActionsUI",
                "ProductActionsUITestSupport",
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "StockAlert", package: "StockAlert"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
            ],
            path: "Tests/ProductActionsUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "ProductActionsUISnapshotTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "BagTestSupport", package: "Bag"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                .product(name: "Money", package: "Money"),
                "ProductActionsUI",
                "ProductActionsUITestSupport",
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/ProductActionsUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
