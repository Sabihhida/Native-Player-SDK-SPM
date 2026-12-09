# Native Player SDK

Binary Swift package for iOS 16+ (Swift 6 toolchain). Release: 0.2.0.
Add https://github.com/Sabihhida/Native-Player-SDK-SPM.git in Xcode's Package Dependencies.
Select NativePlayerCore and NativePlayerUI for playback/controls, plus the optional
Google Cast and Samsung products for TV casting. Configure the host audio session,
orientations and Local Network/Bonjour permissions as documented by the SDK owner.
The release provides unsigned frameworks; sign embedded frameworks with the host app.
The implementation source is not included in this repository.


Version 0.2.0 adds embedded/external subtitles, audio-language selection, adaptive
quality ceilings, manual source URLs, and XIB-backed settings shared by UIKit and
SwiftUI. External-caption PiP renders captions in the video frames. Chromecast
uses WebVTT tracks; SRT/local captions are converted and delivered over LAN.
Existing Samsung SmartView uses a caption-enabled HLS manifest. Samsung requires
an HLS video and reachable LAN delivery; MP4 plus sidecar captions is unsupported.
Physical-device PiP and Chromecast/Samsung TV playback still require validation.
Phone-hosted caption resources require the app to remain active when requested.

See [Integration.md](Integration.md) for host-app examples.
