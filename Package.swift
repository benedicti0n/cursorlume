// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CursorLume",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "CursorLume",
            targets: ["CursorLume"]
        )
    ],
    targets: [
        .executableTarget(
            name: "CursorLume",
            path: "Sources/CursorForge",
            resources: [
                .process("../../Resources")
            ]
        )
    ]
)
