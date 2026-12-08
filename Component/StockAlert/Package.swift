// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "StockAlert",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "StockAlertTestSupport",
            targets: ["StockAlertTestSupport"]
        ),
        .library(
            name: "StockAlert",
            targets: ["StockAlert"]
        ),
        .library(
            name: "StockAlertData",
            targets: ["StockAlertData"]
        ),
        .library(
            name: "StockAlertDI",
            targets: ["StockAlertDI"]
        )
    ],
    dependencies: [
        .package(path: "../Session"),
        .package(path: "../Product"),
        .package(path: "../../Library/Broadcast"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "StockAlertTestSupport",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "Product", package: "Product"),
                "StockAlert"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "StockAlert",
            dependencies: [
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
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
            name: "StockAlertData",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                "StockAlert",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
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
            name: "StockAlertDI",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                "StockAlert",
                "StockAlertData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "StockAlertUnitTests",
            dependencies: [
                "StockAlert",
                "StockAlertData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/StockAlertUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "StockAlertAcceptanceTests",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "SessionTestSupport", package: "Session"),
                "StockAlert",
                "StockAlertDI",
                "StockAlertData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/StockAlertAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
