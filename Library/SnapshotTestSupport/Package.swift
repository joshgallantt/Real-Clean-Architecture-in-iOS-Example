// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SnapshotTestSupport",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "SnapshotTestSupport",
            targets: ["SnapshotTestSupport"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.4")
    ],
    targets: [
        .target(
            name: "SnapshotTestSupport",
            dependencies: [
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing")
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SnapshotTestSupportUnitTests",
            dependencies: ["SnapshotTestSupport"],
            path: "Tests/SnapshotTestSupportUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
