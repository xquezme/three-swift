// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "DemoTelemetry",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "DemoTelemetry", targets: ["DemoTelemetry"])
    ],
    targets: [
        .target(name: "DemoTelemetry")
    ],
    swiftLanguageModes: [.v6],
)
