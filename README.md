# Teamly Flutter 🚀

> **Ruang kerja mobile untuk membantu tim mahasiswa merancang ide, mengelola project, dan menuntaskan tugas bersama.**

Teamly adalah aplikasi kolaborasi kelompok yang menyatukan perencanaan project, manajemen tugas, koordinasi anggota, dan dukungan AI dalam satu workspace. Repository ini berisi aplikasi mobile Flutter yang terhubung ke backend Teamly.

## ✨ Fitur utama

- **Workspace project** — melihat dan memilih project, memantau progres, serta mengelola project sesuai peran pengguna.
- **Dashboard progres** — ringkasan aktivitas dan tugas untuk membantu tim memahami kondisi project.
- **Generator ide project** — membantu menyusun konsep dan ruang lingkup project kelompok.
- **Papan tugas Kanban** — memantau tugas melalui tahap *To Do*, *In Progress*, *In Review*, dan *Done*; tersedia pencarian, filter prioritas, dan tampilan daftar.
- **Kolaborasi tim** — melihat anggota dan informasi tim dalam konteks project.
- **Teamly AI Coach** — ruang konsultasi AI dengan prompt cepat seputar risiko deadline, pembagian laporan, dan beban kerja tim.
- **Login dan registrasi** — mendukung akun backend serta akun demo/lokal untuk mencoba workspace.
- **Penyimpanan lokal** — SQLite menyimpan akun dan workspace pada perangkat; data lokal tidak otomatis tersinkron ke perangkat lain tanpa backend.

## 🧩 Gambaran arsitektur

```text
Layar Flutter
    ↓
Riverpod (state aplikasi)
    ↓
Repository fitur ──→ API Client (Dio) ──→ Backend FastAPI
    ↓
SQLite lokal                 Secure token storage
```

Struktur kode dipisahkan berdasarkan fitur dan tanggung jawab:

| Direktori | Tanggung jawab |
|---|---|
| `lib/features/` | Layar dan alur fitur seperti autentikasi, project, tugas, tim, dan AI |
| `lib/core/state/` | State bersama dan koordinasi data aplikasi |
| `lib/core/network/` | Klien HTTP dan komunikasi dengan backend |
| `lib/core/storage/` | Penyimpanan akun, workspace, dan token |
| `lib/core/router/` | Navigasi aplikasi |
| `lib/shared/` | Model data dan widget yang digunakan lintas fitur |
| `test/` | Pengujian widget dan alur fitur |

## 🛠️ Teknologi

| Area | Teknologi |
|---|---|
| Mobile | Flutter, Dart |
| UI | Material 3 |
| State management | Riverpod |
| Navigasi | GoRouter |
| HTTP/API | Dio |
| Database lokal | SQLite melalui `sqflite` |
| Penyimpanan token | `flutter_secure_storage` |
| Backend | FastAPI (dijalankan terpisah) |

## 🚀 Menjalankan aplikasi

### Prasyarat

- Flutter SDK dengan Dart `>=3.4.0 <4.0.0`
- Android Studio atau perangkat/emulator untuk menjalankan aplikasi Android
- Backend FastAPI Teamly jika ingin menggunakan layanan server dan sinkronisasi

### Instalasi dan menjalankan

Dari direktori proyek:

```bash
flutter pub get
flutter run
```

Aplikasi menggunakan alamat backend default berikut:

- Android emulator: `http://10.0.2.2:8000`
- Platform lain: `http://localhost:8000`

Untuk memakai alamat backend lain, jalankan:

```bash
flutter run --dart-define=API_BASE_URL=http://ALAMAT-BACKEND:8000
```

Pada perangkat Android fisik, gunakan alamat IP komputer yang menjalankan backend dan pastikan keduanya berada di jaringan yang sama. Untuk mencoba akun demo dan memahami batasan penyimpanan lokal, lihat [panduan akun demo offline](docs/offline-demo-accounts.md).

## 📦 Build dan pengujian

Build APK Android:

```bash
flutter build apk
```

File APK tersedia di `build/app/outputs/flutter-apk/`.

Jalankan pengujian:

```bash
flutter test
```

## 🔐 Konfigurasi dan keamanan

Atur alamat API melalui `API_BASE_URL`; jangan menanamkan kata sandi, API key Gemini, maupun kredensial Gmail SMTP ke aplikasi mobile. Integrasi AI dan email harus dikonfigurasi serta dijalankan di backend.

## 👥 Tim pengembang

Dikembangkan oleh **Kelompok 6 — Kelas C Pemrograman Mobile** sebagai proyek aplikasi mobile kolaborasi dan manajemen tugas kelompok.
