# Native Player SDK

Binary Swift package for iOS 16+ (Swift 6 toolchain). Release: 0.1.0.
Add https://github.com/Sabihhida/Native-Player-SDK-SPM.git in Xcode's Package Dependencies.
Select NativePlayerCore and NativePlayerUI for playback/controls, plus the optional
Google Cast and Samsung products for TV casting. Configure the host audio session,
orientations and Local Network/Bonjour permissions as documented by the SDK owner.
The release provides unsigned frameworks; sign embedded frameworks with the host app.
The implementation source is not included in this repository.
