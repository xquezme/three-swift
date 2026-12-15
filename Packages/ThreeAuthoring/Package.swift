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

extension String {
    func metal() -> Target.Dependency {
        .product(name: self, package: "threemetal")
    }
}

let package = Package(
    name: "ThreeAuthoring",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "ThreeAnimation", targets: ["ThreeAnimation"]),
        .library(name: "ThreeAudio", targets: ["ThreeAudio"]),
        .library(name: "ThreeControls", targets: ["ThreeControls"]),
        .library(name: "ThreeHelpers", targets: ["ThreeHelpers"]),
        .library(name: "ThreeDSL", targets: ["ThreeDSL"]),
        .library(name: "ThreeLoaders", targets: ["ThreeLoaders"]),
        .library(name: "ThreeExporters", targets: ["ThreeExporters"]),
        .library(name: "ThreePostprocessing", targets: ["ThreePostprocessing"]),
    ],
    dependencies: [
        .package(path: "../ThreeFoundation"),
        .package(path: "../ThreeRendering"),
        .package(path: "../ThreeMetal"),
    ],
    targets: [
        .target(
            name: "ThreeAnimation",
            dependencies: [
                "ThreeObjects".rendering(), "ThreeCore".foundation(), "ThreeMath".foundation(),
                "ThreeMacros".foundation(), "ThreeGeometries".rendering(), "ThreeMaterials".rendering(),
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeAudio",
            dependencies: [
                "ThreeObjects".rendering(), "ThreeCore".foundation(), "ThreeMath".foundation(),
                "ThreeMacros".foundation(),
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeControls",
            dependencies: [
                "ThreeObjects".rendering(), "ThreeGeometries".rendering(), "ThreeMaterials".rendering(),
                "ThreeCore".foundation(), "ThreeMath".foundation(), "ThreeMacros".foundation(),
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeHelpers",
            dependencies: [
                "ThreeObjects".rendering(),
                "ThreeGeometries".rendering(),
                "ThreeMaterials".rendering(),
                "ThreeTextures".rendering(),
                "ThreeCore".foundation(),
                "ThreeMath".foundation(),
                "ThreeMacros".foundation(),
                "ThreeRenderMetal".metal(),
                "ThreeNodes".rendering(),
                "ThreeAudio",
                "ThreeAnimation",
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeDSL",
            dependencies: [
                "ThreeObjects".rendering(),
                "ThreeGeometries".rendering(),
                "ThreeMaterials".rendering(),
                "ThreeTextures".rendering(),
                "ThreeCore".foundation(),
                "ThreeMath".foundation(),
                "ThreeMacros".foundation(),
                "ThreeHelpers",
            ],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeLoaders",
            dependencies: [
                "ThreeCodecs".foundation(),
                "ThreeRenderMetal".metal(),
                "ThreeObjects".rendering(),
                "ThreeGeometries".rendering(),
                "ThreeTextures".rendering(),
                "ThreeMaterials".rendering(),
                "ThreeCore".foundation(),
                "ThreeMath".foundation(),
                "ThreeMacros".foundation(),
                "ThreeHelpers",
                "ThreeAnimation",
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeExporters",
            dependencies: [
                "ThreeObjects".rendering(),
                "ThreeGeometries".rendering(),
                "ThreeMaterials".rendering(),
                "ThreeTextures".rendering(),
                "ThreeCore".foundation(),
                "ThreeMath".foundation(),
                "ThreeCodecs".foundation(),
                "ThreeMacros".foundation(),
                "ThreeRenderMetal".metal(),
                "ThreeLoaders",
                "ThreeAnimation",
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreePostprocessing",
            dependencies: [
                "ThreeObjects".rendering(),
                "ThreeMaterials".rendering(),
                "ThreeGeometries".rendering(),
                "ThreeTextures".rendering(),
                "ThreeShaderTranspiler".foundation(),
                "ThreeCore".foundation(),
                "ThreeMath".foundation(),
                "ThreeMacros".foundation(),
                "ThreeRenderMetal".metal(),
                "ThreeHelpers",
            ],
            exclude: ["ObjC"],
            swiftSettings: sharedSwiftSettings,
        ),
    ],
    swiftLanguageModes: [.v6],
)
