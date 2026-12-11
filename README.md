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


## Shared Carbyne profile images

Melody now uses the existing Carbyne `public.profiles` row as the canonical source for `avatar_path` and `banner_path`. Both apps read those paths from the public `avatars` Storage bucket, and Melody's crop editor uploads new profile images back to that same bucket under the signed-in user's UUID. Changing a profile photo or banner in either app is therefore reflected in the other app on its next profile refresh.

Melody keeps its own `melody_profiles` identity fields and its private `melody-media` bucket for posts. The existing Melody avatar/banner columns remain for compatibility but are no longer used as a second image store. No Carbyne tables, policies, or existing content are replaced.
