// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "DentalDeskMac",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "DentalDeskMac", targets: ["DentalDeskMac"])
    ],
    dependencies: [
        .package(name: "DentalDeskClient", path: "../../Client")
    ],
    targets: [
        .executableTarget(
            name: "DentalDeskMac",
            dependencies: [
                .product(name: "DentalDeskClient", package: "DentalDeskClient")
            ],
            path: "Sources/DentalDeskMac"
        ),
        .testTarget(
            name: "DentalDeskMacTests",
            dependencies: [
                "DentalDeskMac",
                .product(name: "DentalDeskClient", package: "DentalDeskClient")
            ],
            path: "Tests/DentalDeskMacTests"
        )
    ]
)
