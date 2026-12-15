// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ThreeSwiftShowcase",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "Showcase", targets: ["Showcase"]),
    ],
    dependencies: [
        .package(path: "../.."),
    ],
    targets: [
        .executableTarget(
            name: "Showcase",
            dependencies: [
                .product(name: "ThreeSwift", package: "three-swift-metal"),
                .product(name: "ThreeSnapshotTesting", package: "three-swift-metal"),
            ]
        ),
    ]
)
