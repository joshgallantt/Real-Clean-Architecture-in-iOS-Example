// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Wishlist",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "WishlistTestSupport",
            targets: ["WishlistTestSupport"]
        ),
        .library(
            name: "Wishlist",
            targets: ["Wishlist"]
        ),
        .library(
            name: "WishlistData",
            targets: ["WishlistData"]
        ),
        .library(
            name: "WishlistDI",
            targets: ["WishlistDI"]
        )
    ],
    dependencies: [
        .package(path: "../Session"),
        .package(path: "../Product"),
        .package(path: "../../Library/Broadcast"),
        .package(path: "../../Library/TestClock")
    ],
    targets: [
        .target(
            name: "WishlistTestSupport",
            dependencies: [
                .product(name: "TestClock", package: "TestClock"),
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "Product", package: "Product"),
                "Wishlist"
            ],
            path: "Sources/TestSupport",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .target(
            name: "Wishlist",
            dependencies: [
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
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
            name: "WishlistData",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                "Wishlist",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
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
            name: "WishlistDI",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                "Wishlist",
                "WishlistData",
                .product(name: "Session", package: "Session")
            ],
            path: "Sources/DI",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "WishlistUnitTests",
            dependencies: [
                "Wishlist",
                "WishlistData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/WishlistUnitTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        ),
        .testTarget(
            name: "WishlistAcceptanceTests",
            dependencies: [
                .product(name: "Broadcast", package: "Broadcast"),
                .product(name: "ProductTestSupport", package: "Product"),
                .product(name: "SessionTestSupport", package: "Session"),
                "Wishlist",
                "WishlistDI",
                "WishlistData",
                .product(name: "Session", package: "Session"),
                .product(name: "Product", package: "Product")
            ],
            path: "Tests/WishlistAcceptanceTests",
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("InternalImportsByDefault")
            ]
        )
    ]
)
