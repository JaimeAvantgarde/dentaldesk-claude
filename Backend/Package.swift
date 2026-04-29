// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "DentalDeskAPI",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "DentalDeskAPI", targets: ["DentalDeskAPI"]),
        .executable(name: "Run", targets: ["Run"])
    ],
    dependencies: [
        .package(url: "https://github.com/vapor/vapor.git", from: "4.92.0")
    ],
    targets: [
        .target(
            name: "DentalDeskAPI",
            dependencies: [
                .product(name: "Vapor", package: "vapor")
            ],
            path: "Sources/DentalDeskAPI"
        ),
        .executableTarget(
            name: "Run",
            dependencies: [
                .target(name: "DentalDeskAPI"),
                .product(name: "Vapor", package: "vapor")
            ],
            path: "Sources/Run"
        ),
        .testTarget(
            name: "DentalDeskAPITests",
            dependencies: [
                .target(name: "DentalDeskAPI"),
                .product(name: "XCTVapor", package: "vapor")
            ],
            path: "Tests/DentalDeskAPITests"
        )
    ]
)
