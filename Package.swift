// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Uno",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(name: "Uno"),
        .testTarget(name: "UnoTests", dependencies: ["Uno"]),
    ]
)
