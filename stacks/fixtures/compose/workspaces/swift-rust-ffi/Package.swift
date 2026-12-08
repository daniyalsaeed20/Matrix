// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "M4trixSwiftRustFfiFixture",
    products: [
        .library(name: "M4trixSwiftRustFfiFixture", targets: ["M4trixSwiftRustFfiFixture"])
    ],
    targets: [
        .target(name: "M4trixSwiftRustFfiFixture")
    ]
)
