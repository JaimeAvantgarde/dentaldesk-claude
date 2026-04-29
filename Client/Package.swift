// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "DentalDeskClient",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        .library(name: "DentalDeskClient", targets: ["DentalDeskClient"])
    ],
    targets: [
        .target(
            name: "DentalDeskClient",
            path: "Sources/DentalDeskClient"
        ),
        .testTarget(
            name: "DentalDeskClientTests",
            dependencies: ["DentalDeskClient"],
            path: "Tests/DentalDeskClientTests"
        )
    ]
)
