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

extension String {
    func rendering() -> Target.Dependency {
        .product(name: self, package: "threerendering")
    }
}

let package = Package(
    name: "ThreeMetal",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "ThreeRenderMetal", targets: ["ThreeRenderMetal"])
    ],
    dependencies: [
        .package(path: "../ThreeFoundation"),
        .package(path: "../ThreeRendering"),
    ],
    targets: [
        .target(
            name: "ThreeRenderMetal",
            dependencies: [
                "ThreeCore".foundation(),
                "ThreeMath".foundation(),
                "ThreeMacros".foundation(),
                "ThreeShaderTranspiler".foundation(),
                "ThreeTextures".rendering(),
                "ThreeMaterials".rendering(),
                "ThreeGeometries".rendering(),
                "ThreeObjects".rendering(),
                "ThreeNodes".rendering(),
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        )
    ],
    swiftLanguageModes: [.v6],
)
