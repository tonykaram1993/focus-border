// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "focus-border",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "focus-border"),
        .testTarget(name: "focus-borderTests", dependencies: ["focus-border"]),
    ]
)
