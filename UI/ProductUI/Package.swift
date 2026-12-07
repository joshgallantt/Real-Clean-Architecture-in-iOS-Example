// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ProductUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "ProductUI",
            targets: ["ProductUI"]
        ),
        .library(
            name: "ProductUIDI",
            targets: ["ProductUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Money"),
        .package(path: "../OrderUI"),
        .package(path: "../ProductActionsUI"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", exact: "8.11.0")
    ],
    targets: [
        .target(
            name: "ProductUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "Kingfisher", package: "Kingfisher")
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
            name: "ProductUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "ProductUI",
                .product(name: "Product", package: "Product"),
                .product(name: "OrderUIDI", package: "OrderUI"),
                .product(name: "ProductActionsUIDI", package: "ProductActionsUI")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "ProductUIUnitTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "ProductTestSupport", package: "Product"),
                "ProductUI",
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/ProductUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "ProductUISnapshotTests",
            dependencies: [
                .product(name: "ProductTestSupport", package: "Product"),
                "ProductUI",
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/ProductUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
