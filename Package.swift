// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "FunEffects",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "FunEffects", targets: ["FunEffects"])
    ],
    targets: [
        .executableTarget(
            name: "FunEffects",
            path: "Sources/FlipCardsNative",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
