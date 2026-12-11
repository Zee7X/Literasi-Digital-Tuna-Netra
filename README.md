<div align="center">

<img src="assets/branding/logo.png" alt="Liditune app icon" width="130" />

# Liditune

### Digital literacy for blind and low-vision readers

Liditune turns printed pages into speech, offers an audio library of digital literacy lessons,
and opens any book in the catalogue from the QR code on its cover. Every screen is built around
a few giant touch zones, spoken guidance, and vibration feedback, so it can be used without
looking at the screen.

**[Try it in your browser](https://zee7x.github.io/Literasi-Digital-Tuna-Netra/)** ·
**[Download for Android](https://zee7x.github.io/Literasi-Digital-Tuna-Netra/liditune.apk)**

</div>

---

## Screenshots

The app UI is in Indonesian. The design, "Inter Neo-Pop", uses Electric Orchid `#C575F8`,
Acid Lime `#D8FF54`, Ink Carbon `#181818`, and Paper White `#FFFFFF`, chosen for high contrast.

### Liditune Reader

| Home | Audio library | Read-aloud result | Status & voice help |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/reader-01-home.png" width="200" alt="Home screen with three giant zones: Read Text, Audio Library, Scan QR Code" /> | <img src="docs/screenshots/reader-02-audio-library.png" width="200" alt="Audio library player with large previous, next and play/pause buttons" /> | <img src="docs/screenshots/reader-03-ocr-result.png" width="200" alt="Text recognised from a book page, with the paragraph being read highlighted" /> | <img src="docs/screenshots/reader-04-status.png" width="200" alt="Status screen showing catalogue, speech rate and camera permission cards" /> |

### Liditune Studio

| Sign in | Dashboard | Manage literature |
|:---:|:---:|:---:|
| <img src="docs/screenshots/studio-01-login.png" width="200" alt="Manager sign-in screen" /> | <img src="docs/screenshots/studio-02-dashboard.png" width="200" alt="Studio dashboard with book count and quick actions" /> | <img src="docs/screenshots/studio-03-library.png" width="200" alt="Literature list with Edit, Delete and QR buttons" /> |

| Add literature | Management team | Profile |
|:---:|:---:|:---:|
| <img src="docs/screenshots/studio-04-add-literature.png" width="200" alt="Form for adding a book with cover, audio and transcript" /> | <img src="docs/screenshots/studio-05-team.png" width="200" alt="Team list with roles" /> | <img src="docs/screenshots/studio-06-profile.png" width="200" alt="Manager profile form" /> |

## Who it is for

- **Readers** who are blind or have low vision. They open the app straight into Liditune Reader,
  with no account and no sign-in.
- **Managers** at a school, library, or community who curate the audio library. They use
  Liditune Studio, which is hidden from readers.

## Liditune Reader

### Read Text

Point the camera at a book page and tap the large lime zone. Liditune recognises the text and
reads it aloud straight away.

- Text recognition runs on the phone, so it works offline.
- The flash turns on by itself in low light, and the screen stays awake while scanning.
- A photo from the gallery can be used instead of the camera.
- While the text is read, the current paragraph and word are highlighted for low-vision readers.
- Readers can move between paragraphs, copy the text, or share it.

### Audio library

One book per screen, with large Previous and Next buttons and a giant Play/Pause zone.

- Playback resumes from where the reader last stopped.
- Play and pause from the lock screen or the notification.
- Audio is saved on the phone after the first listen, so replays don't use mobile data.
- Speed goes from 0.75× to 2×, and readers can skip 15 seconds forward or back.
- If a book has no audio yet, or the audio can't load, its transcript is read by the device voice instead.

The starter catalogue has five lessons: screen reader basics, using a computer with NVDA,
navigating websites with a screen reader, everyday digital security, and spotting hoaxes and
online scams.

### Scan QR Code

Every book in the catalogue gets a QR code to stick on its printed cover. Scanning it opens that
book and starts playing it. A QR code with ordinary text is read aloud.

### Voice commands

Long-press any empty area and say what you want, for example "baca tulisan" (read text),
"literatur" (audio library), "pindai QR", "putar" (play), "berikutnya" (next),
"lebih cepat" (speak faster), or "status".

### Guidance that doesn't get in the way

- Each screen announces itself when it opens, and tapping an empty area explains what is where.
- Two short buzzes mean success. One long buzz means try again.
- When TalkBack or VoiceOver is on, Liditune sends its guidance to the screen reader instead of
  speaking over it.

## Liditune Studio

Managers open Studio by tapping the heading "Mau dengar apa hari ini?" seven times within three
seconds, or by scanning an admin QR code. The gesture has no label or sound, so readers won't
open it by accident. Access is still protected by sign-in and roles.

- Add, edit, and delete books with a cover, narration audio (MP3, WAV, or M4A), category,
  narrator, summary, and transcript.
- Download each book's QR code as a PNG, ready to print and stick on the cover.
- Manage the team with three roles:
  - **Admin Utama** (lead admin): everything, including the team.
  - **Operator**: the whole catalogue.
  - **Kontributor** (contributor): only the books they added.
- Update profile and photo, change password, or reset it by email.

## Accessibility

- High-contrast colours that meet WCAG AA/AAA. Dark text on lime reaches 15.51:1.
- Touch targets are at least 48dp, and the main zones are 80–220dp tall.
- Text follows the phone's font size setting, and screens scroll when text is enlarged.
- Every button has a spoken label for TalkBack and VoiceOver.
- Animations stop when the phone's "reduce motion" setting is on.
- Every audio book has a text transcript (WCAG 1.2.1).

## Built with

Flutter · Supabase · Google ML Kit text recognition · device text-to-speech and speech recognition

Fonts: [Inter](https://rsms.me/inter/) and [Kalam](https://fonts.google.com/specimen/Kalam), both under the SIL Open Font License.
