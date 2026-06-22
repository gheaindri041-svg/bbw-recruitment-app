-- Jalankan query ini di database `master` kamu
-- Tambahkan kolom api_token ke tabel pengguna

ALTER TABLE `pengguna` 
ADD COLUMN `api_token` VARCHAR(64) NULL AFTER `status`,
ADD COLUMN `token_created` DATETIME NULL AFTER `api_token`;

-- Index untuk performa
CREATE INDEX idx_api_token ON pengguna(api_token);
