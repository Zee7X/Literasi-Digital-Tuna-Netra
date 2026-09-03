<div align="center">

<img
 src="android/app/src/main/res/drawable-xxxhdpi/ic_launcher.png"
 alt="Liditune App Icon"
 width="130"
/>

# Liditune

### Literasi Digital untuk Tuna Netra

**Accessible Digital Literacy Application built with Flutter**

Membantu pengguna tunanetra melakukan aktivitas literasi digital melalui
OCR, Text-to-Speech, QR Scanner, dan literatur berbasis audio.

  <br />

[![Flutter](https://img.shields.io/badge/Flutter-Mobile_App-02569B?logo=flutter\&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-2.19+-0175C2?logo=dart\&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Backend-FFCA28?logo=firebase\&logoColor=black)](https://firebase.google.com/)
[![Android](https://img.shields.io/badge/Android-Supported-3DDC84?logo=android\&logoColor=white)](https://developer.android.com/)
[![GetX](https://img.shields.io/badge/GetX-State_Management-8A2BE2)](https://pub.dev/packages/get)

</div>

---

## 👁️ About Liditune

**Liditune** adalah aplikasi literasi digital yang dirancang untuk membantu
pengguna tunanetra dalam mengakses dan memahami informasi berbasis teks
melalui perangkat mobile.

Aplikasi memanfaatkan teknologi **Optical Character Recognition (OCR)**
untuk mengenali tulisan dari kamera dan mengubah hasil pemindaian menjadi
suara menggunakan **Text-to-Speech**.

Selain OCR, Liditune juga menyediakan fitur literatur berbasis audio,
QR Scanner, autentikasi pengguna, dan pengelolaan konten literasi.

> Technology should make information easier to access — for everyone.

---

## ✨ Main Features

### 📷 Scan & Read — OCR

Liditune dapat mengambil gambar menggunakan kamera perangkat dan
mendeteksi tulisan secara otomatis.

Teknologi yang digunakan:

* Device Camera
* Google ML Kit Text Recognition
* Latin Text Recognition
* Camera Permission Handling

Setelah tulisan terdeteksi, hasil OCR diteruskan ke fitur pembacaan.

---

### 🔊 Text-to-Speech

Hasil tulisan dari OCR dapat langsung dibacakan menggunakan
**Text-to-Speech**.

Aplikasi menggunakan konfigurasi suara:

```text
Language : Indonesian
Locale   : id-ID
```

Fitur ini memungkinkan pengguna mendengarkan isi tulisan tanpa harus
membacanya secara visual.

---

### 📚 Digital Literature

Liditune menyediakan fitur **Literatur** untuk aktivitas membaca dan
mendengarkan berbagai konten literasi.

Pengguna dapat:

* Memilih literatur
* Memutar konten audio
* Berpindah ke literatur sebelumnya
* Berpindah ke literatur berikutnya
* Mendapatkan panduan melalui suara

---

### 📱 QR Scanner

Aplikasi dilengkapi dengan QR Scanner untuk membantu pengguna mengakses
informasi melalui QR Code.

QR Scanner memanfaatkan kamera perangkat sehingga informasi dapat
diakses dengan lebih cepat.

---

### 🎧 Audio Accessibility

Liditune menggunakan pendekatan **audio-first interaction** pada beberapa
fiturnya.

Instruksi navigasi dan status aplikasi dapat disampaikan melalui suara,
sehingga penggunaan aplikasi tidak hanya bergantung pada elemen visual.

---

### 🔐 User Authentication

Sistem autentikasi menggunakan **Firebase Authentication**.

Fitur akun mencakup:

* Login
* Forgot Password
* Change Password
* User Profile
* Edit Profile

---

### ☁️ Firebase Integration

Firebase digunakan sebagai backend aplikasi untuk beberapa kebutuhan:

* Authentication
* Cloud Firestore
* Firebase Storage
* Firebase App Check

---

### 👨‍💼 Admin Management

Project juga memiliki modul administrasi untuk mengelola konten aplikasi.

Beberapa modul yang tersedia:

* Admin Home
* Add Literature
* Edit Literature
* Literature Management
* Add Pengelola
* Pengelola Management

---

## ♿ Accessibility Concept

Liditune dikembangkan dengan pendekatan interaksi yang membantu pengguna
tunanetra menggunakan aplikasi melalui kombinasi:

```text
Camera
   │
   ▼
Image Capture
   │
   ▼
Google ML Kit OCR
   │
   ▼
Recognized Text
   │
   ▼
Text-to-Speech
   │
   ▼
🔊 Audio Output
```

Dengan alur tersebut, tulisan di dunia nyata dapat diubah menjadi
informasi audio yang lebih mudah diakses.

---

## 🛠️ Tech Stack

<div align="center">

<img src="https://skillicons.dev/icons?i=flutter,dart,firebase,androidstudio,vscode,git,github" />

</div>

<br />

### Core

| Technology    | Usage                            |
| ------------- | -------------------------------- |
| Flutter       | Mobile application framework     |
| Dart          | Application programming language |
| GetX          | State management & navigation    |
| Firebase      | Backend services                 |
| Google ML Kit | OCR / Text Recognition           |

### Main Packages

```yaml
get
camera
google_mlkit_text_recognition
flutter_tts
qr_code_scanner
firebase_core
firebase_auth
cloud_firestore
firebase_storage
firebase_app_check
audioplayers
assets_audio_player
permission_handler
image_picker
file_picker
lottie
google_fonts
url_launcher
```

---

## 🏗️ Architecture

Project menggunakan struktur modular dengan **GetX**.

```text
lib/
│
├── main.dart
│
└── app/
    │
    ├── modules/
    │   ├── AboutUs/
    │   ├── AddLiteratur/
    │   ├── AddPengelola/
    │   ├── AdminHome/
    │   ├── ChangePassword/
    │   ├── EditLiteratur/
    │   ├── EditProfile/
    │   ├── ForgetPassword/
    │   ├── Literatur/
    │   ├── LiteraturAdmin/
    │   ├── Login/
    │   ├── Pengelola/
    │   ├── Profile/
    │   ├── ResultOcr/
    │   ├── ScanOcr/
    │   ├── ScanQr/
    │   ├── SplashScreen/
    │   └── home/
    │
    ├── routes/
    └── utils/
```

Sebagian besar module mengikuti struktur GetX:

```text
Module/
├── bindings/
├── controllers/
└── views/
```

---

## 🔄 OCR Workflow

Proses utama fitur **Bacakan**:

```text
User
 │
 │ Capture Image
 ▼
Camera
 │
 ▼
Google ML Kit
Text Recognition
 │
 │ Recognized Text
 ▼
Result OCR
 │
 ▼
Flutter TTS
 │
 ▼
🔊 Spoken Indonesian Text
```

---

## 🚀 Getting Started

### Requirements

Pastikan Flutter sudah terinstall.

```bash
flutter doctor
```

Project menggunakan Dart SDK:

```text
>=2.19.6 <3.0.0
```

Karena project dibuat menggunakan versi Flutter/Dart yang lebih lama,
versi Flutter terbaru mungkin membutuhkan penyesuaian dependency sebelum
project dapat dijalankan.

---

### Clone Repository

```bash
git clone https://github.com/Zee7X/Literasi-Digital-Tuna-Netra.git
```

Masuk ke directory project:

```bash
cd Literasi-Digital-Tuna-Netra
```

---

### Install Dependencies

```bash
flutter pub get
```

---

### Run Application

Hubungkan perangkat Android atau jalankan emulator.

```bash
flutter run
```

---

## 🔥 Firebase

Project menggunakan beberapa layanan Firebase.

```text
Firebase Authentication
        │
        ├── User Authentication
        │
Cloud Firestore
        │
        ├── Literature Data
        └── Application Data
        │
Firebase Storage
        │
        └── Files / Media
```

Jika project dijalankan menggunakan Firebase project yang berbeda,
konfigurasi Firebase perlu disesuaikan.

---

## 📱 Android Permissions

Liditune membutuhkan beberapa permission pada Android:

```text
CAMERA
INTERNET
ACCESS_NETWORK_STATE
WAKE_LOCK
```

Camera permission digunakan terutama untuk fitur:

* OCR Scanner
* QR Scanner

---

## 🎯 Project Purpose

Project ini dikembangkan sebagai implementasi teknologi untuk mendukung
**literasi digital yang lebih inklusif**, khususnya bagi pengguna dengan
keterbatasan penglihatan.

Beberapa teknologi accessibility yang dieksplorasi dalam project:

* Optical Character Recognition
* Text-to-Speech
* Audio Navigation
* Camera-based Interaction
* Digital Literature
* QR Code Interaction

---

## 📌 Project Status

This repository represents an educational and accessibility-focused
Flutter project.

```text
Platform       : Flutter / Android
Version        : 1.0.0+1
State Mgmt     : GetX
Backend        : Firebase
OCR            : Google ML Kit
Accessibility  : Text-to-Speech & Audio Interaction
```

---

## 👨‍💻 Developer

<div align="center">

Developed and maintained by

### Zee7X

[![GitHub](https://img.shields.io/badge/GitHub-Zee7X-181717?style=for-the-badge\&logo=github\&logoColor=white)](https://github.com/Zee7X)

</div>

---

<div align="center">

### 👁️ Liditune

**Making digital literacy more accessible through technology.**

Built with ❤️ using Flutter

</div>
