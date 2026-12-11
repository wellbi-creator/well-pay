# Well Pay

Native iOS wallet prototype built with SwiftUI.

## Current scope

- Premium dark Liquid Glass visual direction.
- Phone-number sign-in with SMS OTP through Supabase Auth.
- Wallet home, card presentation placeholders, activity and profile navigation.
- No real card credentials are collected or stored in this prototype.
- NFC payment is intentionally disabled until Apple entitlement, an eligible issuing/payment partner, network tokenization, and required certifications are in place.

## Requirements

- Xcode 16.3 or later
- iOS 16.0+
- XcodeGen

## Generate the Xcode project

```bash
brew install xcodegen
xcodegen generate
open WellPay.xcodeproj
```

## Supabase setup

Project ref: `zuabaqvfudstieemrjoe`

1. In Supabase Dashboard, open **Authentication → Providers → Phone** and enable phone authentication.
2. Configure an SMS provider (for example Twilio or another supported provider) and its credentials in the dashboard.
3. Open `Config/WellPayConfig.plist` and replace `PASTE_YOUR_SUPABASE_PUBLISHABLE_KEY_HERE` with the project's publishable key. This key is intended for public clients; never use a `service_role` or secret key.
4. Never put a `service_role` key or secret key in the iOS app.

## Notes

The app currently uses the stable Supabase Swift SDK v2 line. The v3 SDK is still an alpha release, so it is not used for this baseline.
