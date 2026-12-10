<div align="center">

<img src="assets/branding/logo.png" alt="Ikon aplikasi Liditune" width="130" />

# Liditune

### Literasi Digital untuk Tunanetra & Low Vision

Membaca tulisan di buku lewat kamera, mendengarkan literatur audio, dan membuka buku
dengan memindai kode QR, dengan antarmuka zona raksasa dan panduan suara.

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-Backend-3FCF8E?logo=supabase&logoColor=white)](https://supabase.com/)
[![Riverpod](https://img.shields.io/badge/Riverpod-3-8A2BE2)](https://riverpod.dev/)
[![Build & Deploy](https://github.com/Zee7X/Literasi-Digital-Tuna-Netra/actions/workflows/build-deploy.yml/badge.svg)](https://github.com/Zee7X/Literasi-Digital-Tuna-Netra/actions/workflows/build-deploy.yml)

**[Coba versi web](https://zee7x.github.io/Literasi-Digital-Tuna-Netra/)** ·
**[Unduh APK Android](https://zee7x.github.io/Literasi-Digital-Tuna-Netra/liditune.apk)**

</div>

---

## Tampilan

Desain "Inter Neo-Pop" dibuat di FigCraft (`liditune-redesign.figcraft`) dengan palet
Electric Orchid `#C575F8`, Acid Lime `#D8FF54`, Ink Carbon `#181818`, dan Paper White `#FFFFFF`.

| Liditune Reader (pembaca) | Liditune Studio (pengelola) |
|---|---|
| 01 Beranda: 3 zona raksasa | 01 Masuk Pengelola |
| 02 Literatur Audio | 02 Dasbor |
| 03 Pindai Tulisan (OCR) | 03 Kelola Literatur + QR |
| 04 Hasil Bacakan (teks & TTS) | 04 Tambah / Ubah Literatur |
| 05 Status & Bantuan Suara | 05 Tim Pengelola · 06 Tambah Pengelola · 07 Profil |

## Fitur

### Untuk pembaca tunanetra

- **Bacakan Tulisan (OCR).** Potret halaman buku, lalu teks langsung dibacakan.
  - Android/iOS memakai ML Kit yang berjalan offline di perangkat. Versi web memakai Tesseract.js.
  - Senter menyala otomatis saat gelap, dan layar tidak mati selama memindai.
- **Hasil Bacakan.** Paragraf dan kata yang sedang diucapkan disorot untuk pengguna low vision.
  - Dari menu tindakan pembaca layar, Anda bisa pindah paragraf, menyalin, atau membagikan teks.
- **Literatur Audio.** Satu buku per layar, dengan tombol Sebelumnya/Berikutnya berukuran besar.
  - Aplikasi melanjutkan dari posisi terakhir yang didengar.
  - Kontrol ada di layar kunci dan notifikasi.
  - Audio tersimpan (cache) untuk didengar ulang tanpa kuota.
  - Kecepatan bisa diatur dari 0,75 sampai 2 kali.
  - Maju/mundur 15 detik tersedia lewat menu tindakan.
- **Narasi otomatis.** Jika audio belum diunggah atau gagal dimuat, transkrip dibacakan dengan suara perangkat.
- **Pindai Kode QR.** QR pada sampul buku langsung membuka dan memutar literaturnya. QR berisi teks biasa akan dibacakan.
- **Perintah suara.** Tekan lama di area kosong, lalu ucapkan perintah seperti "baca tulisan",
  "literatur", "pindai QR", "putar", "berikutnya", "lebih cepat", atau "status".
- **Panduan suara dan getaran.** Getar dua kali berarti berhasil, getar panjang berarti perlu dicoba lagi.
  - Saat TalkBack/VoiceOver aktif, panduan dikirim sebagai pengumuman aksesibilitas agar tidak bertabrakan.

### Untuk pengelola (Studio)

- Studio tersembunyi dari pembaca. Ada tiga cara membukanya:
  - **ketuk judul "Mau dengar apa hari ini?" 7 kali dalam 3 detik**,
  - deep link `liditune://admin`, atau
  - pindai QR berisi `liditune://admin`.
- Gestur ini hanya menyembunyikan pintu masuk. Keamanan tetap dari login Supabase, peran, dan Row Level Security.
- CRUD literatur: sampul, audio (MP3/WAV/M4A), kategori, narator, ringkasan, dan transkrip.
- QR per literatur (`liditune://literatur/<id>`) bisa dibagikan sebagai PNG untuk dicetak.
- Tim pengelola dengan tiga peran:
  - **Admin Utama**: semua akses.
  - **Operator**: seluruh katalog.
  - **Kontributor**: literatur buatannya sendiri.
- Profil, foto, ganti kata sandi, dan reset sandi via surel.

### Standar aksesibilitas

- Kontras WCAG AA/AAA (teks carbon di atas lime 15,51:1).
- Target sentuh minimal 48dp. Zona utama 80–220dp.
- Teks mengikuti ukuran huruf sistem. Layar otomatis bisa digulir jika teks diperbesar.
- Zoom di versi web tidak dikunci.
- Semua kontrol berlabel untuk TalkBack/VoiceOver, judul ditandai sebagai *heading*, dan status diumumkan lewat *live region*.
- Animasi berhenti jika "kurangi animasi" aktif.
- Audio selalu disertai transkrip teks (WCAG 1.2.1).

## Menjalankan

```bash
flutter pub get
flutter run                     # mode demo, tanpa backend
```

**Mode demo** aktif otomatis jika Supabase belum dikonfigurasi:
- Katalog berisi 5 literatur contoh dari [`assets/seed/literatur.json`](assets/seed/literatur.json).
- Login Studio: `utama@liditune.id` / `liditune123`.
- Perubahan hanya tersimpan selama aplikasi berjalan.

Untuk memakai Supabase:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-atau-anon-key>
```

> Jangan pernah memasukkan *service role key* ke aplikasi atau repositori.

## Menyiapkan Supabase

1. Buat project di [supabase.com](https://supabase.com).
2. Jalankan [`supabase/migrations/20261210000000_init.sql`](supabase/migrations/20261210000000_init.sql) di SQL Editor.
   Isinya: tabel, RLS, bucket `covers`/`audio`/`avatars`, dan trigger anti eskalasi peran.
3. Jalankan [`supabase/seed.sql`](supabase/seed.sql) untuk mengisi katalog awal.
4. Buat Admin Utama pertama:
   1. Buka Authentication › Users › Add user (centang *Auto Confirm*).
   2. Jalankan perintah `insert` yang ada di bagian bawah `seed.sql`.
5. Deploy Edge Functions untuk menambah dan menghapus pengelola:
   ```bash
   supabase link --project-ref <project-ref>
   supabase functions deploy create-pengelola
   supabase functions deploy delete-pengelola
   ```
6. Di GitHub, buka Settings › Secrets and variables › Actions › **Variables**, lalu isi
   `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY`.

## Build otomatis (GitHub Actions)

Workflow [`.github/workflows/build-deploy.yml`](.github/workflows/build-deploy.yml):

| Pemicu | Hasil |
|---|---|
| Push / PR | `dart format`, `flutter analyze`, build web, build APK & AAB (artefak) |
| Push ke `vto` | Web dipublikasikan ke **GitHub Pages**, APK bisa diunduh di `/liditune.apk` dan `/liditune-arm64.apk` |
| Tag `v*` (misal `v2.0.0`) | APK & AAB dilampirkan ke **GitHub Release** |

APK ditandatangani kunci debug sampai secret berikut diisi: `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
Kunci rilis wajib diisi untuk Google Play.

Di versi web, kamera dan suara bergantung pada izin browser.

## Struktur

```
lib/
  core/        konfigurasi, tema Neo-Pop, router, aksesibilitas (pengumuman, getar), TTS, perintah suara
  data/        model, repositori (Supabase & demo)
  features/
    reader/    beranda, literatur audio, OCR, QR, status
    admin/     login, dasbor, literatur, pengelola, profil
    about/     tentang & panduan aksesibilitas
supabase/      migrasi SQL, seed, Edge Functions
```

## Teknologi

Flutter 3.50 · Dart 3.14 · Riverpod 3 · go_router 18 · supabase_flutter 2 · ML Kit Text Recognition ·
mobile_scanner 7 · flutter_tts 4 · speech_to_text 7 · just_audio + just_audio_background · camera 0.12

Font: [Inter](https://rsms.me/inter/) dan [Kalam](https://fonts.google.com/specimen/Kalam)
(pengganti terbuka untuk Segoe Print di desain), keduanya berlisensi SIL OFL.
