// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Order",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "OrderTestSupport",
            targets: ["OrderTestSupport"]
        ),
        .library(
            name: "Order",
            targets: ["Order"]
        ),
        .library(
            name: "OrderData",
            targets: ["OrderData"]
        ),
        .library(
            name: "OrderDI",
            targets: ["OrderDI"]
        )
    ],
    dependencies: [
        .package(path: "../Product"),
        .package(path: "../Session"),
        .package(path: "../Money"),
        .package(path: "../../Library/Broadcast"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "OrderTestSupport",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money"),
                "Order"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "Order",
            dependencies: [
                .product(name: "Product", package: "Product"),
                .product(name: "Session", package: "Session"),
                .product(name: "Money", package: "Money")
            ],
            path: "Sources",
            exclude: ["DI", "Data", "TestSupport"],
            sources: ["Domain"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "OrderData",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                "Order",
                .product(name: "Product", package: "Product"),
                .product(name: "Session", package: "Session"),
                .product(name: "Money", package: "Money")
            ],
            path: "Sources",
            exclude: ["Domain", "DI", "TestSupport"],
            sources: ["Data"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "OrderDI",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                "Order",
                "OrderData",
                .product(name: "Session", package: "Session")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "OrderUnitTests",
            dependencies: [
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "ProductTestSupport", package: "Product"),
                "Order",
                "OrderData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money")
            ],
            path: "Tests/OrderUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "OrderAcceptanceTests",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "MoneyTestSupport", package: "Money"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "SessionTestSupport", package: "Session"),
                "Order",
                "OrderDI",
                "OrderData",
                .product(name: "Product", package: "Product"),
                .product(name: "Session", package: "Session"),
                .product(name: "Money", package: "Money")
            ],
            path: "Tests/OrderAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
