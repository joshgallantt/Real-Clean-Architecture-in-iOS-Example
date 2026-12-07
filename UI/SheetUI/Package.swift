// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SheetUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "SheetUITestSupport",
            targets: ["SheetUITestSupport"]
        ),
        .library(
            name: "SheetUI",
            targets: ["SheetUI"]
        ),
        .library(
            name: "SheetUIDI",
            targets: ["SheetUIDI"]
        )
    ],
    dependencies: [
        .package(path: "../TrackingUI")
    ],
    targets: [
        .target(
            name: "SheetUITestSupport",
            dependencies: [
                "SheetUI"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SheetUI",
            dependencies: [],
            path: "Sources/SheetUI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "SheetUIDI",
            dependencies: [
                "SheetUI",
                .product(name: "TrackingUI", package: "TrackingUI")
            ],
            path: "Sources",
            exclude: ["SheetUI", "TestSupport"],
            sources: ["SheetUIHost", "SheetUIDI"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
