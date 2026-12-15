// swift-tools-version: 6.2
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ThreeSwiftObjCShowcase",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "ObjCShowcase", targets: ["ObjCShowcase"])
    ],
    dependencies: [
        .package(name: "DemoTelemetry", path: "../Shared"),
        .package(name: "three-swift", path: "../..", traits: ["ObjC"]),
    ],
    targets: [
        .executableTarget(
            name: "ObjCShowcase",
            dependencies: [
                .product(name: "DemoTelemetry", package: "DemoTelemetry"),
                .product(name: "ThreeSwift", package: "three-swift"),
            ],
            path: "Sources",
            resources: [
                .copy("Resources/AppIcon.icns"),
                .copy("Resources/AppIcon.png"),
            ],
            swiftSettings: sharedSwiftSettings,
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("Metal"),
                .linkedFramework("MetalKit"),
            ],
        )
    ],
    swiftLanguageModes: [.v6],
)
