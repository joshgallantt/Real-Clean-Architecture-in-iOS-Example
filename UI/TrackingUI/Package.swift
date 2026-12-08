// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TrackingUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "TrackingUI",
            targets: ["TrackingUI"]
        )
    ],
    dependencies: [
        .package(path: "../../Component/Tracking"),
        .package(path: "../../Component/Product"),
        .package(path: "../../Component/Money"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "TrackingUI",
            dependencies: [
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money")
            ],
            path: "Sources/TrackingUI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "TrackingUIUnitTests",
            dependencies: [
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "TestClock", package: "TestClock"),
                "TrackingUI",
                .product(name: "Tracking", package: "Tracking"),
                .product(name: "Product", package: "Product"),
                .product(name: "Money", package: "Money")
            ],
            path: "Tests/TrackingUIUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
