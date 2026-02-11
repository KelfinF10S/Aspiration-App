-- Database schema for Aspiration APP (SQLite version)

CREATE TABLE IF NOT EXISTS aspirasi (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nomor_unik TEXT NOT NULL,
    nama_siswa TEXT NOT NULL,
    nis TEXT NOT NULL,
    keluhan TEXT NOT NULL,
    isi_aspirasi TEXT NOT NULL,
    kategori TEXT NOT NULL DEFAULT 'Lainnya',
    tanggal TEXT NOT NULL,
    waktu TEXT NOT NULL,
    status TEXT DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Create admin user table (simple authentication)
CREATE TABLE IF NOT EXISTS admin (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Insert default admin user (password: 00p1vm)
INSERT INTO admin (username, password) VALUES ('Admin', '00p1vm');

-- Add kategori column if it doesn't exist (for existing databases)
-- ALTER TABLE aspirasi ADD COLUMN kategori TEXT DEFAULT 'Lainnya';
-- ALTER TABLE aspirasi ADD COLUMN status TEXT DEFAULT 'pending';
