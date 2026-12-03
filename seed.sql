-- Data contoh yang mengikuti kolom model dan aturan validasi controller.
-- Jalankan setelah npm run db:sync. ID 1001+ menghindari data default
-- (admin dan tahun ajaran/semester) yang dibuat oleh databaseSync.js.
-- Ganti seluruh data contoh dengan data sekolah yang sebenarnya.

BEGIN;

-- Akun. Kedua akun memakai password awal: admin123.
-- Segera ganti password melalui aplikasi setelah login.
INSERT INTO users (id, username, email, password_hash, role, status, created_at)
VALUES
  (1001, 'admin_seed', 'admin.seed@siakad.sd', '$2b$12$3X6FH4A/b9lZlgWPthKSSuwk8nkVgpI4qFkBckuFfewG/MbzV4JM2', 'Admin', 'Aktif', CURRENT_TIMESTAMP),
  (1002, 'guru_seed', 'guru.seed@siakad.sd', '$2b$12$3X6FH4A/b9lZlgWPthKSSuwk8nkVgpI4qFkBckuFfewG/MbzV4JM2', 'Guru', 'Aktif', CURRENT_TIMESTAMP);

-- Pegawai Guru dihubungkan dengan akun role Guru (seperti createUser controller).
INSERT INTO pegawai (id, user_id, nama_lengkap, nip, jenis_kelamin, jabatan, tanggal_lahir, telepon, alamat)
VALUES (1001, 1002, 'Budi Santoso, S.Pd.', '198501012010011001', 'Laki-laki', 'Guru Kelas', '1985-01-01', '081234567890', 'Jl. Pendidikan No. 1');

-- Kolom tanggal_lahir wajib; controller siswa juga mewajibkan NIS.
INSERT INTO siswa (
  id, nama_lengkap, nis, nisn, jenis_kelamin, tempat_lahir, tanggal_lahir,
  telepon_ortu, alamat, status, "createdAt", "updatedAt"
)
VALUES (
  1001, 'Siti Aminah', '2027001', '0123456789', 'Perempuan', 'Jakarta',
  '2018-05-10', '081298765432', 'Jl. Merdeka No. 5', 'Aktif',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
);
        
-- Buat kedua semester sebagaimana databaseSync.js. Ganjil menjadi semester aktif.
INSERT INTO tahun_ajaran (id, tahun, status, "createdAt", "updatedAt")
VALUES (1001, '2027/2028', 'Aktif', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO semester (id, tahun_ajaran_id, nama, status)
VALUES
  (1001, 1001, 'Ganjil', 'Aktif'),
  (1002, 1001, 'Genap', 'Nonaktif');

INSERT INTO kelas (id, nama_kelas, tingkat, wali_kelas_id)
VALUES (1001, '1A', 1, 1001);

INSERT INTO mata_pelajaran (id, kode_mapel, nama_mapel, kelompok, kkm, status)
VALUES (1001, 'BIN', 'Bahasa Indonesia', 'Umum', 75, 'Aktif');

-- Siswa dimasukkan ke kelas dan semester aktif; controller nilai memeriksa relasi ini.
INSERT INTO siswa_di_kelas (id, siswa_id, kelas_id, semester_id)
VALUES (1001, 1001, 1001, 1001);

INSERT INTO jadwal_pelajaran (id, kelas_id, mapel_id, guru_id, semester_id, hari, jam_mulai, jam_selesai)
VALUES (1001, 1001, 1001, 1001, 1001, 'Senin', '08:00:00', '09:00:00');

-- Status absensi yang diterima model/controller hanya S (sakit), I (izin), A (alpha).
INSERT INTO absensi_harian (id, siswa_id, tanggal, status, keterangan, semester_id)
VALUES (1001, 1001, CURRENT_DATE, 'S', 'Sakit', 1001);

INSERT INTO pengajaran (id, guru_id, mapel_id, kelas_id, semester_id)
VALUES (1001, 1001, 1001, 1001, 1001);

-- Controller konfigurasi bobot mengharuskan jumlah bobot tepat 100.
INSERT INTO konfigurasi_bobot (id, pengajaran_id, bobot_harian, bobot_pts, bobot_pas)
VALUES (1001, 1001, 40.00, 30.00, 30.00);

INSERT INTO penilaian (id, pengajaran_id, nama_penilaian, tipe, kategori)
VALUES (1001, 1001, 'Tugas Harian 1', 'Harian', 'Pengetahuan');

-- Nilai harus 0-100 dan siswa sudah terdaftar pada kelas pengajaran.
INSERT INTO nilai (id, penilaian_id, siswa_id, nilai)
VALUES (1001, 1001, 1001, 85.00);

INSERT INTO rapor (id, siswa_id, semester_id, catatan_wali_kelas, sikap_spiritual, sikap_sosial)
VALUES (1001, 1001, 1001, 'Terus semangat belajar.', 'Berdoa sebelum dan sesudah kegiatan.', 'Bersikap santun dan bekerja sama.');

INSERT INTO nilai_rapor (
  id, rapor_id, mapel_id, nilai_pengetahuan, predikat_pengetahuan,
  deskripsi_pengetahuan, nilai_keterampilan, predikat_keterampilan,
  deskripsi_keterampilan, "createdAt", "updatedAt"
)
VALUES (
  1001, 1001, 1001, 85, 'B', 'Memahami materi dengan baik.', 88, 'B',
  'Mampu mempraktikkan keterampilan dengan baik.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
);

INSERT INTO ekstrakurikuler (id, nama_ekskul)
VALUES (1001, 'Pramuka');

INSERT INTO nilai_ekskul_siswa (id, rapor_id, ekskul_id, nilai, deskripsi)
VALUES (1001, 1001, 1001, 'Baik', 'Aktif mengikuti kegiatan Pramuka.');

-- Pastikan auto-increment berlanjut setelah ID contoh yang dimasukkan manual.
SELECT setval(pg_get_serial_sequence('users', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM users), 1), 1));
SELECT setval(pg_get_serial_sequence('pegawai', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM pegawai), 1), 1));
SELECT setval(pg_get_serial_sequence('siswa', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM siswa), 1), 1));
SELECT setval(pg_get_serial_sequence('tahun_ajaran', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM tahun_ajaran), 1), 1));
SELECT setval(pg_get_serial_sequence('semester', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM semester), 1), 1));
SELECT setval(pg_get_serial_sequence('kelas', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM kelas), 1), 1));
SELECT setval(pg_get_serial_sequence('mata_pelajaran', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM mata_pelajaran), 1), 1));
SELECT setval(pg_get_serial_sequence('siswa_di_kelas', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM siswa_di_kelas), 1), 1));
SELECT setval(pg_get_serial_sequence('jadwal_pelajaran', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM jadwal_pelajaran), 1), 1));
SELECT setval(pg_get_serial_sequence('absensi_harian', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM absensi_harian), 1), 1));
SELECT setval(pg_get_serial_sequence('pengajaran', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM pengajaran), 1), 1));
SELECT setval(pg_get_serial_sequence('konfigurasi_bobot', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM konfigurasi_bobot), 1), 1));
SELECT setval(pg_get_serial_sequence('penilaian', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM penilaian), 1), 1));
SELECT setval(pg_get_serial_sequence('nilai', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM nilai), 1), 1));
SELECT setval(pg_get_serial_sequence('rapor', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM rapor), 1), 1));
SELECT setval(pg_get_serial_sequence('nilai_rapor', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM nilai_rapor), 1), 1));
SELECT setval(pg_get_serial_sequence('ekstrakurikuler', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM ekstrakurikuler), 1), 1));
SELECT setval(pg_get_serial_sequence('nilai_ekskul_siswa', 'id'), GREATEST(COALESCE((SELECT MAX(id) FROM nilai_ekskul_siswa), 1), 1));

COMMIT;
