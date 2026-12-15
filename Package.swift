// swift-tools-version: 6.3
import Foundation
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .define("THREE_SWIFT_OBJC", .when(traits: ["ObjC"])),
]

let foundationModules: Set<String> = [
    "ThreeMacrosPlugin", "ThreeMacros", "ThreeMath", "ThreeCodecs", "ThreeShaderTranspiler", "ThreeCore",
]
let renderingModules: Set<String> = [
    "ThreeTextures", "ThreeMaterials", "ThreeCurves", "ThreeGeometries", "ThreeObjects", "ThreeNodes",
]
let metalModules: Set<String> = ["ThreeRenderMetal"]
let authoringModules: Set<String> = [
    "ThreeAnimation", "ThreeAudio", "ThreeControls", "ThreeHelpers", "ThreeDSL", "ThreeLoaders",
    "ThreeExporters", "ThreePostprocessing",
]

let objcSourceDirectories: [String] = [
    "Packages/ThreeAuthoring/Sources/ThreeAnimation/ObjC",
    "Packages/ThreeAuthoring/Sources/ThreeAudio/ObjC",
    "Packages/ThreeAuthoring/Sources/ThreeControls/ObjC",
    "Packages/ThreeAuthoring/Sources/ThreeExporters/ObjC",
    "Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC",
    "Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC",
    "Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC",
    "Packages/ThreeFoundation/Sources/ThreeCore/ObjC",
    "Packages/ThreeFoundation/Sources/ThreeMath/ObjC",
    "Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC",
    "Packages/ThreeRendering/Sources/ThreeCurves/ObjC",
    "Packages/ThreeRendering/Sources/ThreeGeometries/ObjC",
    "Packages/ThreeRendering/Sources/ThreeMaterials/ObjC",
    "Packages/ThreeRendering/Sources/ThreeNodes/ObjC",
    "Packages/ThreeRendering/Sources/ThreeObjects/ObjC",
    "Packages/ThreeRendering/Sources/ThreeTextures/ObjC",
]

extension Array where Element == String {
    static func threeSwiftExcludes() -> [String] {
        let keepRoots = ["Sources/ThreeSwift"] + objcSourceDirectories
        let ancestors = Set(
            keepRoots.flatMap { path -> [String] in
                var parts = path.split(separator: "/").map(String.init)
                var result: [String] = []
                while parts.count > 1 {
                    parts.removeLast()
                    result.append(parts.joined(separator: "/"))
                }
                return result
            }
        )
        let keep = Set(keepRoots)
        let base = URL(fileURLWithPath: #filePath).deletingLastPathComponent().path
        let fileManager = FileManager.default
        var excludes: [String] = []
        func walk(_ relative: String) {
            let full = relative.isEmpty ? base : base + "/" + relative
            let entries = (try? fileManager.contentsOfDirectory(atPath: full)) ?? []
            for entry in entries {
                let path = relative.isEmpty ? entry : relative + "/" + entry
                if keep.contains(path) {
                    continue
                }
                if ancestors.contains(path) {
                    walk(path)
                } else {
                    excludes.append(path)
                }
            }
        }
        walk("")
        return excludes.sorted()
    }
}

extension String {
    func module() -> Target.Dependency {
        if foundationModules.contains(self) {
            return .product(name: self, package: "threefoundation")
        }
        if renderingModules.contains(self) {
            return .product(name: self, package: "threerendering")
        }
        if metalModules.contains(self) {
            return .product(name: self, package: "threemetal")
        }
        if authoringModules.contains(self) {
            return .product(name: self, package: "threeauthoring")
        }
        return .target(name: self)
    }
}

extension Array where Element == String {
    static func modules(_ names: String...) -> [Target.Dependency] {
        names.map { $0.module() }
    }
}

let package = Package(
    name: "ThreeSwift",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "ThreeSwift", targets: ["ThreeSwift"]),
        .library(name: "ThreeSnapshotTesting", targets: ["ThreeSnapshotTesting"]),
    ],
    traits: [
        .trait(name: "ObjC", description: "Compile the built-in Objective-C compatibility facades.")
    ],
    dependencies: [
        .package(path: "Packages/ThreeFoundation"),
        .package(path: "Packages/ThreeRendering"),
        .package(path: "Packages/ThreeMetal"),
        .package(path: "Packages/ThreeAuthoring"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0"),
    ],
    targets: [
        .target(
            name: "ThreeSnapshotTesting",
            dependencies: [String].modules("ThreeMacros"),
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "ThreeSwift",
            dependencies: [String].modules(
                "ThreeMacros",
                "ThreeMath",
                "ThreeCore",
                "ThreeTextures",
                "ThreeMaterials",
                "ThreeNodes",
                "ThreeCurves",
                "ThreeGeometries",
                "ThreeObjects",
                "ThreeRenderMetal",
                "ThreeAnimation",
                "ThreeHelpers",
                "ThreeAudio",
                "ThreeControls",
                "ThreeDSL",
                "ThreeLoaders",
                "ThreeExporters",
                "ThreePostprocessing",
                "ThreeSnapshotTesting",
            ),
            path: ".",
            exclude: [String].threeSwiftExcludes(),
            sources: ["Sources/ThreeSwift"] + objcSourceDirectories,
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeMathTests",
            dependencies: [String].modules("ThreeMath"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeCodecsTests",
            dependencies: [String].modules("ThreeCodecs"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeShaderTranspilerTests",
            dependencies: [String].modules("ThreeShaderTranspiler"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeCoreTests",
            dependencies: [String].modules("ThreeCore"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeTexturesTests",
            dependencies: [String].modules("ThreeTextures"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeMaterialsTests",
            dependencies: [String].modules("ThreeMaterials"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeNodesTests",
            dependencies: [String].modules("ThreeNodes", "ThreeRenderMetal", "ThreeSnapshotTesting"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeCurvesTests",
            dependencies: [String].modules("ThreeCurves"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeGeometriesTests",
            dependencies: [String].modules("ThreeCurves", "ThreeGeometries"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeObjectsTests",
            dependencies: [String].modules("ThreeObjects"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeRenderMetalTests",
            dependencies: [String].modules("ThreeRenderMetal", "ThreeSnapshotTesting", "ThreeNodes", "ThreeHelpers"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeAnimationTests",
            dependencies: [String].modules("ThreeAnimation"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeHelpersTests",
            dependencies: [String].modules("ThreeHelpers", "ThreeAudio"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeAudioTests",
            dependencies: [String].modules("ThreeAudio"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeControlsTests",
            dependencies: [String].modules("ThreeControls"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeDSLTests",
            dependencies: [String].modules("ThreeDSL"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeLoadersTests",
            dependencies: [String].modules("ThreeLoaders", "ThreeCodecs"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeExportersTests",
            dependencies: [String].modules("ThreeExporters", "ThreeCodecs"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreePostprocessingTests",
            dependencies: [String].modules("ThreePostprocessing", "ThreeSnapshotTesting"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeMacrosTests",
            dependencies: [String].modules("ThreeMacros"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeSwiftTests",
            dependencies: [String].modules("ThreeSwift"),
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "ThreeSnapshotTestingTests",
            dependencies: [String].modules("ThreeSnapshotTesting"),
            swiftSettings: sharedSwiftSettings,
        ),
    ],
    swiftLanguageModes: [.v6],
)
