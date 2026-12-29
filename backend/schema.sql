-- =============================================================================
-- CampusLost - Skema Database TiDB Cloud Serverless (MySQL 8 / TiDB Compatible)
-- =============================================================================
-- Cara menjalankan:
--   1. Buka TiDB Cloud Console -> Cluster -> SQL Editor.
--   2. Buat database (jika belum ada) dan jalankan seluruh isi file ini.
--   3. SEGERA ganti password Admin default di lingkungan produksi!
--      Buat hash baru dari folder backend/:
--      node utils/hashPassword.js "PasswordBaruKuat2026!"
--
-- Akun Admin Default (HANYA UNTUK PENGUJIAN AWAL):
--   Username : admin
--   Password : CampusAdmin2026!
-- =============================================================================

CREATE DATABASE IF NOT EXISTS campuslost
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE campuslost;

-- -----------------------------------------------------------------------------
-- 1. Tabel Admin
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS admins (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(60) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 2. Tabel Laporan Barang Hilang & Temuan
--    Catatan privasi: kolom private_contact HANYA boleh diakses oleh Admin.
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reports (
  id INT AUTO_INCREMENT PRIMARY KEY,
  report_code VARCHAR(32) NOT NULL UNIQUE,
  type ENUM('lost', 'found') NOT NULL,
  item_name VARCHAR(120) NOT NULL,
  description TEXT NOT NULL,
  location VARCHAR(150) NOT NULL,
  event_date DATE NOT NULL,
  image_url VARCHAR(500) NULL,
  status ENUM('hilang', 'ditemukan', 'diproses', 'dikembalikan', 'ditutup') NOT NULL DEFAULT 'hilang',
  private_contact VARCHAR(150) NULL,
  is_published TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_reports_published_status (is_published, status),
  INDEX idx_reports_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 3. Tabel Permintaan Jadwal Ketemuan (untuk barang berstatus 'ditemukan')
--    Verifikasi kepemilikan dilakukan secara tatap muka saat ketemuan.
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS appointments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  report_id INT NOT NULL,
  requester_alias VARCHAR(80) NOT NULL,
  private_contact VARCHAR(150) NOT NULL,
  scheduled_date DATE NOT NULL,
  scheduled_time TIME NOT NULL,
  notes VARCHAR(500) NULL,
  status ENUM('menunggu', 'disetujui', 'selesai', 'dibatalkan') NOT NULL DEFAULT 'menunggu',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_appointments_report_status (report_id, status),
  INDEX idx_appointments_schedule (scheduled_date, scheduled_time),
  CONSTRAINT fk_appointments_report
    FOREIGN KEY (report_id) REFERENCES reports(id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 4. Tabel Riwayat Serah Terima (Administrasi sederhana, TANPA kolom foto)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS handover_records (
  id INT AUTO_INCREMENT PRIMARY KEY,
  report_id INT NOT NULL,
  finder_name VARCHAR(120) NOT NULL,
  receiver_name VARCHAR(120) NOT NULL,
  admin_id INT NOT NULL,
  handover_date DATETIME NOT NULL,
  notes VARCHAR(500) NULL,
  INDEX idx_handover_report (report_id),
  INDEX idx_handover_date (handover_date),
  CONSTRAINT fk_handover_report
    FOREIGN KEY (report_id) REFERENCES reports(id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_handover_admin
    FOREIGN KEY (admin_id) REFERENCES admins(id)
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- SEED DATA: 1 Akun Admin Default + Data Dummy Realistis
-- =============================================================================

INSERT IGNORE INTO admins (id, username, password_hash, full_name) VALUES
  (
    1,
    'admin',
    '$2a$10$dc28Buqid7cZLWqHnPY3x.IOu70Uv3ewDWklKUzH1UcaxNLynb0ki',
    'Petugas Kemahasiswaan'
  );

-- Laporan yang sudah dimoderasi (is_published = 1) + 1 antrean moderasi (is_published = 0)
-- image_url dikosongkan (NULL) sampai Admin/pengguna mengunggah foto asli ke Cloudinary.
INSERT IGNORE INTO reports
  (id, report_code, type, item_name, description, location, event_date, image_url, status, private_contact, is_published)
VALUES
  (
    1,
    'CL-TM-2026-A1B2C3',
    'found',
    'Tumbler Stainless Hitam 750ml',
    'Botol minum warna hitam doff dengan tutup ulir bambu. Ada sedikit goresan halus di bagian bawah botol.',
    'Perpustakaan Pusat Lantai 2',
    '2026-12-27',
    NULL,
    'ditemukan',
    'Diserahkan petugas piket perpus (Ext. 204)',
    1
  ),
  (
    2,
    'CL-TM-2026-D4E5F6',
    'found',
    'Kunci Motor Lipat Hitam',
    'Satu buah kunci motor dengan gantungan kulit cokelat tua dan ring logam perak tanpa label nomor.',
    'Area Parkir Gedung Teknik',
    '2026-12-26',
    NULL,
    'ditemukan',
    'Ditemukan satpam shift pagi (Pos Barat)',
    1
  ),
  (
    3,
    'CL-HL-2026-G7H8I9',
    'lost',
    'Kalkulator Ilmiah Casio FX-991',
    'Casing pelindung geser warna abu-abu tua. Hilang setelah jam kuliah pagi di meja baris tengah.',
    'Ruang Kuliah B-304',
    '2026-12-25',
    NULL,
    'hilang',
    'kontak-pelapor-1@kampus.example',
    1
  ),
  (
    4,
    'CL-TM-2026-J1K2L3',
    'found',
    'Kacamata Baca Bingkai Tipis',
    'Bingkai logam hitam tipis disimpan di dalam kotak keras kain warna abu-abu tanpa merek mencolok.',
    'Kantin Utama Meja Selatan',
    '2026-12-24',
    NULL,
    'diproses',
    'Dititipkan pengelola kantin (Kios 03)',
    1
  ),
  (
    5,
    'CL-HL-2026-M4N5O6',
    'lost',
    'Jaket Windbreaker Hijau Zaitun',
    'Ukuran L, terdapat resleting depan penuh dan dua saku samping. Tertinggal saat hujan sore hari.',
    'Lobby Gedung Auditorium',
    '2026-12-22',
    NULL,
    'hilang',
    'kontak-pelapor-2@kampus.example',
    1
  ),
  (
    6,
    'CL-TM-2026-P7Q8R9',
    'found',
    'Flashdisk Logam 64GB',
    'Flashdisk bodi aluminium warna perak dengan tali gantungan kain hitam pendek tanpa tulisan nama.',
    'Lab Komputer Gedung C',
    '2026-12-20',
    NULL,
    'dikembalikan',
    'Dititipkan laboran ruang C-201',
    1
  ),
  (
    7,
    'CL-TM-2026-S1T2U3',
    'found',
    'Payung Lipat Otomatis Biru Tua',
    'Payung lipat ringkas gagang karet hitam, kondisi kain bersih dengan sarung berwarna senada.',
    'Halte Shuttle Kampus Timur',
    '2026-12-18',
    NULL,
    'dikembalikan',
    'Ditemukan petugas kebersihan',
    1
  ),
  (
    8,
    'CL-HL-2026-V4W5X6',
    'lost',
    'Dompet Kartu Kulit Cokelat',
    'Dompet tipis khusus kartu tanpa uang tunai dalam jumlah besar. Mohon hubungi melalui Admin.',
    'Selasar Fakultas Ekonomi',
    '2026-12-28',
    NULL,
    'hilang',
    'kontak-anonim-3@kampus.example',
    0
  );

-- Contoh jadwal ketemuan (tampil hanya di Panel Admin)
INSERT IGNORE INTO appointments
  (id, report_id, requester_alias, private_contact, scheduled_date, scheduled_time, notes, status)
VALUES
  (
    1,
    1,
    'Mahasiswa R',
    'mhs-r@kampus.example',
    '2026-12-30',
    '10:00:00',
    'Siap menyebutkan ciri tutup botol dan lokasi duduk saat tertinggal.',
    'menunggu'
  ),
  (
    2,
    4,
    'Pegawai D',
    'pegawai-d@kampus.example',
    '2026-12-29',
    '14:30:00',
    'Pengambilan di Ruang Kemahasiswaan lantai 1.',
    'disetujui'
  ),
  (
    3,
    6,
    'Mahasiswa A',
    'mhs-a@kampus.example',
    '2026-12-21',
    '11:00:00',
    'Verifikasi isi folder proyek akhir saat tatap muka.',
    'selesai'
  );

-- Contoh riwayat serah terima sederhana (TANPA FOTO)
INSERT IGNORE INTO handover_records
  (id, report_id, finder_name, receiver_name, admin_id, handover_date, notes)
VALUES
  (
    1,
    6,
    'Laboran Gedung C',
    'Mahasiswa A (Terverifikasi)',
    1,
    '2026-12-21 11:15:00',
    'Kepemilikan terverifikasi tatap muka dengan mencocokkan nama folder tugas.'
  ),
  (
    2,
    7,
    'Petugas Kebersihan Timur',
    'Dosen B (Terverifikasi)',
    1,
    '2026-12-19 09:40:00',
    'Barang diterima dalam kondisi baik dan lengkap.'
  );
