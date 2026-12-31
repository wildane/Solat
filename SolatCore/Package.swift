// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SolatCore",
    platforms: [.macOS(.v13), .iOS(.v18)],
    products: [
        .library(name: "SolatCore", targets: ["SolatCore"])
    ],
    targets: [
        .target(name: "SolatCore"),
        .testTarget(name: "SolatCoreTests", dependencies: ["SolatCore"])
    ]
)
