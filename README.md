# Teamly Flutter 🚀

> **Aplikasi mobile Teamly untuk kolaborasi dan manajemen tugas kelompok mahasiswa berbasis AI.**

Teamly membantu kelompok mahasiswa merumuskan ide proyek, membagi pekerjaan, memantau progres, dan berkolaborasi. Folder ini berisi aplikasi mobile Flutter yang terhubung ke backend Teamly; backend menangani API, layanan AI, dan notifikasi email.

## ✨ Fitur

- **Generator ide proyek** untuk membantu menyusun konsep dan ruang lingkup tugas.
- **Dashboard** untuk melihat ringkasan progres proyek dan tugas.
- **Manajemen tugas** untuk mengatur pekerjaan dan memantau statusnya.
- **Kolaborasi tim** untuk melihat proyek dan anggota kelompok.
- **Login, registrasi, dan profil** untuk pengalaman pengguna Teamly.
- **Penyimpanan lokal** untuk mendukung data workspace dan penggunaan aplikasi.
- **Asisten AI** yang terhubung melalui backend Teamly.

## 🛠️ Teknologi

| Komponen | Teknologi |
|---|---|
| Aplikasi mobile | Flutter, Dart |
| State management | Riverpod |
| Navigasi | GoRouter |
| Komunikasi API | Dio |
| Penyimpanan lokal | SQLite (`sqflite`) |
| Penyimpanan token | `flutter_secure_storage` |
| Backend | FastAPI (dijalankan terpisah) |

## 🚀 Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang dan backend FastAPI Teamly aktif.

```bash
flutter pub get
flutter run
```

Secara default, aplikasi menggunakan `http://10.0.2.2:8000` pada Android emulator dan `http://localhost:8000` pada platform lain. Untuk mengganti alamat backend, jalankan dengan `API_BASE_URL`:

```bash
flutter run --dart-define=API_BASE_URL=http://ALAMAT-BACKEND:8000
```

Untuk perangkat Android fisik, ganti `ALAMAT-BACKEND` dengan alamat IP komputer pada jaringan lokal yang sama. Pastikan backend dapat dijangkau dari perangkat tersebut.

Panduan konfigurasi backend, termasuk Gmail SMTP dan Gemini API, tersedia di README utama repository Teamly. Jangan menyimpan kata sandi, API key, atau rahasia backend di dalam aplikasi Flutter.

## 📱 Build Android

```bash
flutter build apk
```

APK hasil build tersedia di `build/app/outputs/flutter-apk/`.

## 🧪 Pengujian

```bash
flutter test
```

## 👥 Tim Pengembang

Dikembangkan oleh **Kelompok 6 — Kelas C Pemrograman Mobile**.
