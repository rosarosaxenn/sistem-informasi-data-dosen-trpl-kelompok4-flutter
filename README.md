# Sistem Informasi Data Dosen TRPLL

**Aplikasi Mobile Berbasis Flutter**

Program Studi Teknologi Rekayasa Perangkat Lunak  
Politeknik Negeri Medan

## Deskripsi 

Sistem Informasi Data Dosen TRPL merupakan aplikasi mobile yang dikembangkan untuk memudahkan pengguna dalam mengakses dan mengelola informasi dosen pada Program Studi Teknologi Rekayasa Perangkat Lunak Politeknik Negeri Medan.

Aplikasi ini dibangun menggunakan Flutter dan terintegrasi dengan Web API sebagai perantara komunikasi antara aplikasi mobile dan database server. Melalui integrasi tersebut, aplikasi dapat mengakses, menampilkan, serta mengelola data dosen secara terpusat.

Proyek ini dikembangkan sebagai bagian dari Proyek Akhir mata kuliah Manajemen Database Client Server.

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Pengembangan aplikasi mobile |
| Dart | Bahasa pemrograman |
| REST API | Komunikasi aplikasi dengan server |
| HTTP | Pengiriman request API |
| JSON | Format pertukaran data |
| PostgreSQL | Database server |

## Fitur Aplikasi

### 1. Landing Page
• Menampilkan halaman utama aplikasi.  
• Menampilkan informasi Program Studi TRPL.  
• Menyediakan navigasi menuju halaman lainnya.

### 2. Autentikasi Administrator
• Menyediakan halaman login administrator.  
• Validasi input username dan password.  
• Navigasi menuju dashboard administrator.

### 3. Direktori Data Dosen
• Menampilkan daftar dosen TRPL.  
• Menampilkan informasi dosen.  
• Pencarian data dosen berdasarkan nama, NIP, dan kode dosen.  
• Memuat ulang data dosen.

### 4. Manajemen Data Dosen
• Menampilkan data dosen.  
• Menambahkan data dosen.  
• Mengubah informasi dosen.  
• Menghapus data dosen.  
• Validasi formulir data dosen.

### 5. Integrasi Data Akademik
• Mengambil data dosen dan mata kuliah.  
• Menampilkan informasi dosen pengampu.  
• Mengintegrasikan informasi kelas dan jadwal perkuliahan.

### 6. Dashboard Administrator dan API Tester
• Menyediakan navigasi administrator.  
• Melakukan pengujian endpoint API.  
• Mendukung metode HTTP GET, POST, PUT, PATCH, dan DELETE.  
• Menampilkan response API dalam format JSON.  
• Menampilkan status code dan informasi hasil request.

## Integrasi Web API

Aplikasi Flutter menggunakan Web API untuk berkomunikasi dengan database server.

**Base URL:**

`https://api-data-dosen-trpl-kelompok-4.hostless.app`

### Endpoint yang Digunakan

| Endpoint | Method | Fungsi |
|---|---|---|
| `/api/auth/login` | POST | Login API |
| `/api/auth/verify` | GET | Verifikasi token |
| `/api/dosen` | GET | Mengambil data dosen |
| `/api/dosen/{id}` | GET | Detail dosen |
| `/api/dosen` | POST | Menambahkan dosen |
| `/api/dosen/{id}` | PUT | Memperbarui data dosen |
| `/api/dosen/{id}` | PATCH | Memperbarui sebagian data |
| `/api/dosen/{id}` | DELETE | Menghapus data dosen |
| `/api/dosen/search` | GET | Pencarian dosen |
| `/api/dosen/filter` | GET | Filter data dosen |
| `/api/integrasi` | GET | Mengambil data integrasi |
| `/api/integrasi/dosen/{id}` | GET | Detail integrasi dosen |
| `/api/integrasi/cek-jadwal` | GET | Pemeriksaan jadwal |

## Instalasi dan Menjalankan Aplikasi

### Persyaratan

1. Flutter SDK.
2. Dart SDK.
3. Android Studio atau Visual Studio Code.
4. Android Emulator atau perangkat Android.
5. Git.

### Langkah Instalasi

**1. Clone repository**

```bash
git clone https://github.com/rosarosaxenn/flutter-data-dosen-trpl.git
```

**2. Masuk ke direktori proyek**

```bash
cd flutter-data-dosen-trpl
```

**3. Instal dependencies**

```bash
flutter pub get
```

**4. Periksa konfigurasi Flutter**

```bash
flutter doctor
```

**5. Jalankan aplikasi**

```bash
flutter run
```

## Struktur Proyek

```text
flutter-data-dosen-trpl/
│
├── assets/
│   └── images/
│
├── lib/
│   ├── pages/
│   ├── main.dart
│   └── api_config.dart
│
├── android/
├── ios/
├── pubspec.yaml
└── README.md
```

Struktur di atas merupakan gambaran umum. Sesuaikan dengan struktur source code terbaru.

## Konfigurasi API

Sebelum menjalankan aplikasi, pastikan konfigurasi koneksi Web API sudah sesuai dengan server yang digunakan.

Konfigurasi mencakup:

1. Base URL Web API.
2. Endpoint API.
3. Header HTTP.
4. Mekanisme autentikasi API.

**Catatan keamanan:** API Key dan kredensial rahasia tidak boleh dimasukkan ke repository publik. Gunakan konfigurasi lokal yang tidak diunggah ke GitHub.

## Tim Pengembang

Kelompok 4  
Program Studi Teknologi Rekayasa Perangkat Lunak  
Politeknik Negeri Medan

## Mata Kuliah

Manajemen Database Client Server

Tahun Akademik 2026/2027
