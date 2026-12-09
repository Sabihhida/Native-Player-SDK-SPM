// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NativePlayerSDK",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "NativePlayerCore", targets: ["NativePlayerCore"]),
        .library(name: "NativePlayerCasting", targets: ["NativePlayerCasting", "NativePlayerCore"]),
        .library(name: "NativePlayerUI", targets: ["NativePlayerUI", "NativePlayerCasting", "NativePlayerCore"]),
        .library(name: "NativePlayerGoogleCast", targets: ["NativePlayerGoogleCast", "NativePlayerCasting", "NativePlayerCore", "GoogleCast"]),
        .library(name: "NativePlayerSamsung", targets: ["NativePlayerSamsung", "NativePlayerCasting", "NativePlayerCore", "SmartView"])
    ],
    targets: [
        .binaryTarget(name: "NativePlayerCore", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.1.0/NativePlayerCore.xcframework.zip", checksum: "1bb6a3878bd80002801490ae0fcb107c59acaaae7b32c90c9e5cfa53c1b68c81"),
        .binaryTarget(name: "NativePlayerCasting", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.1.0/NativePlayerCasting.xcframework.zip", checksum: "5d030962e08575519db1c429c38d3b0e536e1814a5f3590716764c7731238c19"),
        .binaryTarget(name: "NativePlayerUI", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.1.0/NativePlayerUI.xcframework.zip", checksum: "6860a9274e0f95ba10bd9fe87f451ccaa1ce2c70df419d6caafbcd2a2f1e395e"),
        .binaryTarget(name: "NativePlayerGoogleCast", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.1.0/NativePlayerGoogleCast.xcframework.zip", checksum: "d72aa9e058235587cff0592e18fff0bf6b089038d352dc5a40dee6f44e10b5f3"),
        .binaryTarget(name: "NativePlayerSamsung", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.1.0/NativePlayerSamsung.xcframework.zip", checksum: "8d75bd144b592db5edae14bf7d90f626519bb0b1b291eaf19e785b9c62928206"),
        .binaryTarget(name: "SmartView", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.1.0/SmartView.xcframework.zip", checksum: "fbe1982df054a98b0cc7a31a2f7cfc3f38a5632f6a2c3d5b13ffda3140e77f8c"),
        .binaryTarget(name: "GoogleCast", url: "https://dl.google.com/dl/chromecast/sdk/ios/GoogleCastSDK-ios-4.8.6_dynamic.zip", checksum: "55f6c21291a1315c68063f07e7d76225564bff70f2fd38caad135c71d66eb310")
    ]
)
