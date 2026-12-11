# Melody

Native SwiftUI social app for iOS.

## Stack
- SwiftUI, iOS 16 minimum
- Supabase Swift SDK 2.55.8
- Existing Carbyne Supabase project for authentication
- Melody-isolated social tables and private media bucket
- XcodeGen and GitHub Actions on Intel macOS

## Implemented
- Email/password authentication and session restoration
- Per-user Melody profile records, separate from Carbyne's existing `profiles` table
- Editable display name, username, and bio
- Profile photo and cover uploads to the private `melody-media` bucket
- Batched signed URLs for private profile and post media
- Profile reads run concurrently instead of waiting on sequential Supabase round trips
- Live follower/following/post counts from Melody tables
- Profile post grid backed by `melody_posts`
- Profile editing uses a pushed screen, not an alert or sheet

## Backend isolation
Melody uses the existing Carbyne Supabase project and publishable client key. Its social schema is isolated under `melody_*` table names and the `melody-media` storage bucket. Existing Carbyne tables and data are not modified. All Melody tables have RLS enabled; profile writes and media uploads are scoped to the signed-in user's own ID.

Never put a Supabase secret or service-role key in the iOS app.

## Build
The GitHub Actions workflow caches Xcode DerivedData and Swift package build products between runs, uses Intel macOS with Xcode 26.6, and packages the archived app as an unsigned IPA. Signing is required before normal installation.
