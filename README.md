<div align="center">

<img src="assets/branding/logo.png" alt="Liditune app icon" width="130" />

# Liditune

### Digital literacy for blind and low-vision readers

Read printed pages aloud with the camera, listen to an audio library, and open a book by scanning
the QR code on its cover, all through giant touch zones and voice guidance.

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-Backend-3FCF8E?logo=supabase&logoColor=white)](https://supabase.com/)
[![Riverpod](https://img.shields.io/badge/Riverpod-3-8A2BE2)](https://riverpod.dev/)
[![Build & Deploy](https://github.com/Zee7X/Literasi-Digital-Tuna-Netra/actions/workflows/build-deploy.yml/badge.svg)](https://github.com/Zee7X/Literasi-Digital-Tuna-Netra/actions/workflows/build-deploy.yml)

**[Try the web version](https://zee7x.github.io/Literasi-Digital-Tuna-Netra/)** ·
**[Download the Android APK](https://zee7x.github.io/Literasi-Digital-Tuna-Netra/liditune.apk)**

</div>

---

## Screenshots

The UI follows the "Inter Neo-Pop" design made in FigCraft
([`liditune-redesign.figcraft`](liditune-redesign.figcraft)): Electric Orchid `#C575F8`,
Acid Lime `#D8FF54`, Ink Carbon `#181818`, and Paper White `#FFFFFF`.

The screenshots below were taken from the web build running in demo mode. The app UI is in Indonesian.

### Liditune Reader (for blind readers)

| Home | Audio library | Read-aloud result (OCR) | Status & voice help |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/reader-01-home.png" width="200" alt="Home screen with three giant zones: Read Text, Audio Library, Scan QR Code" /> | <img src="docs/screenshots/reader-02-audio-library.png" width="200" alt="Audio library player with large previous, next and play/pause buttons" /> | <img src="docs/screenshots/reader-03-ocr-result.png" width="200" alt="Text recognised from a book page, with the paragraph being read highlighted" /> | <img src="docs/screenshots/reader-04-status.png" width="200" alt="Status screen showing catalogue, speech rate and camera permission cards" /> |

### Liditune Studio (for content managers)

| Sign in | Dashboard | Manage literature |
|:---:|:---:|:---:|
| <img src="docs/screenshots/studio-01-login.png" width="200" alt="Manager sign-in screen" /> | <img src="docs/screenshots/studio-02-dashboard.png" width="200" alt="Studio dashboard with book count and quick actions" /> | <img src="docs/screenshots/studio-03-library.png" width="200" alt="Literature list with Edit, Delete and QR buttons" /> |

| Add literature | Management team | Profile |
|:---:|:---:|:---:|
| <img src="docs/screenshots/studio-04-add-literature.png" width="200" alt="Form for adding a book with cover, audio and transcript" /> | <img src="docs/screenshots/studio-05-team.png" width="200" alt="Team list with roles" /> | <img src="docs/screenshots/studio-06-profile.png" width="200" alt="Manager profile form" /> |

## Features

### For blind readers

- **Read Text (OCR).** Take a photo of a book page and the text is read aloud straight away.
  - Android and iOS use ML Kit, which runs offline on the device. The web build uses Tesseract.js.
  - The flash turns on automatically in the dark, and the screen stays awake while scanning.
- **Read-aloud result.** The paragraph and word being spoken are highlighted for low-vision users.
  - From the screen reader's actions menu you can move between paragraphs, copy, or share the text.
- **Audio library.** One book per screen, with large Previous and Next buttons.
  - Playback resumes where you last stopped.
  - Controls appear on the lock screen and in the notification.
  - Audio is cached so it can be replayed without using mobile data.
  - Speed goes from 0.75× to 2×.
  - Skip forward or back 15 seconds from the actions menu.
- **Automatic narration.** If no audio has been uploaded, or it fails to load, the transcript is read by the device voice.
- **Scan QR code.** The QR code on a book cover opens that book and starts playing it. A QR code with plain text is read aloud.
- **Voice commands.** Long-press an empty area and say a command such as "baca tulisan" (read text),
  "literatur", "pindai QR", "putar" (play), "berikutnya" (next), "lebih cepat" (faster), or "status".
- **Voice guidance and vibration.** Two short buzzes mean success. One long buzz means try again.
  - When TalkBack or VoiceOver is on, guidance is sent as an accessibility announcement so it does not talk over the screen reader.

### For content managers (Studio)

- Studio is hidden from readers. There are three ways to open it:
  - **tap the heading "Mau dengar apa hari ini?" 7 times within 3 seconds**,
  - open the deep link `liditune://admin`, or
  - scan a QR code containing `liditune://admin`.
- The gesture only hides the entrance. Security comes from Supabase sign-in, roles, and Row Level Security.
- Create, edit, and delete literature: cover, audio (MP3/WAV/M4A), category, narrator, summary, and transcript.
- Each book gets a QR code (`liditune://literatur/<id>`) that can be shared as a PNG for printing.
- Team management with three roles:
  - **Admin Utama** (lead admin): full access.
  - **Operator**: the whole catalogue.
  - **Kontributor** (contributor): only books they created.
- Profile, photo, password change, and password reset by email.

### Accessibility standards

- WCAG AA/AAA colour contrast (carbon text on lime is 15.51:1).
- Touch targets are at least 48dp. Main zones are 80–220dp tall.
- Text follows the system font size, and screens become scrollable when text is enlarged.
- Zoom is not locked on the web build.
- Every control is labelled for TalkBack and VoiceOver, headings are marked as headings, and status changes are announced through live regions.
- Animations stop when "reduce motion" is turned on.
- Audio always comes with a text transcript (WCAG 1.2.1).

## Getting started

```bash
flutter pub get
flutter run                     # demo mode, no backend needed
```

**Demo mode** turns on automatically when Supabase is not configured:
- The catalogue contains 5 sample books from [`assets/seed/literatur.json`](assets/seed/literatur.json).
- Studio sign-in: `utama@liditune.id` / `liditune123`.
- Changes only last while the app is running.

To use Supabase:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-or-anon-key>
```

> Never put the *service role key* in the app or the repository.

## Setting up Supabase

1. Create a project at [supabase.com](https://supabase.com).
2. Run [`supabase/migrations/20261210000000_init.sql`](supabase/migrations/20261210000000_init.sql) in the SQL Editor.
   It creates the tables, RLS policies, the `covers`/`audio`/`avatars` buckets, and a trigger that blocks role escalation.
3. Run [`supabase/seed.sql`](supabase/seed.sql) to load the starter catalogue.
4. Create the first lead admin:
   1. Go to Authentication › Users › Add user (tick *Auto Confirm*).
   2. Run the `insert` statement at the bottom of `seed.sql`.
5. Deploy the Edge Functions that add and remove managers:
   ```bash
   supabase link --project-ref <project-ref>
   supabase functions deploy create-pengelola
   supabase functions deploy delete-pengelola
   ```
6. On GitHub, go to Settings › Secrets and variables › Actions › **Variables** and set
   `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.

## Automated builds (GitHub Actions)

Workflow: [`.github/workflows/build-deploy.yml`](.github/workflows/build-deploy.yml)

| Trigger | Result |
|---|---|
| Push / PR | `dart format`, `flutter analyze`, web build, APK & AAB build (as artifacts) |
| Push to `vto` | Web app published to **GitHub Pages**, with the APK downloadable at `/liditune.apk` and `/liditune-arm64.apk` |
| Tag `v*` (e.g. `v2.0.0`) | APK & AAB attached to a **GitHub Release** |

**One-time setup:** go to Settings › Pages › Build and deployment and set **Source** to **GitHub Actions**.

The APK is signed with a debug key until these secrets are set: `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
A release key is required for Google Play.

On the web build, the camera and voice features depend on browser permissions.

## Project structure

```
lib/
  core/        config, Neo-Pop theme, router, accessibility (announcements, haptics), TTS, voice commands
  data/        models, repositories (Supabase & demo)
  features/
    reader/    home, audio library, OCR, QR, status
    admin/     sign-in, dashboard, literature, team, profile
    about/     about & accessibility guide
supabase/      SQL migration, seed, Edge Functions
docs/          screenshots
```

## Tech stack

Flutter 3.50 · Dart 3.14 · Riverpod 3 · go_router 18 · supabase_flutter 2 · ML Kit Text Recognition ·
mobile_scanner 7 · flutter_tts 4 · speech_to_text 7 · just_audio + just_audio_background · camera 0.12

Fonts: [Inter](https://rsms.me/inter/) and [Kalam](https://fonts.google.com/specimen/Kalam)
(an open replacement for Segoe Print in the design), both under the SIL Open Font License.
