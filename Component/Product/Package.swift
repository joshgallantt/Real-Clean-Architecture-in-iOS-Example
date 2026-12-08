// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Product",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "Product",
            targets: ["Product"]
        ),
        .library(
            name: "ProductData",
            targets: ["ProductData"]
        ),
        .library(
            name: "ProductTestSupport",
            targets: ["ProductTestSupport"]
        ),
        .library(
            name: "ProductDI",
            targets: ["ProductDI"]
        )
    ],
    dependencies: [
        .package(path: "../../Library/Networking"),
        .package(path: "../Money"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "Product",
            dependencies: [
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
            name: "ProductData",
            dependencies: [
                "Product",
                .product(name: "Networking", package: "Networking"),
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
            name: "ProductTestSupport",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                "Product",
                .product(name: "Money", package: "Money")
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "ProductDI",
            dependencies: ["Product", "ProductData"],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "ProductUnitTests",
            dependencies: ["Product", "ProductData", "ProductDI"],
            path: "Tests/ProductUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "ProductAcceptanceTests",
            dependencies: [
                "Product",
                .product(name: "Networking", package: "Networking"),
                "ProductDI",
                "ProductData",
                .product(name: "Money", package: "Money")
            ],
            path: "Tests/ProductAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
