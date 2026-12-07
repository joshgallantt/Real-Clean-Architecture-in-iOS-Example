// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "OrderUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "OrderUI",
            targets: ["OrderUI"]
        ),
        .library(
            name: "OrderUITestSupport",
            targets: ["OrderUITestSupport"]
        ),
        .library(
            name: "OrderUIDI",
            targets: ["OrderUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI"),
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Library/SnapshotTestSupport"),
        .package(path: "../../Component/Order"),
        .package(path: "../../Component/Bag"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Session"),
        .package(path: "../../Component/Money"),
        .package(path: "../AuthUI"),
        .package(path: "../SnackbarUI"),
        .package(path: "../SheetUI"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "OrderUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "Order", package: "Order"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "AuthUI", package: "AuthUI"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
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
            name: "OrderUIDI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                "OrderUI",
                .product(name: "Order", package: "Order"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "AuthUI", package: "AuthUI"),
                .product(name: "SnackbarUI", package: "SnackbarUI"),
                .product(name: "SheetUI", package: "SheetUI")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "OrderUIAcceptanceTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                "OrderUITestSupport",
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "AuthUITestSupport", package: "AuthUI"),
                .product(name: "OrderTestSupport", package: "Order"),
                .product(name: "SessionTestSupport", package: "Session"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "BagTestSupport", package: "Bag"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                "OrderUI",
                .product(name: "Order", package: "Order"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "Session", package: "Session"),
                .product(name: "AuthUI", package: "AuthUI"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
            ],
            path: "Tests/OrderUIAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "OrderUITestSupport",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                "OrderUI"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "OrderUIUnitTests",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingUI", package: "TrackingUI"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "AuthUITestSupport", package: "AuthUI"),
                .product(name: "OrderTestSupport", package: "Order"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "BagTestSupport", package: "Bag"),
                .product(name: "SnackbarUITestSupport", package: "SnackbarUI"),
                "OrderUI",
                "OrderUITestSupport",
                .product(name: "Order", package: "Order"),
                .product(name: "Bag", package: "Bag"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "SnackbarUI", package: "SnackbarUI")
            ],
            path: "Tests/OrderUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "OrderUISnapshotTests",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "TrackingTestSupport", package: "Tracking"),
                "OrderUI",
                .product(name: "Order", package: "Order"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                .product(name: "SnapshotTestSupport", package: "SnapshotTestSupport")
            ],
            path: "Tests/OrderUISnapshotTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
