# Akun Demo Offline

Aplikasi menyiapkan akun demo berikut di SQLite lokal:

| Email | Role |
| --- | --- |
| `admin@teamly.com` | Project Manager |
| `nafaucha@gmail.com` | Frontend Developer / anggota |

Akun demo diautentikasi langsung oleh SQLite lokal menggunakan salt dan hash
PBKDF2, sehingga tidak memerlukan konfigurasi `--dart-define` dan tidak
bergantung pada server saat login. Kredensial demo ini hanya untuk penggunaan
contoh; jangan gunakan ulang untuk akun atau layanan lain.

Login serta pendaftaran akun biasa dapat memakai backend. Jika backend tidak
dapat dijangkau, endpoint tidak ditemukan (404), atau server merespons 5xx,
aplikasi menyediakan fallback akun lokal.

Pendaftaran baru juga dapat dilakukan tanpa backend; akun lokal langsung aktif
dan password disimpan sebagai hash PBKDF2. Akun baru menjadi Project Manager
untuk project yang dibuatnya.

SQLite menyimpan workspace bersama pada instalasi/perangkat yang sama, sehingga
perubahan terlihat saat berganti akun di perangkat tersebut. Tanpa backend,
data tidak tersinkron otomatis ke perangkat lain.

Tautan Google Docs disimpan secara lokal, tetapi membuka dan mengedit dokumen
Google tetap memerlukan internet serta akun Google yang memiliki akses.
