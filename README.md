# SIAKAD MISNS API

REST API backend Sistem Informasi Akademik (SIAKAD) MIS Nurussholihin. Aplikasi menggunakan Node.js, Express, Sequelize, dan PostgreSQL.

## Fitur

- Autentikasi JWT dan pembatasan akses berdasarkan role `Admin` dan `Guru`.
- Pengelolaan akun, pegawai, siswa, kelas, tahun ajaran, dan semester.
- Pengelolaan mata pelajaran, pengajaran, jadwal, dan keanggotaan kelas.
- Pencatatan absensi, penilaian, nilai, rapor, dan ekstrakurikuler.
- Endpoint health check di `/api/health`.

## Kebutuhan

- Node.js dan npm.
- PostgreSQL.
- Database PostgreSQL yang dapat diakses aplikasi.

## Instalasi dan konfigurasi

1. Pasang dependency:

   ```bash
   npm install
   ```

2. Buat file `.env` di root proyek. Pilih salah satu cara konfigurasi database berikut.

   Menggunakan connection string:

   ```env
   DATABASE_URL=postgres://USER:PASSWORD@HOST:5432/NAMA_DATABASE
   ```

   Atau konfigurasi terpisah:

   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=siakad_misns
   DB_USER=postgres
   DB_PASSWORD=password_database
   DB_SSL=false
   ```

   Tambahkan konfigurasi aplikasi:

   ```env
   PORT=3000
   NODE_ENV=development
   JWT_SECRET=ganti_dengan_secret_yang_panjang_dan_acak
   JWT_EXPIRES_IN=7d
   CORS_ORIGIN=http://localhost:5173
   ```

   Untuk koneksi PostgreSQL yang mewajibkan SSL, atur `DB_SSL=true` saat menggunakan konfigurasi terpisah. Jika menggunakan `DATABASE_URL`, SSL sudah diaktifkan oleh konfigurasi aplikasi.

3. Sinkronkan skema database:

   ```bash
   npm run db:sync
   ```

   Perintah ini menggunakan Sequelize `sync({ alter: true })` dan membuat data awal jika belum tersedia: akun Admin, tahun ajaran aktif, serta semester Ganjil dan Genap.

4. Jalankan server:

   ```bash
   npm run dev
   ```

   Untuk menjalankan tanpa nodemon:

   ```bash
   npm start
   ```

Server lokal berjalan di `http://localhost:3000` secara default. Endpoint pemeriksaan:

```http
GET /api/health
```

## Akun awal

Jika database belum memiliki akun Admin, sinkronisasi membuat akun berikut:

| Username | Password | Email |
| --- | --- | --- |
| `admin` | `admin123` | `admin@siakad.sd` |

Segera ubah password awal setelah login. Tetapkan `JWT_SECRET` yang kuat dan jangan membagikan file `.env`.

## Autentikasi API

Login melalui `POST /api/auth/login`:

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"admin123"}'
```

Gunakan token yang diterima untuk endpoint terproteksi:

```http
Authorization: Bearer TOKEN_JWT
```

Sebagian besar route memerlukan token. Hak akses ditentukan oleh role; beberapa operasi pengelolaan hanya tersedia untuk `Admin`.

## Daftar endpoint

Semua path di bawah menggunakan prefix `/api`. Route yang membutuhkan autentikasi harus menyertakan header `Authorization: Bearer TOKEN_JWT`.

| Prefix | Fungsi |
| --- | --- |
| `/auth` | Login dan profil pengguna (`POST /login`, `GET /profile`) |
| `/users` | Pengelolaan akun dan status pengguna |
| `/pegawai` | Data pegawai/guru |
| `/siswa` | Data siswa dan status siswa |
| `/kelas` | Kelas dan operasi siswa dalam kelas |
| `/siswa-di-kelas` | Penempatan siswa ke kelas dan semester |
| `/tahun-ajaran` | Tahun ajaran, aktivasi, dan statistik |
| `/semester` | Semester, aktivasi, dan statistik |
| `/mata-pelajaran` | Mata pelajaran dan pencarian |
| `/pengajaran` | Penugasan guru, mata pelajaran, kelas, dan semester |
| `/jadwal-pelajaran` | Jadwal pelajaran |
| `/absensi-harian` | Absensi harian, termasuk input bulk |
| `/konfigurasi-bobot` | Pengaturan bobot penilaian |
| `/penilaian` | Komponen dan kategori penilaian |
| `/nilai` | Nilai siswa dan rekap |
| `/rapor` | Rapor dan proses pembuatan rapor |
| `/nilai-rapor` | Rincian nilai mata pelajaran pada rapor |
| `/ekstrakurikuler` | Data kegiatan ekstrakurikuler |
| `/nilai-ekstrakurikuler` | Nilai ekstrakurikuler siswa |

Setiap kelompok menyediakan operasi sesuai kebutuhan seperti `GET`, `POST`, `PUT`, `PATCH`, dan `DELETE`. Lihat file di `routes/` untuk path, parameter, serta role yang diizinkan pada tiap operasi.

## Data contoh

`seed.sql` berisi contoh `INSERT` untuk tabel-tabel aplikasi. File tersebut bukan bagian dari `npm run db:sync`; jalankan secara manual setelah skema dibuat, dan sesuaikan data contoh untuk lingkungan Anda. SQL ini memasukkan ID secara eksplisit dan tidak dirancang untuk dijalankan berulang kali.

## Struktur proyek

```text
.
├── api/            # Entry point deployment serverless
├── config/         # Konfigurasi koneksi database
├── controllers/    # Logika endpoint
├── middleware/     # Autentikasi dan validasi
├── models/         # Model dan relasi Sequelize
├── routes/         # Definisi endpoint API
├── utils/          # Sinkronisasi dan data awal database
├── app.js          # Setup Express dan pemasangan route
└── server.js       # Entry point server lokal
```

## Deployment

Repository menyertakan `vercel.json` dengan rewrite ke `api/index.js`. Atur environment variable database, JWT, dan CORS pada konfigurasi deployment sebelum menjalankan aplikasi.

## Catatan

- `npm test` saat ini hanya menjalankan placeholder dan belum menjalankan suite pengujian.
- `npm run db:sync` memakai opsi `alter: true`; untuk produksi, evaluasi skema database dan gunakan proses migrasi yang terkontrol sebelum deployment.
