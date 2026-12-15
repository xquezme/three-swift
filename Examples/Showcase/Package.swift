// swift-tools-version: 6.2
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ThreeSwiftShowcase",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "Showcase", targets: ["Showcase"])
    ],
    dependencies: [
        .package(name: "DemoTelemetry", path: "../Shared"),
        .package(name: "three-swift", path: "../.."),
    ],
    targets: [
        .executableTarget(
            name: "Showcase",
            dependencies: [
                .product(name: "DemoTelemetry", package: "DemoTelemetry"),
                .product(name: "ThreeSwift", package: "three-swift"),
                .product(name: "ThreeSnapshotTesting", package: "three-swift"),
            ],
            resources: [
                .copy("Resources/AppIcon.icns"),
                .copy("Resources/AppIcon.png"),
            ],
            swiftSettings: sharedSwiftSettings,
        )
    ],
    swiftLanguageModes: [.v6],
)
