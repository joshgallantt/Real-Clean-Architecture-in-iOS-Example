// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Tracking",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "TrackingTestSupport",
            targets: ["TrackingTestSupport"]
        ),
        .library(
            name: "Tracking",
            targets: ["Tracking"]
        ),
        .library(
            name: "TrackingData",
            targets: ["TrackingData"]
        ),
        .library(
            name: "TrackingDI",
            targets: ["TrackingDI"]
        )
    ],
    dependencies: [
        .package(path: "../Money")
    ],
    targets: [
        .target(
            name: "TrackingTestSupport",
            dependencies: [
                "Tracking",
                "TrackingData",
                .product(name: "Money", package: "Money")
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "Tracking",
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
            name: "TrackingData",
            dependencies: [
                "Tracking",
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
            name: "TrackingDI",
            dependencies: [
                "Tracking",
                "TrackingData"
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "TrackingUnitTests",
            dependencies: [
                "Tracking",
                "TrackingData",
                "TrackingTestSupport",
                .product(name: "Money", package: "Money")
            ],
            path: "Tests/TrackingUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "TrackingAcceptanceTests",
            dependencies: [
                "Tracking",
                "TrackingData",
                "TrackingDI",
                "TrackingTestSupport"
            ],
            path: "Tests/TrackingAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
