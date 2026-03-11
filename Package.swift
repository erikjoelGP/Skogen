// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Skogen",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "Skogen",
            path: "Skogen",
            exclude: ["Info.plist", "Skogen.entitlements"],
            resources: [
                .process("Assets.xcassets")
            ],
            linkerSettings: [
                .linkedFramework("WebKit")
            ]
        )
    ]
)
