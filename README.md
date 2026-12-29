<h2> <img src="screens/icon_launcher_foreground.png" width="64px" height="64px"></img> KOVA </h2>

A mobile platform for artists without AI-generated content: only human-made works, a clean minimalist feed, and full focus on the art itself.

Target platform - **Android** (Flutter).

---

## Key Features

- **Feed & Artwork Viewing** - main feed with pagination, full-screen artwork view (`ArtworkDetailScreen`), bookmarking, and deleting your own posts.
- **Search** - search across artworks and authors (`SearchScreen`).
- **Publishing** - custom full-screen gallery picker built with `photo_manager` and a post details screen (`PublishDetailsScreen`).
- **Profiles & Following** - own and other users' profiles, customizable avatar position (left / top / right), editing display name, `username`, avatar, and banner (HEX color or image), and profile privacy (`is_private`).
- **Bookmarks & Notifications** -dedicated screens for saved works and notifications.
- **Settings & Session** - automatic JWT session restoration on startup, account info editing, and full clearing of local data on logout.

---

## Tech Stack

- **Framework:** Flutter (Dart, target: Android)
- **Navigation:** shared `MainShell`
- **Networking:** `http` (`KovaApiClient`)
- **Session Storage:** `flutter_secure_storage` (Android Keystore / EncryptedSharedPreferences)
- **Media:** `photo_manager`
- **UI:** `Geologica` font, `iconsax_flutter` icons, `delightful_toast` notifications


## ⚠️ THE APP IS STILL UNFINISHED! THE ALPHA VERSION IS CURRENTLY IN DEVELOPMENT!


## DOWNLOADS
<p>Direct APK download - go to releases, latest tag</p>
<p>Web version - https://kova-artworks.serrelvorne.workers.dev/ (or copy from about)</p>
<p>Uptodown (Global): *coming soon*</p>
<p>APKPure (Global): *coming soon*</p>
<p>Trashbox (RU): *coming soon*</p>
