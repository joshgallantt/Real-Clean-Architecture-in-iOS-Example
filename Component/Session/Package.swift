// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "Session",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "Session",
            targets: ["Session"]
        ),
        .library(
            name: "SessionData",
            targets: ["SessionData"]
        ),
        .library(
            name: "SessionTestSupport",
            targets: ["SessionTestSupport"]
        ),
        .library(
            name: "SessionDI",
            targets: ["SessionDI"]
        )
    ],
    dependencies: [
        .package(path: "../../Library/Broadcast"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "Session",
            dependencies: [],
            path: "Sources",
            exclude: ["DI", "Data", "TestSupport"],
            sources: ["Domain"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SessionData",
            dependencies: [
                "Session",
                .product(name: "Broadcast", package: "Broadcast")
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
            name: "SessionDI",
            dependencies: ["Session", "SessionData"],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SessionTestSupport",
            dependencies: [
                "Session",
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "TestClock", package: "TestClock")
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SessionUnitTests",
            dependencies: ["Session", "SessionData"],
            path: "Tests/SessionUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "SessionAcceptanceTests",
            dependencies: ["Session", "SessionDI", "SessionData", .product(name: "TestClock", package: "TestClock")],
            path: "Tests/SessionAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
