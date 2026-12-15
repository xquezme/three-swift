// swift-tools-version: 6.2
import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "ThreeSwift",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "ThreeMath", targets: ["ThreeMath"]),
        .library(name: "ThreeCodecs", targets: ["ThreeCodecs"]),
        .library(name: "ThreeShaderTranspiler", targets: ["ThreeShaderTranspiler"]),
        .library(name: "ThreeCore", targets: ["ThreeCore"]),
        .library(name: "ThreeTextures", targets: ["ThreeTextures"]),
        .library(name: "ThreeMaterials", targets: ["ThreeMaterials"]),
        .library(name: "ThreeNodes", targets: ["ThreeNodes"]),
        .library(name: "ThreeCurves", targets: ["ThreeCurves"]),
        .library(name: "ThreeGeometries", targets: ["ThreeGeometries"]),
        .library(name: "ThreeObjects", targets: ["ThreeObjects"]),
        .library(name: "ThreeRenderMetal", targets: ["ThreeRenderMetal"]),
        .library(name: "ThreeAnimation", targets: ["ThreeAnimation"]),
        .library(name: "ThreeHelpers", targets: ["ThreeHelpers"]),
        .library(name: "ThreeAudio", targets: ["ThreeAudio"]),
        .library(name: "ThreeControls", targets: ["ThreeControls"]),
        .library(name: "ThreeDSL", targets: ["ThreeDSL"]),
        .library(name: "ThreeLoaders", targets: ["ThreeLoaders"]),
        .library(name: "ThreeExporters", targets: ["ThreeExporters"]),
        .library(name: "ThreePostprocessing", targets: ["ThreePostprocessing"]),
        .library(name: "ThreeSwift", targets: ["ThreeSwift"]),
        .library(name: "ThreeObjC", targets: ["ThreeObjC"]),
        .library(name: "ThreeSnapshotTesting", targets: ["ThreeSnapshotTesting"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0"),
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
            path: "Sources/ThreeMacrosPlugin"
        ),
        .target(
            name: "ThreeMacros",
            dependencies: ["ThreeMacrosPlugin"]
        ),
        .target(
            name: "ThreeMath",
            dependencies: ["ThreeMacros"]
        ),
        .target(name: "ThreeCodecs"),
        .target(name: "ThreeShaderTranspiler"),
        .target(
            name: "ThreeCore",
            dependencies: ["ThreeMath", "ThreeMacros"]
        ),
        .target(
            name: "ThreeTextures",
            dependencies: ["ThreeCore", "ThreeMath", "ThreeMacros"]
        ),
        .target(
            name: "ThreeMaterials",
            dependencies: ["ThreeCore", "ThreeMath", "ThreeTextures", "ThreeMacros"]
        ),
        .target(
            name: "ThreeNodes",
            dependencies: ["ThreeCore", "ThreeTextures", "ThreeMaterials", "ThreeGeometries", "ThreeMath", "ThreeMacros"]
        ),
        .target(
            name: "ThreeCurves",
            dependencies: ["ThreeCore", "ThreeMath", "ThreeMacros"]
        ),
        .target(
            name: "ThreeGeometries",
            dependencies: ["ThreeCore", "ThreeCurves", "ThreeMath", "ThreeMacros"]
        ),
        .target(
            name: "ThreeObjects",
            dependencies: [
                "ThreeCore",
                "ThreeMath",
                "ThreeTextures",
                "ThreeMaterials",
                "ThreeGeometries",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeRenderMetal",
            dependencies: [
                "ThreeCore",
                "ThreeMath",
                "ThreeMacros",
                "ThreeTextures",
                "ThreeMaterials",
                "ThreeGeometries",
                "ThreeObjects",
                "ThreeShaderTranspiler",
                "ThreeNodes",
            ]
        ),
        .target(
            name: "ThreeAnimation",
            dependencies: [
                "ThreeObjects",
                "ThreeCore",
                "ThreeMath",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeHelpers",
            dependencies: [
                "ThreeObjects",
                "ThreeGeometries",
                "ThreeMaterials",
                "ThreeTextures",
                "ThreeCore",
                "ThreeMath",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeAudio",
            dependencies: ["ThreeObjects", "ThreeCore", "ThreeMath", "ThreeMacros"]
        ),
        .target(
            name: "ThreeControls",
            dependencies: [
                "ThreeObjects",
                "ThreeGeometries",
                "ThreeMaterials",
                "ThreeCore",
                "ThreeMath",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeDSL",
            dependencies: [
                "ThreeObjects",
                "ThreeGeometries",
                "ThreeMaterials",
                "ThreeTextures",
                "ThreeCore",
                "ThreeMath",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeLoaders",
            dependencies: [
                "ThreeCodecs",
                "ThreeObjects",
                "ThreeAnimation",
                "ThreeGeometries",
                "ThreeTextures",
                "ThreeMaterials",
                "ThreeCore",
                "ThreeMath",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeExporters",
            dependencies: [
                "ThreeObjects",
                "ThreeGeometries",
                "ThreeMaterials",
                "ThreeTextures",
                "ThreeLoaders",
                "ThreeAnimation",
                "ThreeCore",
                "ThreeMath",
                "ThreeCodecs",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreePostprocessing",
            dependencies: [
                "ThreeObjects",
                "ThreeRenderMetal",
                "ThreeMaterials",
                "ThreeGeometries",
                "ThreeTextures",
                "ThreeShaderTranspiler",
                "ThreeCore",
                "ThreeMath",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeSwift",
            dependencies: [
                "ThreeMath",
                "ThreeCore",
                "ThreeTextures",
                "ThreeMaterials",
                "ThreeNodes",
                "ThreeCurves",
                "ThreeGeometries",
                "ThreeObjects",
                "ThreeAnimation",
                "ThreeAudio",
                "ThreeHelpers",
                "ThreeRenderMetal",
                "ThreeControls",
                "ThreeDSL",
                "ThreeLoaders",
                "ThreeExporters",
                "ThreePostprocessing",
                "ThreeMacros",
            ]
        ),
        .target(
            name: "ThreeObjC",
            dependencies: ["ThreeSwift", "ThreeSnapshotTesting"]
        ),
        .target(name: "ThreeSnapshotTesting"),
        .testTarget(
            name: "ThreeMathTests",
            dependencies: ["ThreeMath"]
        ),
        .testTarget(
            name: "ThreeCodecsTests",
            dependencies: ["ThreeCodecs"]
        ),
        .testTarget(
            name: "ThreeShaderTranspilerTests",
            dependencies: ["ThreeShaderTranspiler"]
        ),
        .testTarget(
            name: "ThreeCoreTests",
            dependencies: ["ThreeCore"]
        ),
        .testTarget(
            name: "ThreeTexturesTests",
            dependencies: ["ThreeTextures"]
        ),
        .testTarget(
            name: "ThreeMaterialsTests",
            dependencies: ["ThreeMaterials"]
        ),
        .testTarget(
            name: "ThreeNodesTests",
            dependencies: ["ThreeNodes", "ThreeRenderMetal", "ThreeSnapshotTesting"]
        ),
        .testTarget(
            name: "ThreeCurvesTests",
            dependencies: ["ThreeCurves"]
        ),
        .testTarget(
            name: "ThreeGeometriesTests",
            dependencies: ["ThreeCurves", "ThreeGeometries"]
        ),
        .testTarget(
            name: "ThreeObjectsTests",
            dependencies: ["ThreeObjects"]
        ),
        .testTarget(
            name: "ThreeRenderMetalTests",
            dependencies: ["ThreeRenderMetal", "ThreeSnapshotTesting"]
        ),
        .testTarget(
            name: "ThreeAnimationTests",
            dependencies: ["ThreeAnimation"]
        ),
        .testTarget(
            name: "ThreeHelpersTests",
            dependencies: ["ThreeHelpers"]
        ),
        .testTarget(
            name: "ThreeAudioTests",
            dependencies: ["ThreeAudio"]
        ),
        .testTarget(
            name: "ThreeControlsTests",
            dependencies: ["ThreeControls"]
        ),
        .testTarget(
            name: "ThreeDSLTests",
            dependencies: ["ThreeDSL"]
        ),
        .testTarget(
            name: "ThreeLoadersTests",
            dependencies: ["ThreeLoaders", "ThreeCodecs"]
        ),
        .testTarget(
            name: "ThreeExportersTests",
            dependencies: ["ThreeExporters", "ThreeCodecs"]
        ),
        .testTarget(
            name: "ThreePostprocessingTests",
            dependencies: ["ThreePostprocessing", "ThreeSnapshotTesting"]
        ),
        .testTarget(
            name: "ThreeMacrosTests",
            dependencies: [
                "ThreeMacros",
                "ThreeMacrosPlugin",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "ThreeSwiftTests",
            dependencies: ["ThreeSwift"]
        ),
        .testTarget(
            name: "ThreeSnapshotTestingTests",
            dependencies: ["ThreeSnapshotTesting"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
