// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Money",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "MoneyTestSupport",
            targets: ["MoneyTestSupport"]
        ),
        .library(
            name: "Money",
            targets: ["Money"]
        )
    ],
    targets: [
        .target(
            name: "MoneyTestSupport",
            dependencies: ["Money"],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "Money",
            dependencies: [],
            path: "Sources",
            sources: ["Domain"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "MoneyUnitTests",
            dependencies: ["Money"],
            path: "Tests/MoneyUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "MoneyAcceptanceTests",
            dependencies: ["Money"],
            path: "Tests/MoneyAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
