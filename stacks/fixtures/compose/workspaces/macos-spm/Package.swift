// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "M4trixMacosSpmFixture",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "M4trixMacosSpmFixture", targets: ["M4trixMacosSpmFixture"])
    ],
    targets: [
        .target(name: "M4trixMacosSpmFixture")
    ]
)
