# Melody

Native SwiftUI iOS app, rebuilt from a minimal foundation.

## Stack

- SwiftUI
- Supabase Swift SDK 2.55.8
- Existing Carbyne Supabase project for authentication
- XcodeGen
- GitHub Actions on Intel macOS runners

## Current foundation

- Email/password sign-up and sign-in
- Supabase session restoration
- Sign-out
- Minimal native dark-mode root screen

The previous demo feed, placeholder tabs, and placeholder screens have been removed. Social features will be added as real functionality rather than static demo UI.

## Backend safety

Melody uses the existing Carbyne Supabase project and its publishable client key. This repository currently uses Supabase Auth only. No Carbyne database schema or existing data has been modified. Future Melody-specific tables must be isolated and protected with reviewed row-level security policies.

Never put a Supabase secret or service-role key in the iOS app.

## Build

1. Install Xcode and XcodeGen.
2. Run `xcodegen generate`.
3. Open `Melody.xcodeproj` and build the `Melody` scheme.

GitHub Actions builds an unsigned IPA on pushes to `main`. The artifact requires signing before normal installation on an iPhone.
