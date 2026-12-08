// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "M4trixSwiftRustNoFfiFixture",
    products: [
        .library(name: "M4trixSwiftRustNoFfiFixture", targets: ["M4trixSwiftRustNoFfiFixture"])
    ],
    targets: [
        .target(name: "M4trixSwiftRustNoFfiFixture")
    ]
)
