// swift-tools-version: 6.3
import CompilerPluginSupport
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ThreeFoundation",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "ThreeMacros", targets: ["ThreeMacros"]),
        .library(name: "ThreeMath", targets: ["ThreeMath"]),
        .library(name: "ThreeCodecs", targets: ["ThreeCodecs"]),
        .library(name: "ThreeShaderTranspiler", targets: ["ThreeShaderTranspiler"]),
        .library(name: "ThreeCore", targets: ["ThreeCore"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0")
    ],
    targets: [
        .macro(
            name: "ThreeMacrosPlugin",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeMacros",
            dependencies: ["ThreeMacrosPlugin"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeMath",
            dependencies: ["ThreeMacros"],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeCodecs",
            dependencies: ["ThreeMacros"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeShaderTranspiler",
            dependencies: ["ThreeMacros"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeCore",
            dependencies: ["ThreeMath", "ThreeMacros"],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeMacrosPluginTests",
            dependencies: [
                "ThreeMacrosPlugin",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ],
            swiftSettings: sharedSwiftSettings,
        ),
    ],
    swiftLanguageModes: [.v6],
)
