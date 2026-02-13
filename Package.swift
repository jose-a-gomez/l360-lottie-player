// swift-tools-version: 5.7

import PackageDescription

let package = Package(
    name: "L360LottiePlayer",
    platforms: [
        .iOS(.v14),
        .macOS(.v12),
    ],
    products: [
        .library(
            name: "L360LottiePlayer",
            targets: ["L360LottiePlayer"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/LottieFiles/dotlottie-ios", from: "0.9.2"),
    ],
    targets: [
        .target(
            name: "L360LottiePlayer",
            dependencies: [
                .product(name: "DotLottie", package: "dotlottie-ios"),
            ]
        ),
        .testTarget(
            name: "L360LottiePlayerTests",
            dependencies: ["L360LottiePlayer"]
        ),
    ]
)
