-- =============================================
-- DATABASE SETUP - Sistem Point Prestasi & Pelanggaran
-- =============================================

-- Buat Database (opsional, jika belum ada)
CREATE DATABASE IF NOT EXISTS db_sekolah;
USE db_sekolah;

-- Tabel Siswa
CREATE TABLE IF NOT EXISTS siswa (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(255) NOT NULL,
  kelas VARCHAR(50),
  nis VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL
);

-- Tabel Guru
CREATE TABLE IF NOT EXISTS guru (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nip VARCHAR(50) UNIQUE NOT NULL,
  nama VARCHAR(255) NOT NULL,
  password VARCHAR(255) NOT NULL
);

-- Tabel Jenis Catatan (Prestasi & Pelanggaran) dengan Foto
CREATE TABLE IF NOT EXISTS jenis_catatan (
  id_jenis INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(255) NOT NULL,
  deskripsi TEXT,
  tipe ENUM('prestasi', 'pelanggaran') NOT NULL,
  poin INT NOT NULL DEFAULT 0,
  foto VARCHAR(500) DEFAULT NULL
);

-- Tabel Catatan Siswa (Riwayat point yang diberikan guru ke siswa)
CREATE TABLE IF NOT EXISTS catatan_siswa (
  id INT AUTO_INCREMENT PRIMARY KEY,
  id_siswa INT NOT NULL,
  id_guru INT NOT NULL,
  id_jenis INT NOT NULL,
  keterangan TEXT,
  foto_bukti VARCHAR(500) DEFAULT NULL,
  tanggal DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_siswa) REFERENCES siswa(id) ON DELETE CASCADE,
  FOREIGN KEY (id_guru) REFERENCES guru(id) ON DELETE CASCADE,
  FOREIGN KEY (id_jenis) REFERENCES jenis_catatan(id_jenis) ON DELETE CASCADE
);

-- =============================================
-- DATA AWAL JENIS CATATAN - PRESTASI
-- =============================================
INSERT INTO jenis_catatan (nama, deskripsi, tipe, poin) VALUES
-- Prestasi Lomba
('Juara Lomba 1 Kabupaten', 'Juara Lomba 1 Kabupaten', 'prestasi', 50),
('Juara Lomba 2 Kabupaten', 'Juara Lomba 2 Kabupaten', 'prestasi', 40),
('Juara Lomba 3 Kabupaten', 'Juara Lomba 3 Kabupaten', 'prestasi', 30),
('Juara Lomba 1 Provinsi', 'Juara Lomba 1 Provinsi', 'prestasi', 80),
('Juara Lomba 2 Provinsi', 'Juara Lomba 2 Provinsi', 'prestasi', 70),
('Juara Lomba 3 Provinsi', 'Juara Lomba 3 Provinsi', 'prestasi', 60),
('Juara Lomba 1 Nasional', 'Juara Lomba 1 Nasional', 'prestasi', 120),
('Juara Lomba 2 Nasional', 'Juara Lomba 2 Nasional', 'prestasi', 100),
('Juara Lomba 3 Nasional', 'Juara Lomba 3 Nasional', 'prestasi', 90),
-- Prestasi Sikap & Kegiatan
('Bersikap sopan dan santun', 'Bersikap sopan dan santun', 'prestasi', 5),
('Shalat Dhuha', 'Shalat Dhuha', 'prestasi', 5),
('Tadarus Alquran', 'Tadarus Alquran', 'prestasi', 3),
('Terlibat aktif dalam menyampaikan ide dan tanggapan terhadap materi pelajaran', 'Terlibat aktif dalam menyampaikan ide dan tanggapan terhadap materi pelajaran', 'prestasi', 3),
('Berperan Aktif Dalam Pembelajaran Tefa', 'Berperan Aktif Dalam Pembelajaran Tefa', 'prestasi', 5),
('Sangat peduli dengan kebersihan kelas dan lingkungan sekolah', 'Sangat peduli dengan kebersihan kelas dan lingkungan sekolah', 'prestasi', 5),
('Sangat peduli terhadap teman yang memerlukan bantuan', 'Sangat peduli terhadap teman yang memerlukan bantuan', 'prestasi', 5),
('Sangat aktif dalam kelompok belajarnya', 'Sangat aktif dalam kelompok belajarnya', 'prestasi', 5),
('Bertanggung jawab atas kelasnya sebagai KM', 'Bertanggung jawab atas kelasnya sebagai KM', 'prestasi', 5),
('Bertanggung jawab atas tugasnya sebagai sekretaris kelas', 'Bertanggung jawab atas tugasnya sebagai sekretaris kelas', 'prestasi', 5),
('Bertanggung jawab atas tugasnya sebagai bendahara kelas', 'Bertanggung jawab atas tugasnya sebagai bendahara kelas', 'prestasi', 5),
('Bertanggung jawab atas tugasnya sebagai seksi peralatan kelas', 'Bertanggung jawab atas tugasnya sebagai seksi peralatan kelas', 'prestasi', 5),
('Mengerjakan tugas dari guru mata pelajaran dengan tepat waktu', 'Mengerjakan tugas dari guru mata pelajaran dengan tepat waktu', 'prestasi', 5),
('Selalu melaksanakan piket kebersihan kelas maupun lingkungan sekolah dengan penuh tanggung jawab', 'Selalu melaksanakan piket kebersihan kelas maupun lingkungan sekolah dengan penuh tanggung jawab', 'prestasi', 5);

-- =============================================
-- DATA AWAL JENIS CATATAN - PELANGGARAN
-- =============================================
INSERT INTO jenis_catatan (nama, deskripsi, tipe, poin) VALUES
('Terlambat kultum < 15 Menit', 'Siswa yang terlambat mengikuti kultum tidak lebih dari pukul 06.45 WIB', 'pelanggaran', 3),
('Terlambat Kultum > 15 menit', 'Siswa yang terlambat mengikuti kultum lebih dari pukul 06.45 WIB', 'pelanggaran', 5),
('Tidak mengikuti upacara', 'Siswa tidak mengikuti upacara hari senin/upacara lainnya', 'pelanggaran', 3),
('Tidak memakai kelengkapan upacara', 'Siswa tidak memakai kelengkapan upacara', 'pelanggaran', 3),
('Tidak memakai seragam lengkap', 'Siswa tidak memakai seragam lengkap', 'pelanggaran', 3),
('Tidak memakai seragam program keahlian', 'Siswa tidak memakai seragam program keahlian', 'pelanggaran', 3),
('Tidak memakai seragam pramuka', 'Siswa tidak memakai seragam pramuka', 'pelanggaran', 3),
('Tidak memakai sepatu berwarna hitam', 'Siswa tidak memakai sepatu berwarna hitam', 'pelanggaran', 3),
('Tidak memakai kaos kaki berwarna putih', 'Siswa tidak memakai kaos kaki berwarna putih', 'pelanggaran', 3),
('Tidak memakai sepatu & kaos kaki hitam', 'Siswa tidak memakai sepatu berwarna hitam dan kaos kaki berwarna putih', 'pelanggaran', 5),
('Putri yang memakai perhiasan', 'Siswa putri yang memakai perhiasan atau bersolek berlebihan', 'pelanggaran', 3),
('Putri yang tidak pakai jilbab/ciput', 'Siswa putri yang tidak memakai dalam jilbab/ciput', 'pelanggaran', 3),
('Putra yang memakai perhiasan', 'Siswa putra yang memakai perhiasan, menggambari badan dalam bentuk apapun dan atau berambut gondrong/model yang tidak pantas', 'pelanggaran', 5),
('Tidak berlaku sopan', 'Siswa yang tidak berlaku sopan kepada warga sekolah', 'pelanggaran', 3),
('Merusak nama baik diri', 'Siswa yang mencemarkan / merusak nama baik diri, keluarga dan sekolah', 'pelanggaran', 30);

-- =============================================
-- DATA AWAL GURU & SISWA
-- =============================================
INSERT INTO guru (nip, nama, password) VALUES ('123456', 'Bapak Guru', 'password123');

INSERT INTO siswa (nama, kelas, nis, password) VALUES 
('Ahmad Fauzi', 'XII RPL 1', '2024001', 'siswa123'),
('Siti Nurhaliza', 'XII RPL 1', '2024002', 'siswa123'),
('Budi Santoso', 'XI TKJ 2', '2024003', 'siswa123');
