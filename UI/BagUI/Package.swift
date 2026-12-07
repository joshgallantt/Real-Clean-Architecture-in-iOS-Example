// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "BagUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "BagUI",
            targets: ["BagUI"]
        ),
        .library(
            name: "BagUITestSupport",
            targets: ["BagUITestSupport"]
        ),
        .library(
            name: "BagUIDI",
            targets: ["BagUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Bag"),
        .package(path: "../../Component/Settings"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Money"),
        .package(path: "../OrderUI"),
        .package(path: "../ProductActionsUI"),
        .package(path: "../../Library/TestClock"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", exact: "8.11.0")
    ],
    targets: [
        .target(
            name: "BagUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "Settings", package: "Settings"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "Kingfisher", package: "Kingfisher")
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
            name: "BagUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "BagUI",
                .product(name: "Bag", package: "Bag"),
                .product(name: "Settings", package: "Settings"),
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
            name: "BagUIAcceptanceTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "BagTestSupport", package: "Bag"),
                .product(name: "SettingsTestSupport", package: "Settings"),
                .product(name: "ProductTestSupport", package: "Product"),
                "BagUI",
                .product(name: "Bag", package: "Bag"),
                .product(name: "Settings", package: "Settings"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                "BagUITestSupport"
            ],
            path: "Tests/BagUIAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "BagUITestSupport",
            dependencies: [
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "ProductTestSupport", package: "Product"),
                "BagUI",
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "Kingfisher", package: "Kingfisher"),
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "BagUIUnitTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "BagTestSupport", package: "Bag"),
                .product(name: "SettingsTestSupport", package: "Settings"),
                "BagUI",
                "BagUITestSupport",
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money")
            ],
            path: "Tests/BagUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "BagUISnapshotTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "BagTestSupport", package: "Bag"),
                .product(name: "SettingsTestSupport", package: "Settings"),
                .product(name: "ProductTestSupport", package: "Product"),
                "BagUI",
                "BagUITestSupport",
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "Kingfisher", package: "Kingfisher"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/BagUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
