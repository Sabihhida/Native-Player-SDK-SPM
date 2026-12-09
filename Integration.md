# Native Player SDK integration

Add the public package URL in Xcode and select NativePlayerCore and NativePlayerUI.
Requires iOS 16 or later.

## 2. Configure the Storyboard or XIB

Add a UIView to the player screen and set its constraints in Interface Builder.
Set **Class** to `NativePlayerView` and **Module** to `NativePlayerCore`.
Connect it to a `playerView` outlet in your app's view controller.

## 3. Load a video

The following is host-app code. The engine is retained for the playback session;
UI layout stays in the Storyboard/XIB.

```swift
import UIKit
import AVFoundation
import NativePlayerCore

@MainActor
final class VideoViewController: UIViewController {
    @IBOutlet private weak var playerView: NativePlayerView!
    private let player = NativePlayerEngine()

    override func viewDidLoad() {
        super.viewDidLoad()
        playerView.attach(player)
        do {
            let audio = AVAudioSession.sharedInstance()
            try audio.setCategory(.playback, mode: .moviePlayback)
            try audio.setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
            return
        }
        guard let url = URL(string: "https://example.com/video.m3u8") else { return }
        player.load(PlaybackSource(contentID: "video-123", url: url))
    }

    @IBAction private func playTapped() { player.play() }
    @IBAction private func pauseTapped() { player.pause() }

    // Call when this playback session ends. Do not call just for fullscreen moves
    // or while intentionally continuing playback in PiP/background.
    func endPlayback() {
        player.stop()
        playerView.detach()
    }
}
```

Replace the example URL with an accessible clear MP4/HLS URL. Autoplay defaults to
true. Set `isLive: true` for known live streams. Use `seek(to:)` for a position in
seconds; live seeking depends on the stream's seekable window.

## 4. Observe playback and connect controls

Assign `player.delegate` to an object conforming to `PlaybackEngineDelegate` to
receive state, time and error updates. The delegate is weak: retain it in the host
app. Engine operations and delegate callbacks use the main actor. Connect buttons
and labels in your Storyboard/XIB to your host controller.

`PlaybackSource` accepts title, poster URL, initial position, mute, autoplay, live,
PiP and optional analytics metadata. Poster/title fields are metadata; the core
does not create a poster or controls UI. Analytics can be injected through the
public `AVPlayerAnalyticsTracking` protocol; no analytics vendor is required.

## 5. Configure optional background playback and PiP

The host owns audio-session coordination, app lifecycle and orientation. Enable
**Background Modes > Audio, AirPlay, and Picture in Picture** if your app needs it.
For PiP, retain the object returned by `makePictureInPictureController()`, supply
its `eligibility` policy and `restoreUserInterface` callback, then call
`setEnabled(true)`. The current interface supports automatic inline PiP on supported
systems; it does not expose a manual start command. Stop PiP with its completion
callback before replacing content or tearing down its video surface.

## SwiftUI integration

The same `NativePlayerCore` product includes `NativePlayerSwiftUIView`. No app-side
UIKit wrapper is needed:

```swift
import SwiftUI
import NativePlayerCore

struct VideoScreen: View {
    let videoURL: URL

    var body: some View {
        NativePlayerSwiftUIView(source: PlaybackSource(
            contentID: "video-123",
            url: videoURL
        ))
        .aspectRatio(16 / 9, contentMode: .fit)
        .background(Color.black)
    }
}
```

The wrapper retains one engine per SwiftUI view identity. Identical source values
do not restart playback during SwiftUI updates. Changing any source field reloads
the source; removing the view stops playback and detaches its video surface.
Keep the view identity stable during playback. This is an inline video surface;
it does not provide built-in controls, fullscreen or continuing PiP after removal.
The host must configure its audio session as shown in the UIKit example. For
custom playback commands, events or PiP lifecycle management, use the core engine
and rendering view directly with a host-managed wrapper.

## Default player screen, fullscreen and AirPlay

Add `NativePlayerUI` to the app target. The layouts and controls remain XIB-backed:

```swift
import NativePlayerCore
import NativePlayerUI

let source = PlaybackSource(contentID: "video-123", url: videoURL)
let screen = NativePlayerDemoViewController(configurationLoader: { completion in
    completion(.success(source))
})
present(screen, animated: true)
```

For an inline UIKit screen, initialize with `inline: true`, embed the controller
using normal child containment in a Storyboard/XIB container, and constrain the
container in Interface Builder. For an embedded screen, the fullscreen button moves that same controller
and engine into the package's fullscreen XIB; it does not load a second player.
For a standalone modal screen, the button requests landscape on that screen.
The host must allow the required landscape orientations. The existing controller
is still named Demo and retains its optional debug URL-entry harness when no
configuration loader is supplied. Supplying a loader hides the URL-entry field.

For SwiftUI with built-in controls, AirPlay and fullscreen:

```swift
import NativePlayerCore
import NativePlayerUI

NativePlayerScreen(source: PlaybackSource(contentID: "video-123", url: videoURL))
    .aspectRatio(16 / 9, contentMode: .fit)
```

The basic `NativePlayerSwiftUIView` remains a controls-free surface. Both SwiftUI
views stop their inline session on removal; use the UIKit controller and explicit
PiP restoration policy for sessions that must outlive that removal.

## Chromecast and Samsung casting

The adapters are executable package targets, separate from the unchanged app-coupled
files in `MigrationReference`. Google Cast 4.8.6 is pinned as an official dynamic XCFramework binary target
with a checksum; its UI resources stay inside that framework. This avoids the
duplicate GTMSessionFetcher classes observed when linking the upstream SPM
wrapper alongside the same dynamic binary. The app must not also link another
Google Cast or GTMSessionFetcher copy. Samsung
SmartView 3.1.1 is included unmodified as `Vendor/SmartView.xcframework`, with its
vendor license. Only link the vendor products your app needs. SwiftPM may still
resolve/download dependencies for the whole package.

### Host configuration

Configure the audio session as above. In the host app's Info.plist add:

```xml
<key>NSLocalNetworkUsageDescription</key>
<string>Find and connect to TVs on your Wi-Fi network.</string>
<key>NSBonjourServices</key>
<array>
    <string>_googlecast._tcp</string>
    <string>_CC1AD845._googlecast._tcp</string>
    <string>_samsungmsf._tcp</string>
</array>
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsLocalNetworking</key>
    <true/>
</dict>
```

`CC1AD845` is Google's Default Media Receiver ID. When configuring a custom Google
receiver, replace the corresponding Bonjour entry with that receiver ID. Initialize
Google's context once on the main actor during app startup, before creating an
adapter. If the app already configures GCKCastContext, retain that setup and skip
the following call. Calling configure twice throws instead of reinitializing it.

```swift
import NativePlayerGoogleCast

try GoogleCastAdapter.configure() // Or pass receiverApplicationID: yourReceiverID.
```

Use real devices on the same Wi-Fi network and grant Local Network access. Samsung
uses SmartView's built-in Default Media Player on compatible TVs. It does not launch
the legacy app-specific Samsung receiver; app IDs, custom message events and DRM
branches from the migration reference are not used. A Samsung TV that does not
support DMP reports an unsupported-command error. The receiver must be able to
reach and decode the clear media URL; app cookies/authorization headers are not
transferred by these adapters. Prefer accessible HTTPS URLs.

Vendor setup references: [Google Cast iOS setup](https://developers.google.com/cast/docs/ios_sender/),
[Samsung iOS sender](https://developer.samsung.com/smarttv/develop/extension-libraries/smart-view-sdk/ios-sender-app.html),
[Samsung downloads](https://developer.samsung.com/smarttv/develop/extension-libraries/smart-view-sdk/download.html).

### Retain the coordinator and present the package picker

Create these objects on the main actor and retain them for the casting session:

```swift
import NativePlayerCasting
import NativePlayerGoogleCast
import NativePlayerSamsung
import NativePlayerUI

let casting = NativePlayerCastingCoordinator(adapters: [
    GoogleCastAdapter(),
    SamsungCastAdapter(applicationName: "My Video App")
])

let picker = NativePlayerCastPickerViewController()
picker.devices = casting.devices
casting.onDevicesChanged = { [weak picker] in picker?.devices = $0 }
casting.onCastingChanged = { [weak screen] active in
    screen?.setCastingActive(active)
}
casting.onError = { error in
    // Present the error in your host app.
    print(error.localizedDescription)
}
picker.onSelect = { [weak casting, weak screen] device in
    do {
        try casting?.cast(source, to: device,
                          at: screen?.currentPlaybackPosition ?? 0)
    } catch {
        print(error.localizedDescription)
    }
}
picker.onDisconnect = { [weak casting] in casting?.disconnect() }
casting.startDiscovery() // Start from a user action, such as tapping the Cast button.
present(picker, animated: true)
```

The coordinator suppresses local playback only after the receiver reports playing
or paused, not merely after connection. Each adapter has one callback owner: the
coordinator installs its adapter callbacks. Use the coordinator callbacks for UI.
Use `onTimeChanged` to retain the remote playback position. On disconnect, the
screen unlocks its local controls but stays paused; the host decides whether to
seek/resume locally. Remote play, pause, seek and stop are available through the
coordinator and throw when no adapter is selected. `stopDiscovery()` stops scanning;
`disconnect()` ends the receiver session. Call `tearDown()` when the owner ends its
casting session to remove listeners and discovery resources.

This package supplies the sender side. Physical Chromecast/Samsung discovery,
receiver playback, reconnection, local-network permissions and App Store/device
compatibility still need validation with the host app and actual TVs. Simulator
and fake-adapter tests do not establish receiver interoperability.

## Subtitles, audio languages and quality

`PlaybackSource` discovers embedded audio/subtitle tracks and HLS variant heights
by default. The stream must advertise them; the SDK cannot generate missing
languages or quality variants. The XIB-backed `NativePlayerDemoViewController`
(and SwiftUI `NativePlayerScreen`) shows a settings button automatically.

Add manual options alongside stream discovery:

```swift
let source = PlaybackSource(
    contentID: "movie-123",
    url: URL(string: "https://cdn.example.com/master.m3u8")!,
    mediaOptions: PlaybackMediaOptions(
        subtitles: [ExternalSubtitle(
            id: "en", title: "English", languageCode: "en",
            url: URL(string: "https://cdn.example.com/english.srt")!, format: .srt
        )],
        audioSources: [AlternateAudioSource(
            id: "ur", title: "Urdu", languageCode: "ur",
            playbackURL: URL(string: "https://cdn.example.com/urdu/master.m3u8")!
        )],
        qualitySources: [PlaybackQualitySource(
            id: "720", title: "720p",
            playbackURL: URL(string: "https://cdn.example.com/720/index.m3u8")!
        )]
    )
)

// UIKit: present the existing XIB player, including its settings sheet.
let screen = NativePlayerDemoViewController(configurationLoader: { completion in
    completion(.success(source))
})
present(screen, animated: true)

// SwiftUI: NativePlayerScreen(source: source)
```

Import `NativePlayerCore` and `NativePlayerUI` for the complete screen. For a
custom Storyboard player, retain a `NativePlayerEngine`, attach it to your
`NativePlayerView`, then call `player.load(source)`. Drive your controls with
`player.mediaSelectionState` and the delegate's `didUpdateMediaSelection` callback:

```swift
try player.selectSubtitle(id: "en")        // External or discovered option ID
try player.selectSubtitle(id: nil)         // Off, if the stream allows it
try player.selectAudioTrack(id: "ur")
try player.selectAudioAutomatically()
try player.selectQuality(.maximumHeight(720)) // Only a discovered height
try player.selectQuality(.source(id: "720")) // Explicit manual URL
try player.selectQuality(.automatic)
```

Use IDs from `availableSubtitles`, `availableAudioTracks` and `availableQualities`
for discovered options. Discovery is asynchronous; selections can throw before it
finishes. `didFailMediaSelection` reports nonfatal discovery/subtitle errors.
Set `detectsStreamOptions: false` for manual lists only.

Automatic quality uses AVPlayer adaptation. A discovered height is an **adaptive
ceiling**, so playback may use a lower resolution. A manual quality URL switches
the item. Manual audio URLs must contain the complete synchronized video/audio,
not a separate MP3/AAC file. Alternate sources must use matching timelines;
VOD switching preserves position and play/pause intent. Set `audioSourceID: "ur"`
on quality URLs intended for that manual audio source; an unscoped quality URL
belongs to the original source. Selecting a manual audio source resets quality
to Auto. Live source switches join the new stream's live position.

External UTF-8/UTF-16 SRT/WebVTT files render as plain local overlay captions,
including overlapping cues. Cue times use the player's timeline; live caption
polling and timestamp-offset discovery are not provided. Styling/positioning tags
are stripped. Invalid downloads leave the previous subtitle selected.

### External captions in Picture in Picture

When external captions are selected, the PiP controller uses an
`AVSampleBufferDisplayLayer` fed with video frames containing the caption text.
It keeps the same AVPlayer, audio and timeline; PiP play/pause/seek controls drive
that player. Rendered PiP frames are capped at 960 pixels on their longest side.
Embedded captions continue to use the normal AVPlayerLayer PiP path.
The app still supplies PiP eligibility and enables Background Modes > Audio,
AirPlay, and Picture in Picture. Protected/DRM video is outside this clear-content
SDK. Actual background playback, device orientation and PiP activation must be
validated on the target iPhone/iPad; simulator frame tests do not prove those.
AirPlay external overlays remain unsupported; native embedded captions are needed
for AirPlay. A new external caption cannot be selected while switching PiP sources
in an already active normal AVPlayerLayer PiP session; select it before starting PiP.

### External captions on Chromecast and existing Samsung SmartView

Retain the coordinator and assign it to the screen for receiver subtitle controls:

```swift
screen.castingSubtitleController = casting
// Preserve the actual selected manual URL and caption when handing over.
let handover = screen.currentPlaybackSource ?? source
try casting.cast(handover, to: device, at: screen.currentPlaybackPosition)

// After receiver playback starts, the gear sheet shows its subtitle languages/Off.
// Custom host UI can call the same API:
try await casting.selectSubtitle(id: "en")
try await casting.selectSubtitle(id: nil)
```

`PlaybackSource.selectedExternalSubtitleID` optionally specifies the initial
external subtitle when constructing a source for casting directly. The engine's
`currentPlaybackSource` snapshot supplies the currently selected external ID.
Custom hosts must still call `setRemotePlaybackActive(_:)` on the local engine;
the default screen uses `setCastingActive(_:)` as in the casting example above.

* **Chromecast:** the SDK sends WebVTT text tracks and active track IDs using the
  standard receiver API. Language changes and Off do not reload the video.
  Remote HTTP(S) WebVTT URLs are used directly and must allow receiver access and
  CORS. SRT/local subtitle files are converted to WebVTT and delivered from the
  phone's session-scoped LAN server.
* **Samsung existing SmartView DMP:** its installed sender API has no text-track
  command. The SDK prepares a native HLS master pointing to the original video
  renditions and a selected WebVTT subtitle playlist. It sends that URL through
  the existing `playContent` API; changing language/Off reloads the stream and
  restores receiver position and play/pause intent. This requires an HLS video;
  an MP4 plus external subtitle reports an explicit unsupported-source error.
  Samsung's HLS subtitle decoding and default-caption behavior vary by TV model;
  this route requires testing on the actual DMP receiver, not just AVPlayer.

LAN delivery requires phone and TV on the same reachable Wi-Fi network, local
network permission, and an active app while the receiver requests the prepared
resources. The server exposes only random-token caption/manifest resources and
never proxies or transcodes video. It is stopped on source replacement or
receiver disconnection. iOS may suspend the app in the background; use permanently
hosted WebVTT (Chromecast) or a permanently hosted caption-enabled HLS stream
(Samsung) when the receiver must fetch/seek captions independently of the phone.
HLS caption timestamps must match the video's presentation timeline. Existing
WebVTT `X-TIMESTAMP-MAP` metadata is preserved; SRT has no such metadata, and the
SDK does not derive transport-stream timestamp offsets.

Add a meaningful `NSLocalNetworkUsageDescription` and, for HTTP LAN delivery,
`NSAppTransportSecurity` > `NSAllowsLocalNetworking = YES` in the host Info.plist.
Keep the Google/Samsung discovery configuration from the casting integration
section. CORS must also be enabled by the media origin for Chromecast.

API references: [Apple sample-buffer PiP](https://developer.apple.com/documentation/avkit/avpictureinpicturecontroller/contentsource-swift.class/init(samplebufferdisplaylayer:playbackdelegate:)),
[Google Cast text tracks](https://developers.google.com/cast/docs/ios_sender/media_tracks),
[Samsung HLS subtitle specifications](https://developer.samsung.com/smarttv/develop/specifications/general-specifications.html).

