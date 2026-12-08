// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Home",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "HomeTestSupport",
            targets: ["HomeTestSupport"]
        ),
        .library(
            name: "Home",
            targets: ["Home"]
        ),
        .library(
            name: "HomeDI",
            targets: ["HomeDI"]
        )
    ],
    dependencies: [
        .package(path: "../Product"),
        .package(path: "../Money"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "HomeTestSupport",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                "Home"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "Home",
            dependencies: [
                .product(name: "Product", package: "Product")
            ],
            path: "Sources",
            exclude: ["DI", "TestSupport"],
            sources: ["Domain"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "HomeDI",
            dependencies: [
                "Home",
                .product(name: "Product", package: "Product")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "HomeUnitTests",
            dependencies: [
                .product(name: "ProductTestSupport", package: "Product"),
                "Home",
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/HomeUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "HomeAcceptanceTests",
            dependencies: [
                .product(name: "ProductTestSupport", package: "Product"),
                "Home",
                "HomeDI",
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/HomeAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
