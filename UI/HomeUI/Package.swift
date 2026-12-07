// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "HomeUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "HomeUI",
            targets: ["HomeUI"]
        ),
        .library(
            name: "HomeUITestSupport",
            targets: ["HomeUITestSupport"]
        ),
        .library(
            name: "HomeUIDI",
            targets: ["HomeUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Home"),
        .package(path: "../../Component/Money"),
        .package(path: "../ProductUI"),
        .package(path: "../WishlistUI"),
        .package(path: "../ProductActionsUI")
    ],
    targets: [
        .target(
            name: "HomeUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Product", package: "Product"),
                .product(name: "Home", package: "Home"),
                .product(name: "ProductUI", package: "ProductUI")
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
            name: "HomeUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "HomeUI",
                .product(name: "Home", package: "Home"),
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
            name: "HomeUIAcceptanceTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "HomeTestSupport", package: "Home"),
                .product(name: "ProductTestSupport", package: "Product"),
                "HomeUI",
                .product(name: "Product", package: "Product"),
                .product(name: "Home", package: "Home"),
                "HomeUITestSupport"
            ],
            path: "Tests/HomeUIAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "HomeUITestSupport",
            dependencies: [
                .product(name: "ProductTestSupport", package: "Product"),
                "HomeUI",
                .product(name: "Product", package: "Product"),
                .product(name: "Home", package: "Home")
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "HomeUIUnitTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "HomeTestSupport", package: "Home"),
                .product(name: "ProductTestSupport", package: "Product"),
                "HomeUI",
                "HomeUITestSupport",
                .product(name: "Product", package: "Product"),
                .product(name: "Home", package: "Home")
            ],
            path: "Tests/HomeUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "HomeUISnapshotTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "HomeTestSupport", package: "Home"),
                "HomeUI",
                "HomeUITestSupport",
                .product(name: "Product", package: "Product"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/HomeUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
