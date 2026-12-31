# Solat

iOS app (SwiftUI) that shows daily prayer times based on the user's location.

## Folder layout
- `Solat/` - iOS app source
- `SolatCore/` - Swift package with prayer time calculation and tests
- `Solat.xcodeproj/` - Xcode project

## Logic tests
```sh
cd SolatCore
swift test
```

## Build in Xcode
1. Open `Solat.xcodeproj` in Xcode 16.
2. Select an iPhone simulator or device.
3. Set your signing team in the target settings.
4. Build and run.

The prayer calculation uses the JAKIM method: Fajr 20 degrees, Isha 18 degrees, Shafi Asr, and the device time zone.
