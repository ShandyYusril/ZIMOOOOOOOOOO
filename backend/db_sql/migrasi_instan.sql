-- Fitur Instan (story makanan), pertemanan, dan obrolan.
-- Jalankan sekali di database yang sama dengan tabel users/makanan.

CREATE TABLE IF NOT EXISTS `pertemanan` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pengirim_id` int NOT NULL,
  `penerima_id` int NOT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'menunggu',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `pengirim_id` (`pengirim_id`),
  KEY `penerima_id` (`penerima_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `instan` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `foto` varchar(255) NOT NULL,
  `caption` varchar(200) NOT NULL DEFAULT '',
  `kalori` int NOT NULL DEFAULT '0',
  `protein` decimal(6,1) NOT NULL DEFAULT '0.0',
  `lemak` decimal(6,1) NOT NULL DEFAULT '0.0',
  `karbo` decimal(6,1) NOT NULL DEFAULT '0.0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `instan_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `instan_id` int NOT NULL,
  `nama` varchar(100) NOT NULL,
  `gram` int NOT NULL,
  `kalori` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `instan_id` (`instan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `instan_suka` (
  `id` int NOT NULL AUTO_INCREMENT,
  `instan_id` int NOT NULL,
  `user_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `instan_user` (`instan_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `instan_dilihat` (
  `id` int NOT NULL AUTO_INCREMENT,
  `instan_id` int NOT NULL,
  `user_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `instan_user` (`instan_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `pesan` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pengirim_id` int NOT NULL,
  `penerima_id` int NOT NULL,
  `instan_id` int DEFAULT NULL,
  `isi` varchar(500) NOT NULL,
  `dibaca` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `pengirim_id` (`pengirim_id`),
  KEY `penerima_id` (`penerima_id`),
  KEY `instan_id` (`instan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
