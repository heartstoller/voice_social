# Voice Social — Analog Soul

Voice Social is a Flutter social app for sharing voice recordings, styled around vintage audio equipment. Users publish audio posts called **tapes**, listen to other creators, and interact through likes, voice comments, reposts (retapes), and follows.

The current backend uses **Supabase** for authentication, PostgreSQL data, file storage, and realtime subscriptions.

## Features

- **Accounts and profiles:** Email/password sign-up and sign-in, profile setup, avatars, display names, usernames, and bios.
- **Voice recording:** Record, pause, resume, and discard audio with a live amplitude waveform. Recordings use AAC in M4A files at 128 kbps, 44.1 kHz, mono.
- **Audio posts:** Upload recordings with captions and play published tapes.
- **Social interactions:** Like tapes, retape posts, leave voice comments, and follow other users.
- **Discovery and library:** Browse trending and recent posts, search for users, and view profiles and tapes.
- **In-app alerts:** Notifications for likes, comments, retapes, and follows, with read/unread tracking.
- **Appearance:** Analog, Dark, Light, Midnight, and Sunset themes, plus haptic feedback controls.

## Technology Stack

| Area | Technology |
| --- | --- |
| Application | Flutter and Dart |
| State management | Provider / ChangeNotifier |
| Backend | Supabase Auth, PostgreSQL, Storage, and Realtime |
| Audio recording | `record` |
| Audio playback | `audioplayers` |
| Device integration | `permission_handler`, `path_provider`, `image_picker`, `vibration` |
| Typography | `google_fonts` |

## Getting Started

### Prerequisites

- A Flutter SDK that includes Dart **3.11.4 or later within Dart 3.x**, matching the `^3.11.4` constraint in `pubspec.yaml`.
- Platform tooling for your target device, such as Android Studio for Android or Xcode on macOS for iOS.
- A Supabase project.
- A device or emulator with microphone access to test recording.

Check your local toolchain and install dependencies from the project root:

```sh
flutter doctor
flutter pub get
```

### Configure Supabase

1. Open [SUPABASE_SETUP.md](SUPABASE_SETUP.md) and run its schema SQL in your Supabase project's SQL Editor. **The script drops existing application tables before recreating them**, so use it for a fresh development database.
2. Create the public Storage buckets `recordings` (audio posts and voice comments) and `avatars` (profile photos).
3. Configure Storage policies to allow authenticated users to upload their files. Public bucket visibility enables public downloads but does not itself grant upload permission.
4. Enable email/password authentication and configure email confirmation for your intended sign-up flow.
5. Set `url` and `anonKey` in [`lib/supabase/supabase_config.dart`](lib/supabase/supabase_config.dart) to your project's URL and client publishable/anon key. Configuration is currently stored directly in this file; there is no `.env` loader.

The schema script also enables realtime publication for recordings, comments, likes, retapes, and notifications. Its table policies are deliberately permissive for development; use ownership-aware policies for a production deployment.

### Run the App

List available targets, then launch on your chosen device:

```sh
flutter devices
flutter run -d <device-id>
```

Create an account, complete your profile, and allow microphone access when recording your first tape.

### Platform Notes

The repository includes Android, iOS, macOS, Linux, Windows, and web project scaffolding. Recording and upload code currently uses `dart:io` and local files, so the web scaffold does not imply browser-ready recording support. Native plugin support and permissions should be verified on each target platform.

## Project Structure

```text
lib/
├── main.dart                     # Supabase initialization and provider setup
├── models/                       # Users, posts, comments, follows, notifications
├── screens/                      # Auth, feed, recording, discovery, profiles, settings
├── services/                     # Auth, audio, social data, notifications, haptics
├── supabase/
│   └── supabase_config.dart      # Supabase client configuration
├── theme/                        # Theme definitions and theme state
└── widgets/                      # Post cards, navigation, waveform visualizers
design/                           # Visual references and design guidance
sql/                              # Database utility scripts
SUPABASE_SETUP.md                  # Database schema and bucket requirements
```

## Architecture and Data Flow

`main.dart` initializes Supabase and registers the authentication, theme, and haptic providers. `AuthWrapper` chooses the authentication or application flow. Screens use service classes to access backend data, while reusable widgets provide the analog-style interface.

The recording flow is:

1. `AudioRecorderService` requests microphone access and records a local M4A file while streaming amplitude values to the waveform UI.
2. `AudioStorageService` uploads the file to the `recordings` bucket and returns its public URL.
3. `PostService` stores the post metadata in PostgreSQL.
4. Feed and profile screens fetch posts, and audio players stream recordings from their URLs.

### Backend Data

| Table | Purpose |
| --- | --- |
| `users` | Profile information and social counts |
| `recordings` | Audio posts, storage references, captions, durations, and engagement counts |
| `comments` | Recorded voice replies to posts |
| `likes` | User/post likes |
| `retapes` | User/post reposts |
| `follows` | Follower/following relationships |
| `notifications` | Social activity alerts and read status |

## Development

Run static analysis after code changes:

```sh
flutter analyze
```

There is currently no Dart test suite under `test/`. Verify the main flows on a configured device: sign-up/sign-in, profile setup, recording and playback, posting, voice comments, likes, retapes, follows, and alerts.

## Additional Resources

- [Supabase setup](SUPABASE_SETUP.md) — schema, realtime configuration, and storage buckets.
- [Design guidance](design/DESIGN.md) — visual design reference.
- [Design mockup](design/screen.png) — reference image for the interface.
- [Legacy application documentation](DOCUMENTATION.md) — detailed UI and component notes; its Firebase references and some implementation descriptions predate the current Supabase code.
