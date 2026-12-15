// swift-tools-version: 6.2
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ThreeSwiftAppIcons",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "AppIcons", targets: ["AppIcons"])
    ],
    dependencies: [
        .package(name: "three-swift", path: "../..")
    ],
    targets: [
        .executableTarget(
            name: "AppIcons",
            dependencies: [
                .product(name: "ThreeSwift", package: "three-swift")
            ],
            swiftSettings: sharedSwiftSettings,
        )
    ],
    swiftLanguageModes: [.v6],
)
