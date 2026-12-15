// swift-tools-version: 6.3
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

extension String {
    func foundation() -> Target.Dependency {
        .product(name: self, package: "threefoundation")
    }
}

let package = Package(
    name: "ThreeRendering",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "ThreeTextures", targets: ["ThreeTextures"]),
        .library(name: "ThreeMaterials", targets: ["ThreeMaterials"]),
        .library(name: "ThreeCurves", targets: ["ThreeCurves"]),
        .library(name: "ThreeGeometries", targets: ["ThreeGeometries"]),
        .library(name: "ThreeObjects", targets: ["ThreeObjects"]),
        .library(name: "ThreeNodes", targets: ["ThreeNodes"]),
    ],
    dependencies: [
        .package(path: "../ThreeFoundation")
    ],
    targets: [
        .target(
            name: "ThreeTextures",
            dependencies: ["ThreeCore".foundation(), "ThreeMath".foundation(), "ThreeMacros".foundation()],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeMaterials",
            dependencies: [
                "ThreeCore".foundation(), "ThreeMath".foundation(), "ThreeMacros".foundation(),
                "ThreeTextures",
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeCurves",
            dependencies: ["ThreeCore".foundation(), "ThreeMath".foundation(), "ThreeMacros".foundation()],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeGeometries",
            dependencies: [
                "ThreeCore".foundation(), "ThreeCurves", "ThreeMath".foundation(),
                "ThreeMacros".foundation(),
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeObjects",
            dependencies: [
                "ThreeCore".foundation(), "ThreeMath".foundation(), "ThreeMacros".foundation(),
                "ThreeTextures", "ThreeMaterials", "ThreeGeometries",
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeNodes",
            dependencies: [
                "ThreeCore".foundation(), "ThreeTextures", "ThreeMaterials",
                "ThreeGeometries", "ThreeObjects", "ThreeMath".foundation(), "ThreeMacros".foundation(),
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
    ],
    swiftLanguageModes: [.v6],
)
