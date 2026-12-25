-- Praktikum P11: Partitioning MySQL
DROP DATABASE IF EXISTS db_apotek;
CREATE DATABASE db_apotek;
USE db_apotek;

-- 1. RANGE: penjualan obat berdasarkan tahun
CREATE TABLE penjualan (
  id INT NOT NULL,
  tanggal DATE NOT NULL,
  total INT NOT NULL,
  PRIMARY KEY (id, tanggal)
)
PARTITION BY RANGE (YEAR(tanggal)) (
  PARTITION p2023 VALUES LESS THAN (2024),
  PARTITION p2024 VALUES LESS THAN (2025),
  PARTITION p2025 VALUES LESS THAN (2026),
  PARTITION pmax  VALUES LESS THAN MAXVALUE
);

INSERT INTO penjualan VALUES
(1,'2023-03-10',15000), (2,'2024-06-21',42000),
(3,'2025-01-15',27500), (4,'2026-08-05',60000);

-- 2. LIST: obat berdasarkan kategori
CREATE TABLE obat (
  id INT NOT NULL,
  nama VARCHAR(50),
  kategori VARCHAR(20) NOT NULL,
  PRIMARY KEY (id, kategori)
)
PARTITION BY LIST COLUMNS (kategori) (
  PARTITION p_bebas    VALUES IN ('Bebas'),
  PARTITION p_terbatas VALUES IN ('Bebas Terbatas'),
  PARTITION p_keras    VALUES IN ('Keras')
);

INSERT INTO obat VALUES
(1,'Paracetamol','Bebas'), (2,'CTM','Bebas Terbatas'),
(3,'Amoxicillin','Keras'), (4,'Antasida','Bebas');

-- 3. HASH: pelanggan dibagi ke 4 partisi
CREATE TABLE pelanggan (
  id INT NOT NULL PRIMARY KEY,
  nama VARCHAR(50)
)
PARTITION BY HASH (id) PARTITIONS 4;

INSERT INTO pelanggan VALUES
(1,'Andi'), (2,'Budi'), (3,'Citra'), (4,'Dewi'), (5,'Eka');

-- 4. KEY: supplier berdasarkan kode
CREATE TABLE supplier (
  kode VARCHAR(10) NOT NULL PRIMARY KEY,
  nama VARCHAR(50)
)
PARTITION BY KEY (kode) PARTITIONS 3;

INSERT INTO supplier VALUES
('SP001','Supplier A'), ('SP002','Supplier B'), ('SP003','Supplier C');

-- 5. Melihat isi partisi
SELECT * FROM db_apotek.penjualan PARTITION (p2024);
SELECT * FROM obat PARTITION (p_bebas);
SELECT * FROM pelanggan PARTITION (p1);
SELECT * FROM supplier;

-- 6. Informasi semua partisi (TABLE_ROWS berupa perkiraan)
SELECT TABLE_NAME, PARTITION_NAME, PARTITION_METHOD, TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'db_apotek'
ORDER BY TABLE_NAME, PARTITION_ORDINAL_POSITION;

-- 7. Partition pruning (MariaDB/XAMPP)
EXPLAIN PARTITIONS SELECT * FROM db_apotek.penjualan
WHERE tanggal BETWEEN '2024-01-01' AND '2024-12-31';

-- 8. Menambah partisi 2026 dengan memecah pmax
ALTER TABLE db_apotek.penjualan REORGANIZE PARTITION pmax INTO (
  PARTITION p2026 VALUES LESS THAN (2027),
  PARTITION pmax  VALUES LESS THAN MAXVALUE
);

-- 9. Menghapus partisi (datanya ikut terhapus)
ALTER TABLE db_apotek.penjualan DROP PARTITION p2023;
SELECT * FROM db_apotek.penjualan;
