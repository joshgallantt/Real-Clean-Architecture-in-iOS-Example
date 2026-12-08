// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SearchHistory",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "SearchHistoryTestSupport",
            targets: ["SearchHistoryTestSupport"]
        ),
        .library(
            name: "SearchHistory",
            targets: ["SearchHistory"]
        ),
        .library(
            name: "SearchHistoryData",
            targets: ["SearchHistoryData"]
        ),
        .library(
            name: "SearchHistoryDI",
            targets: ["SearchHistoryDI"]
        )
    ],
    dependencies: [
        .package(path: "../Session"),
        .package(path: "../Product"),
        .package(path: "../../Library/Broadcast")
    ],
    targets: [
        .target(
            name: "SearchHistoryTestSupport",
            dependencies: [
                .product(name: "Product", package: "Product"),
                "SearchHistory"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SearchHistory",
            dependencies: [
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
            name: "SearchHistoryData",
            dependencies: [
                "SearchHistory",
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
            name: "SearchHistoryDI",
            dependencies: [
                "SearchHistory",
                "SearchHistoryData",
                .product(name: "Session", package: "Session")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SearchHistoryUnitTests",
            dependencies: [
                "SearchHistory",
                "SearchHistoryData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/SearchHistoryUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SearchHistoryAcceptanceTests",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "SessionTestSupport", package: "Session"),
                "SearchHistory",
                "SearchHistoryDI",
                "SearchHistoryData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/SearchHistoryAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
