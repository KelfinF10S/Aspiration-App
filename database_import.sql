CREATE DATABASE IF NOT EXISTS db_aspirasi_siswa;

USE db_aspirasi_siswa;

CREATE TABLE IF NOT EXISTS aspirasi (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nomor_unik VARCHAR(20) NOT NULL,
    nama_siswa VARCHAR(100) NOT NULL,
    nis VARCHAR(20) NOT NULL,
    keluhan TEXT NOT NULL,
    isi_aspirasi TEXT NOT NULL,
    tanggal DATE NOT NULL,
    waktu TIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_nomor_unik (nomor_unik),
    INDEX idx_nis (nis),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS admin (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO admin (username, password) VALUES ('Admin', '00p1vm');

SELECT 'Database setup completed successfully!' AS Status;
SELECT * FROM admin;
