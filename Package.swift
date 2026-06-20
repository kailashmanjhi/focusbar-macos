// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FocusBar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "FocusBar", targets: ["FocusBar"])
    ],
    targets: [
        .executableTarget(
            name: "FocusBar",
            path: "Sources"
        ),
        .testTarget(
            name: "FocusBarTests",
            dependencies: ["FocusBar"],
            path: "Tests"
        )
    ]
)
