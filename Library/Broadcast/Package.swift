// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Broadcast",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "Broadcast",
            targets: ["Broadcast"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Broadcast",
            dependencies: [],
            path: "Sources/Broadcast",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "BroadcastUnitTests",
            dependencies: ["Broadcast"],
            path: "Tests/BroadcastUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
