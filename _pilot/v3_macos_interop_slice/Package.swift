// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "M4trixPilotInterop",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "InteropKit", targets: ["InteropKit"])
    ],
    targets: [
        .target(
            name: "InteropKit",
            path: "Sources/InteropKit"
        ),
        .testTarget(
            name: "InteropKitTests",
            dependencies: ["InteropKit"],
            path: "tests"
        )
    ]
)
