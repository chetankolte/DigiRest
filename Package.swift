// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DigiRest",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "DigiRest", targets: ["DigiRest"])
    ],
    targets: [
        .executableTarget(
            name: "DigiRest",
            path: "Sources/DigiRest"
        )
    ]
)
