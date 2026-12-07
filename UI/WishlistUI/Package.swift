// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "WishlistUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "WishlistUI",
            targets: ["WishlistUI"]
        ),
        .library(
            name: "WishlistUITestSupport",
            targets: ["WishlistUITestSupport"]
        ),
        .library(
            name: "WishlistUIDI",
            targets: ["WishlistUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Wishlist"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Money"),
        .package(path: "../../Component/Session"),
        .package(path: "../../Component/Settings"),
        .package(path: "../ProductUI"),
        .package(path: "../SnackbarUI"),
        .package(path: "../AuthUI"),
        .package(path: "../ProductActionsUI"),
        .package(path: "../StockAlertUI"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "WishlistUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "Product", package: "Product"),
                .product(name: "Session", package: "Session"),
                .product(name: "Settings", package: "Settings"),
                .product(name: "ProductUI", package: "ProductUI"),
                .product(name: "SnackbarUI", package: "SnackbarUI"),
                .product(name: "AuthUI", package: "AuthUI")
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
            name: "WishlistUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "WishlistUI",
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "Product", package: "Product"),
                .product(name: "Session", package: "Session"),
                .product(name: "Settings", package: "Settings"),
                .product(name: "SnackbarUI", package: "SnackbarUI"),
                .product(name: "AuthUI", package: "AuthUI"),
                .product(name: "ProductActionsUIDI", package: "ProductActionsUI"),
                .product(name: "StockAlertUIDI", package: "StockAlertUI")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "WishlistUIAcceptanceTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                .product(name: "WishlistTestSupport", package: "Wishlist"),
                "WishlistUITestSupport",
                "WishlistUI",
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "Product", package: "Product"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
            ],
            path: "Tests/WishlistUIAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "WishlistUITestSupport",
            dependencies: [
                "WishlistUI",
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "Product", package: "Product"),
                .product(name: "Session", package: "Session")
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "WishlistUIUnitTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "AuthUITestSupport", package: "AuthUI"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                .product(name: "WishlistTestSupport", package: "Wishlist"),
                "WishlistUITestSupport",
                .product(name: "SessionTestSupport", package: "Session"),
                .product(name: "SettingsTestSupport", package: "Settings"),
                "WishlistUI",
                .product(name: "Wishlist", package: "Wishlist"),
                .product(name: "Product", package: "Product"),
                .product(name: "Session", package: "Session"),
                .product(name: "Settings", package: "Settings"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
            ],
            path: "Tests/WishlistUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "WishlistUISnapshotTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                .product(name: "WishlistTestSupport", package: "Wishlist"),
                "WishlistUITestSupport",
                "WishlistUI",
                .product(name: "Product", package: "Product"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/WishlistUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
