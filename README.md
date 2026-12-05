# Teamly Flutter 🚀

> **Platform kolaborasi dan manajemen tugas kelompok mahasiswa berbasis AI, kini dalam aplikasi mobile Flutter.**

Teamly membantu mahasiswa merumuskan ide tugas kuliah, membagi pekerjaan, memantau progres sprint, dan berkolaborasi dalam satu workspace. README ini mengikuti gambaran produk pada [README branch `Teamly`](https://github.com/nahdahchaidir/Teamly/blob/Teamly/README.md), dengan teknologi dan panduan yang disesuaikan untuk aplikasi Flutter di repository ini.

## ✨ Fitur Unggulan

### 1. 💡 Temukan Ide (AI Project Generator)

Generator ide membantu kelompok yang belum menentukan topik atau ruang lingkup tugas. Alur terpandu mengumpulkan konteks proyek agar rekomendasi lebih relevan dengan kebutuhan tim.

- **Survey interaktif** berdasarkan bidang minat (kampus, UMKM, edukasi, kesehatan, atau lingkungan), topik mata kuliah, platform tujuan, ukuran tim, dan tingkat kesulitan.
- **Tiga alternatif konsep proyek** yang dapat memuat nama, tagline, latar belakang masalah, dan ringkasan solusi.
- **Rekomendasi tech stack dan fitur MVP** sebagai arahan awal untuk merencanakan implementasi.
- **Task seeding** untuk mengubah ide terpilih menjadi daftar modul tugas awal yang lebih terstruktur.

Pemrosesan AI dilakukan melalui backend Teamly; aplikasi mobile tidak menyimpan API key Gemini.

### 2. 📊 Dashboard Proyek dan Analitik

Dashboard menyajikan ringkasan pekerjaan dalam workspace agar tim dapat memahami progres tanpa harus membuka setiap tugas satu per satu.

- **Ringkasan sprint** yang dapat menampilkan total tugas, tugas selesai, tugas berjalan, tugas terlambat, dan persentase progres project.
- **Peringatan deadline** untuk membantu tim mengenali pekerjaan yang mendekati tenggat atau sudah terlambat.
- **Analitik beban kerja** berdasarkan jam kerja dan jumlah tugas aktif setiap anggota.
- **Insight berbantuan AI** untuk membantu mengevaluasi risiko jadwal dan kebutuhan project.

### 3. 📋 Papan Tugas Kanban dan Feedback

Papan Kanban membantu anggota mengikuti perjalanan tugas dari awal sampai selesai. Teamly menyediakan empat status: **To Do**, **In Progress**, **In Review**, dan **Done**.

- **Informasi tugas terstruktur** seperti kategori, slot waktu pengerjaan, prioritas, penanggung jawab, tenggat, dan estimasi waktu.
- **Pencarian dan filter** untuk menemukan pekerjaan berdasarkan kata kunci dan prioritas.
- **Tampilan papan dan daftar** agar anggota dapat memilih cara memantau pekerjaan.
- **Ruang chat dan feedback** agar diskusi tentang tugas terpisah dari pengaturan teknis tugas.
- **Sudut pandang anggota** untuk beralih antara tugas pribadi dan seluruh tugas tim.

Backend Teamly dapat mengirim notifikasi email saat tugas dibuat atau diperbarui, serta mendukung pengiriman detail tugas secara manual. Pengiriman email memerlukan konfigurasi Gmail SMTP di backend.

### 4. 👥 Kolaborasi dan Manajemen Tim

Fitur kolaborasi membantu mengelola anggota dan peran di setiap project, dengan **Project Leader** dan **Member** sebagai peran utama.

- **Pengelolaan profil anggota** seperti nama, peran, email, dan warna avatar.
- **Validasi anggota** untuk mengurangi data anggota atau email yang terduplikasi dalam satu project.
- **Undangan project melalui email** jika layanan email backend telah dikonfigurasi.
- **Sinkronisasi akun dan anggota** melalui backend Teamly agar project dapat digunakan bersama.

### 5. 🤖 Teamly AI Coach

AI Coach menyediakan ruang konsultasi untuk membantu tim memikirkan langkah berikutnya, misalnya menganalisis risiko deadline, menyusun pembagian laporan, atau mengevaluasi beban kerja.

Fitur ini memerlukan koneksi ke backend FastAPI dan konfigurasi layanan AI di sisi server.

## 📱 Aplikasi mobile dalam repository ini

Repository ini berisi aplikasi klien Flutter, bukan kode backend. Aplikasi menyediakan alur autentikasi, workspace project, dashboard, generator ide, Kanban tugas, kolaborasi tim, dan AI Coach. Akun serta workspace demo/lokal disimpan di perangkat; data lokal tidak otomatis tersinkron ke perangkat lain.

## 🧩 Arsitektur

```text
Layar Flutter
    ↓
Riverpod (state aplikasi)
    ↓
Repository fitur ──→ API Client (Dio) ──→ Backend FastAPI
    ↓
SQLite lokal                 Secure token storage
```

| Direktori | Tanggung jawab |
|---|---|
| `lib/features/` | Layar dan alur autentikasi, project, tugas, tim, dan AI |
| `lib/core/state/` | State bersama dan koordinasi data aplikasi |
| `lib/core/network/` | Klien HTTP untuk komunikasi dengan backend |
| `lib/core/storage/` | Database lokal dan penyimpanan token |
| `lib/core/router/` | Konfigurasi navigasi aplikasi |
| `lib/shared/` | Model data dan widget yang digunakan lintas fitur |
| `test/` | Pengujian widget dan alur fitur |

## 🛠️ Teknologi

| Area | Teknologi |
|---|---|
| Aplikasi mobile | Flutter, Dart |
| UI | Material 3 |
| State management | Riverpod |
| Navigasi | GoRouter |
| Komunikasi API | Dio |
| Database lokal | SQLite melalui `sqflite` |
| Penyimpanan token | `flutter_secure_storage` |
| Backend terintegrasi | FastAPI |
| Layanan backend Teamly | SQLAlchemy, Pydantic, SQLite/PostgreSQL, Gemini API, Gmail SMTP |

Backend dijalankan secara terpisah. Detail setup backend, konfigurasi layanan, dan ringkasan endpoint tersedia di [README branch `Teamly`](https://github.com/nahdahchaidir/Teamly/blob/Teamly/README.md).

## 🚀 Menjalankan aplikasi

### Prasyarat

- Flutter SDK dengan Dart `>=3.4.0 <4.0.0`
- Android Studio atau perangkat/emulator Android
- Backend FastAPI Teamly jika ingin menggunakan layanan server dan sinkronisasi

### Instalasi

Jalankan dari direktori proyek:

```bash
flutter pub get
flutter run
```

Alamat backend default:

- Android emulator: `http://10.0.2.2:8000`
- Platform lain: `http://localhost:8000`

Untuk memakai alamat backend lain:

```bash
flutter run --dart-define=API_BASE_URL=http://ALAMAT-BACKEND:8000
```

Pada perangkat Android fisik, gunakan alamat IP komputer yang menjalankan backend dan pastikan keduanya berada di jaringan yang sama. Untuk informasi akun dan batasan demo lokal, lihat [panduan akun demo offline](docs/offline-demo-accounts.md).

## 📦 Build dan pengujian

Build APK Android:

```bash
flutter build apk --release
```

Hasil build tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

Jalankan pengujian:

```bash
flutter test
```

## 🔐 Keamanan

Atur alamat API melalui `API_BASE_URL`. Jangan menanamkan kata sandi, API key Gemini, atau kredensial Gmail SMTP ke aplikasi mobile. Simpan konfigurasi rahasia di backend Teamly.

## 👥 Tim pengembang

Dikembangkan oleh **Kelompok 6 — Kelas C Pemrograman Mobile** sebagai aplikasi mobile untuk kolaborasi dan manajemen tugas kelompok.
