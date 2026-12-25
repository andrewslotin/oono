// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Oono",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Oono"),
        .testTarget(name: "OonoTests", dependencies: ["Oono"]),
    ]
)
