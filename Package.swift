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
        .binaryTarget(name: "NativePlayerCore", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.2.0/NativePlayerCore.xcframework.zip", checksum: "9853fd4ff2dba823817920c672b36b4baabd4c8078f3e5713f0e259711b81fe9"),
        .binaryTarget(name: "NativePlayerCasting", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.2.0/NativePlayerCasting.xcframework.zip", checksum: "9f73071f019f91e3ea36d2f20403190e98e817396796d38b3158eeabcbd91f18"),
        .binaryTarget(name: "NativePlayerUI", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.2.0/NativePlayerUI.xcframework.zip", checksum: "1c40e23c71e355a4071f1bd99fdf0eeb627002be1831cb46ea3ecff75f471ce6"),
        .binaryTarget(name: "NativePlayerGoogleCast", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.2.0/NativePlayerGoogleCast.xcframework.zip", checksum: "08e14964cf4bda7cb9aef1f02d3df96c25878a4eb21eddc09cd2482958519cf1"),
        .binaryTarget(name: "NativePlayerSamsung", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.2.0/NativePlayerSamsung.xcframework.zip", checksum: "90abe5a6eb0084c5bf6ab18033e804e5dc5895ce826314940eb22e2e889ca6d2"),
        .binaryTarget(name: "SmartView", url: "https://github.com/Sabihhida/Native-Player-SDK-SPM/releases/download/0.2.0/SmartView.xcframework.zip", checksum: "5f91f3d40239bfe4b2f68f4b55a2189e4575dccd73e5686d065d76370f374fa9"),
        .binaryTarget(name: "GoogleCast", url: "https://dl.google.com/dl/chromecast/sdk/ios/GoogleCastSDK-ios-4.8.6_dynamic.zip", checksum: "55f6c21291a1315c68063f07e7d76225564bff70f2fd38caad135c71d66eb310")
    ]
)
