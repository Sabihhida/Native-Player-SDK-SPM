# Release 0.2.0 preparation

This branch prepares the public binary manifest. The release ZIPs must exist before
merging into main and creating the final version tag for Swift Package consumers.

1. Create a draft GitHub release tagged `0.2.0`, targeting this branch.
2. Attach all six XCFramework ZIPs and checksums.json from the locally validated
   `NativePlayerExport/Artifacts/0.2.0-candidate3/ReleaseAssets` directory in the private SDK checkout.
3. Publish the release after all uploads finish, then verify all six manifest download URLs resolve anonymously.
4. Merge this branch into main. The 0.2.0 tag must resolve to the prepared manifest.

Changes: subtitle/audio/quality detection and manual configuration; XIB settings;
external-caption PiP compositor; Chromecast caption tracks and SRT conversion;
Samsung native HLS caption delivery through the existing SmartView player.

Validation: 30 source tests, 7 binary consumer tests, and device/simulator archives passed.
Actual PiP background behavior and physical TV interoperability remain unverified.
Samsung sidecar-caption casting requires HLS and LAN availability while resources are requested.
