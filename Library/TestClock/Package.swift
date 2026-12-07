// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TestClock",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "TestClock",
            targets: ["TestClock"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "TestClock",
            dependencies: [],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "TestClockUnitTests",
            dependencies: ["TestClock"],
            path: "Tests/TestClockUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
