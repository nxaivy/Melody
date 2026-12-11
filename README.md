# Melody

Native SwiftUI iOS app scaffold. The product name and bundle identifier are placeholders and can be changed later.

## Stack

- SwiftUI
- Supabase Swift SDK 2.55.8 (pinned)
- Existing Carbyne Supabase project for shared authentication
- XcodeGen for generating the Xcode project

## Backend

The app currently points to the existing Carbyne Supabase project and uses its publishable key. The publishable key is intended for client applications; never put a Supabase secret or service-role key in this repository.

This first scaffold uses Supabase Auth only. It does not alter Carbyne's database schema or existing data. App-specific tables and policies should be added with isolated names and reviewed RLS policies before connecting feed, communities, and messaging.

## Build

1. Install Xcode and XcodeGen.
2. Run `xcodegen generate`.
3. Open `Melody.xcodeproj` in Xcode.
4. Build the `Melody` scheme for an iOS device or simulator.

GitHub Actions also creates an unsigned IPA artifact on pushes to `main`. The artifact is unsigned and needs an appropriate signing/install workflow before normal device installation.

## Current status

- Supabase email/password sign-in and account creation
- Session restoration and sign-out
- Initial five-tab SwiftUI shell
- Dark visual foundation
- Feed and inbox currently use placeholder content
- Discover, create, and profile screens are initial UI scaffolds
