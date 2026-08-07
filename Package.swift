// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Flyby",
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(name: "Flyby", path: "Sources/Flyby")
    ]
)
