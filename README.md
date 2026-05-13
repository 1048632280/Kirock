# Kirock

Kirock is a pure local SwiftUI iOS app for one-tap counting. Each app launch allows one tap, records it locally with Core Data, and offers statistics, calendar review, theme settings, and CSV/TXT export.

## Requirements

- Xcode 15 or newer
- iOS 15.5+

## Build

Open `Kirock.xcodeproj` in Xcode and run the `Kirock` scheme.

GitHub Actions builds an unsigned IPA artifact with `CODE_SIGNING_ALLOWED=NO` for CI validation and artifact export.
