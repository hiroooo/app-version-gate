// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "AppVersionGate",
    defaultLocalization: "ja",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(
            name: "AppVersionGate",
            targets: ["AppVersionGate"]
        ),
    ],
    targets: [
        .target(
            name: "AppVersionGate",
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency"),
            ]
        ),
        .testTarget(
            name: "AppVersionGateTests",
            dependencies: ["AppVersionGate"]
        ),
    ]
)
