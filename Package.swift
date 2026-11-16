// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NetConfirm",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "NetConfirm", path: "Sources/NetConfirm")
    ]
)
