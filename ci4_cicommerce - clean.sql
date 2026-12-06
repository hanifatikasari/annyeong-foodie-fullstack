-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 06, 2026 at 07:03 AM
-- Server version: 8.4.3
-- PHP Version: 8.3.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ci4_cicommerce`
--

-- --------------------------------------------------------

--
-- Table structure for table `activity_logs`
--

CREATE TABLE `activity_logs` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` int UNSIGNED DEFAULT NULL COMMENT 'ID pengguna yang melakukan aktivitas (nullable jika guest/system)',
  `username` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Snapshot username pelaku saat aktivitas terjadi',
  `role` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Role pengguna saat melakukan aktivitas',
  `action` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'Jenis tindakan: create, update, delete, login, logout, dll',
  `module` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'Modul tempat aktivitas dilakukan',
  `description` text COLLATE utf8mb4_general_ci COMMENT 'Deskripsi aktivitas yang mudah dipahami',
  `old_values` json DEFAULT NULL COMMENT 'Data sebelum perubahan dalam format JSON',
  `new_values` json DEFAULT NULL COMMENT 'Data sesudah perubahan dalam format JSON',
  `reference_type` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Jenis entitas terkait, misal: product, order, bahan_baku',
  `reference_id` bigint UNSIGNED DEFAULT NULL COMMENT 'ID entitas terkait',
  `ip_address` varchar(45) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'IP address pengguna (mendukung IPv6)',
  `user_agent` text COLLATE utf8mb4_general_ci COMMENT 'Informasi browser/perangkat pengguna',
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `attributes`
--

CREATE TABLE `attributes` (
  `id` smallint UNSIGNED NOT NULL,
  `code` varchar(60) COLLATE utf8mb4_general_ci NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `type` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `validation` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `is_required` tinyint(1) NOT NULL DEFAULT '0',
  `is_unique` tinyint(1) NOT NULL DEFAULT '0',
  `is_filterable` tinyint(1) NOT NULL DEFAULT '0',
  `is_configurable` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `attribute_categories`
--

CREATE TABLE `attribute_categories` (
  `id` mediumint UNSIGNED NOT NULL,
  `attribute_id` smallint UNSIGNED NOT NULL,
  `category_id` mediumint UNSIGNED NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `attribute_options`
--

CREATE TABLE `attribute_options` (
  `id` smallint UNSIGNED NOT NULL,
  `attribute_id` smallint UNSIGNED NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `slug` varchar(60) COLLATE utf8mb4_general_ci NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` mediumint UNSIGNED NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `slug` varchar(60) COLLATE utf8mb4_general_ci NOT NULL,
  `parent_id` mediumint UNSIGNED DEFAULT NULL,
  `prefix` char(3) COLLATE utf8mb4_general_ci NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `slug`, `parent_id`, `prefix`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Bahan Baku', 'bahan-baku', NULL, 'BBK', '2026-04-19 03:53:33', '2026-04-19 03:53:33', NULL),
(2, 'Produk Jadi', 'produk-jadi', NULL, 'PRD', '2026-04-19 04:07:02', '2026-04-19 04:07:02', NULL),
(3, 'Bahan Baku Utama', 'bahan-baku-utama', 1, 'BBU', '2026-04-19 04:08:06', '2026-10-17 12:15:02', NULL),
(4, 'Bahan Baku Segar', 'bahan-baku-segar', 1, 'BBS', '2026-04-19 09:56:24', '2026-06-28 09:18:37', NULL),
(5, 'Paestry', 'paestry', 2, 'PST', '2026-04-19 18:48:37', '2026-10-13 20:03:10', NULL),
(7, 'Bahan Kemasan', 'bahan-kemasan', 1, 'BHK', '2026-04-27 18:57:07', '2026-10-17 12:16:03', NULL),
(8, 'Bolu', 'bolu', 2, 'BLU', '2026-05-10 15:39:05', '2026-10-13 20:05:31', NULL),
(9, 'mini bread', 'mini-bread', 2, 'MNB', '2026-06-21 18:08:54', '2026-10-13 20:06:19', NULL),
(13, 'Bahan Tambahan Pangan', 'bahan-tambahan-pangan', 1, 'BTP', '2026-06-22 09:30:02', '2026-06-22 09:30:02', NULL),
(14, 'manisan', 'manisan', 1, 'MNS', '2026-06-22 09:43:26', '2026-06-22 09:50:54', NULL),
(18, 'Bahan lemak/minyak', 'bahan-lemakminyak', 1, 'BLM', '2026-10-17 12:30:24', '2026-10-17 12:30:24', NULL),
(19, 'Kemasan', 'kemasan', 1, 'KMS', '2026-10-18 19:20:28', '2026-10-18 19:20:28', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `groups`
--

CREATE TABLE `groups` (
  `id` int UNSIGNED NOT NULL,
  `name` varchar(20) COLLATE utf8mb4_general_ci NOT NULL,
  `description` varchar(100) COLLATE utf8mb4_general_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `groups`
--

INSERT INTO `groups` (`id`, `name`, `description`) VALUES
(1, 'admin', 'Super Administrator (Full Access)'),
(2, 'pelanggan', 'User E-Business / Customer'),
(3, 'produksi', 'Manajemen Dapur & Pengolahan Bahan'),
(4, 'penjualan', 'Staf Kasir & Pelayanan Pelanggan'),
(5, 'gudang', 'Manajemen Stok & Inventaris'),
(6, 'pemilik', 'Owner / Monitoring Bisnis'),
(7, 'Kurir', 'Pengiriman Barang');

-- --------------------------------------------------------

--
-- Table structure for table `login_attempts`
--

CREATE TABLE `login_attempts` (
  `id` int UNSIGNED NOT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_general_ci NOT NULL,
  `login` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `time` int UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` bigint UNSIGNED NOT NULL,
  `version` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `class` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `group` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `namespace` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `time` int NOT NULL,
  `batch` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `version`, `class`, `group`, `namespace`, `time`, `batch`) VALUES
(1, '20181211100537', 'App\\Database\\Migrations\\Migration_Install_ion_auth_custom', 'default', 'App', 1776563310, 1),
(2, '2026-03-26-000003', 'App\\Database\\Migrations\\TAbsensi', 'default', 'App', 1776563310, 1),
(3, '2026-03-26-010106', 'App\\Database\\Migrations\\CreateCategoriesTable', 'default', 'App', 1776563310, 1),
(4, '2026-03-26-010141', 'App\\Database\\Migrations\\CreateAttributesTable', 'default', 'App', 1776563310, 1),
(5, '2026-03-26-010213', 'App\\Database\\Migrations\\CreateAttrributeOptionsTable', 'default', 'App', 1776563310, 1),
(6, '2026-03-26-010304', 'App\\Database\\Migrations\\MBahanBaku', 'default', 'App', 1776563310, 1),
(7, '2026-03-26-010305', 'App\\Database\\Migrations\\CreateProductsTable', 'default', 'App', 1776563310, 1),
(8, '2026-03-26-010306', 'App\\Database\\Migrations\\MRecipes', 'default', 'App', 1776563310, 1),
(9, '2026-03-26-010308', 'App\\Database\\Migrations\\TProduksi', 'default', 'App', 1776563310, 1),
(10, '2026-03-26-010309', 'App\\Database\\Migrations\\TProduksiDetail', 'default', 'App', 1776563310, 1),
(11, '2026-03-26-010326', 'App\\Database\\Migrations\\CreateProductCategoriesTable', 'default', 'App', 1776563310, 1),
(12, '2026-03-26-010340', 'App\\Database\\Migrations\\CreateProductInventoriesTable', 'default', 'App', 1776563310, 1),
(13, '2026-03-26-010351', 'App\\Database\\Migrations\\CreateProductAttributeValuesTable', 'default', 'App', 1776563310, 1),
(14, '2026-03-26-010403', 'App\\Database\\Migrations\\CreateProductImagesTable', 'default', 'App', 1776563310, 1),
(15, '2026-04-03-043806', 'App\\Database\\Migrations\\TPenjualan', 'default', 'App', 1776563310, 1),
(16, '2026-04-03-043817', 'App\\Database\\Migrations\\TPenjualanDetail', 'default', 'App', 1776563310, 1),
(17, '2026-04-03-083330', 'App\\Database\\Migrations\\TStokMasuk', 'default', 'App', 1776563310, 1),
(18, '2026-05-05-034623', 'App\\Database\\Migrations\\CreateAttributeCategoriesTable', 'default', 'App', 1777963662, 2),
(19, '2026-05-12-122410', 'App\\Database\\Migrations\\AddEcommerceFieldsToTPenjualan', 'default', 'App', 1778602170, 3),
(20, '2026-05-12-123139', 'App\\Database\\Migrations\\AddCustomerProfileFieldsToUsers', 'default', 'App', 1778602170, 3),
(21, '2026-05-12-165544', 'App\\Database\\Migrations\\CreateProductReviews', 'default', 'App', 1778605086, 4),
(23, '2026-06-07-034024', 'App\\Database\\Migrations\\AddMidtransToTPenjualan', 'default', 'App', 1780810398, 5),
(24, '2026-06-08-071244', 'App\\Database\\Migrations\\CreateSettingsTable', 'default', 'App', 1780968151, 6),
(25, '2026-06-28-010511', 'App\\Database\\Migrations\\MShippingArea', 'default', 'App', 1782614066, 7),
(26, '2026-06-28-010643', 'App\\Database\\Migrations\\AlterTPenjualanDelivery', 'default', 'App', 1782614066, 7),
(27, '2026-07-11-172558', 'App\\Database\\Migrations\\CreateNotificationsTable', 'default', 'App', 1783790796, 8),
(28, '2026-10-14-102023', 'App\\Database\\Migrations\\AddShippingAreaAndGmapsToUsers', 'default', 'App', 1791973983, 9),
(29, '2026-10-28-042500', 'App\\Database\\Migrations\\AddModerationToProductReviews', 'default', 'App', 1793162174, 10),
(30, '2026-10-31-113047', 'App\\Database\\Migrations\\CreateUserCartItemsTable', 'default', 'App', 1793447335, 11),
(31, '2026-11-01-071416', 'App\\Database\\Migrations\\AddGoogleIdToUsers', 'default', 'App', 1793518561, 12),
(32, '2026-11-04-013706', 'App\\Database\\Migrations\\AddCoordinatesToUsers', 'default', 'App', 1793757919, 13),
(33, '2026-11-04-013818', 'App\\Database\\Migrations\\AddDeliverySnapshotToTPenjualan', 'default', 'App', 1793757919, 13),
(34, '2026-11-11-202948', 'App\\Database\\Migrations\\CreatePromoTable', 'default', 'App', 1794429623, 14),
(35, '2026-11-19-030000', 'App\\Database\\Migrations\\CreateActivityLogsTable', 'default', 'App', 1795032664, 15),
(36, '2026-12-03-000001', 'App\\Database\\Migrations\\AddSmartDeliverySettingsAndSnapshot', 'default', 'App', 1796361306, 16),
(37, '2026-12-04-000001', 'App\\Database\\Migrations\\AddCoordinatesToUsers', 'default', 'App', 1796361306, 16);

-- --------------------------------------------------------

--
-- Table structure for table `m_bahan_baku`
--

CREATE TABLE `m_bahan_baku` (
  `id` mediumint UNSIGNED NOT NULL,
  `kode_bahan` char(7) COLLATE utf8mb4_general_ci NOT NULL,
  `category_id` mediumint UNSIGNED DEFAULT NULL,
  `nama_bahan` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `satuan` varchar(5) COLLATE utf8mb4_general_ci NOT NULL,
  `harga_beli_satuan` mediumint NOT NULL DEFAULT '0',
  `stok_sekarang` decimal(8,2) NOT NULL DEFAULT '0.00',
  `stok_minimal` decimal(6,2) NOT NULL DEFAULT '0.00',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `m_bahan_baku`
--

INSERT INTO `m_bahan_baku` (`id`, `kode_bahan`, `category_id`, `nama_bahan`, `satuan`, `harga_beli_satuan`, `stok_sekarang`, `stok_minimal`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'TPG-001', 3, 'Tepung Terigu', 'gr', 15, 1955.00, 1000.00, '2026-04-19 08:26:36', '2026-10-17 12:00:26', NULL),
(2, 'TPG-002', 3, 'Tepung Tapioka', 'gr', 10, 2320.00, 1000.00, '2026-04-19 09:50:54', '2026-07-10 16:42:39', NULL),
(3, 'AYM-001', 4, 'Daging Ayam', 'gr', 70, 300.00, 2000.00, '2026-04-19 09:59:52', '2026-10-17 12:10:35', NULL),
(4, 'KDM-001', 8, 'Kulit Dimsum', 'pcs', 200, 42.00, 30.00, '2026-05-10 15:42:41', '2026-07-11 23:06:40', NULL),
(5, 'TPG-003', 3, 'Tepung Panir', 'gr', 13, 40.00, 20.00, '2026-06-22 09:23:41', '2026-06-22 09:23:41', NULL),
(7, 'MNS-001', 14, 'coklat batangan', 'gr', 50, 2000.00, 1000.00, '2026-06-22 09:54:18', '2026-06-22 09:54:18', NULL),
(8, 'MNS-002', 14, 'Keju batangan', 'gr', 156, 800.00, 480.00, '2026-06-27 06:40:54', '2026-06-27 06:45:23', NULL),
(9, 'MNS-003', 14, 'matcha batangan', 'gr', 150, 850.00, 340.00, '2026-06-27 06:49:38', '2026-10-17 12:21:41', '2026-10-17 12:21:41'),
(10, 'BTP-001', 13, 'pewarna makanan', 'ml', 200, 75.00, 30.00, '2026-06-28 03:59:05', '2026-06-28 03:59:05', NULL),
(11, 'TPG-004', 3, 'tepung ketan', 'gr', 18, 2000.00, 1000.00, '2026-06-28 09:21:58', '2026-06-28 09:48:34', NULL),
(12, 'TPG-005', 3, 'tepung maizena', 'gr', 20, 2000.00, 1000.00, '2026-06-28 09:22:46', '2026-06-28 09:22:46', NULL),
(13, 'BTP-002', 13, 'gula pasir', 'gr', 19, 3000.00, 500.00, '2026-06-28 09:23:33', '2026-11-19 04:09:41', NULL),
(14, 'BBS-002', 4, 'susu uht full cream', 'ml', 1, 6480.00, 2700.00, '2026-06-28 09:26:05', '2026-06-28 09:48:00', NULL),
(15, 'BBS-003', 4, 'buah stroberi', 'pcs', 2500, 30.00, 10.00, '2026-06-28 09:27:07', '2026-10-17 12:21:30', '2026-10-17 12:21:30'),
(16, 'MNS-004', 14, 'whip cream bubuk', 'gr', 120, 1800.00, 750.00, '2026-06-28 09:29:51', '2026-06-28 09:45:53', NULL),
(17, 'BBS-004', 4, 'Daging Ayam', 'gr', 43, 2000.00, 500.00, '2026-07-05 16:50:56', '2026-07-05 16:50:56', NULL),
(19, 'BTP-003', 13, 'garam', 'gr', 12, 500.00, 50.00, '2026-10-13 20:24:45', '2026-10-17 12:21:09', NULL),
(20, 'BBU-006', 3, 'Susu Bubuk', 'gr', 32, 1000.00, 200.00, '2026-10-17 12:19:34', '2026-10-17 12:19:34', NULL),
(21, 'BTP-004', 13, 'Vanila', 'gr', 40, 1000.00, 500.00, '2026-10-17 12:23:44', '2026-10-17 12:23:44', NULL),
(22, 'BBS-005', 4, 'Telur', 'pcs', 1375, 52.00, 16.00, '2026-10-17 12:27:18', '2026-10-17 12:27:18', NULL),
(23, 'BLM-001', 18, 'Margarin', 'gr', 30, 1000.00, 200.00, '2026-10-17 12:31:17', '2026-10-17 12:31:17', NULL),
(24, 'KMS-001', 19, 'plastik 10x10', 'pcs', 40, 400.00, 100.00, '2026-10-18 19:23:15', '2026-10-18 19:23:15', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `m_promo`
--

CREATE TABLE `m_promo` (
  `id` int UNSIGNED NOT NULL,
  `nama_promo` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `kode_promo` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `tipe_promo` enum('automatic','voucher') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'automatic',
  `jenis_diskon` enum('fixed','percentage') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'fixed',
  `nilai_diskon` int UNSIGNED NOT NULL DEFAULT '0',
  `min_subtotal` int UNSIGNED NOT NULL DEFAULT '0',
  `max_diskon` int UNSIGNED DEFAULT NULL,
  `starts_at` datetime DEFAULT NULL,
  `ends_at` datetime DEFAULT NULL,
  `usage_limit` int UNSIGNED DEFAULT NULL,
  `usage_count` int UNSIGNED NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `m_promo`
--

INSERT INTO `m_promo` (`id`, `nama_promo`, `kode_promo`, `tipe_promo`, `jenis_diskon`, `nilai_diskon`, `min_subtotal`, `max_diskon`, `starts_at`, `ends_at`, `usage_limit`, `usage_count`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Hemat 20 Ribu', NULL, 'automatic', 'fixed', 1000, 20000, NULL, NULL, NULL, NULL, 0, 1, '2026-11-12 03:40:22', '2026-11-12 03:40:22'),
(2, 'Hemat 40 Ribu', NULL, 'automatic', 'fixed', 2500, 40000, NULL, NULL, NULL, NULL, 0, 1, '2026-11-12 03:40:22', '2026-11-12 03:40:22'),
(3, 'Hemat 60 Ribu', NULL, 'automatic', 'fixed', 4000, 60000, NULL, NULL, NULL, NULL, 0, 1, '2026-11-12 03:40:22', '2026-11-12 03:40:22'),
(4, 'Hemat 100 Ribu', NULL, 'automatic', 'fixed', 7000, 100000, NULL, NULL, NULL, NULL, 0, 1, '2026-11-12 03:40:22', '2026-11-12 03:40:22'),
(5, 'hemat 10 ribu', NULL, 'automatic', 'fixed', 500, 10000, NULL, '2026-11-19 05:38:00', '2026-11-21 05:38:00', NULL, 2, 1, '2026-11-12 05:12:12', '2026-11-19 05:41:37');

-- --------------------------------------------------------

--
-- Table structure for table `m_recipes`
--

CREATE TABLE `m_recipes` (
  `id` mediumint UNSIGNED NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `bahan_baku_id` mediumint UNSIGNED NOT NULL,
  `jumlah_kebutuhan` decimal(6,3) NOT NULL,
  `keterangan` varchar(150) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `m_recipes`
--

INSERT INTO `m_recipes` (`id`, `product_id`, `bahan_baku_id`, `jumlah_kebutuhan`, `keterangan`, `created_at`, `updated_at`, `deleted_at`) VALUES
(27, 68, 1, 9.090, '', '2026-10-13 20:13:09', '2026-10-17 12:04:17', NULL),
(30, 68, 19, 0.182, 'garam untuk kulit+vla', '2026-10-13 20:25:03', '2026-10-17 12:41:00', NULL),
(33, 68, 13, 5.640, 'untuk kulit: 0,182 gr, untuk vla: 0,091 gr', '2026-10-13 20:26:30', '2026-10-17 12:35:48', NULL),
(34, 68, 20, 0.909, '', '2026-10-17 12:28:34', '2026-10-17 12:28:34', NULL),
(35, 68, 23, 10.000, 'untuk kulit', '2026-10-17 12:32:38', '2026-10-17 12:36:24', NULL),
(36, 68, 22, 0.200, '', '2026-10-17 12:37:47', '2026-10-17 12:40:06', NULL),
(37, 68, 21, 0.070, '', '2026-10-17 12:41:59', '2026-10-17 12:41:59', NULL),
(38, 68, 24, 1.000, 'plastik kemasan', '2026-10-18 19:23:40', '2026-10-18 19:23:40', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `m_shipping_area`
--

CREATE TABLE `m_shipping_area` (
  `id` smallint UNSIGNED NOT NULL,
  `area_name` varchar(30) COLLATE utf8mb4_general_ci NOT NULL,
  `ongkir` smallint UNSIGNED NOT NULL DEFAULT '0',
  `estimasi` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `m_shipping_area`
--

INSERT INTO `m_shipping_area` (`id`, `area_name`, `ongkir`, `estimasi`, `is_active`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Surjo', 5000, '10-15 menit', 1, '2026-06-28 06:39:22', '2026-06-28 06:39:22', NULL),
(2, 'Reban', 20000, '90-100 menit', 1, '2026-06-28 06:42:02', '2026-06-28 06:47:36', NULL),
(3, 'limpung', 15000, '17-20 menit', 1, '2026-06-28 06:43:06', '2026-06-28 06:47:23', NULL),
(4, 'Bawang', 1000, '5-10 menit', 1, '2026-06-29 00:28:51', '2026-06-29 00:28:51', NULL),
(5, 'Pekalongan', 20000, 'PO', 0, '2026-10-14 15:24:13', '2026-10-14 15:24:13', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` int UNSIGNED NOT NULL,
  `user_id` int UNSIGNED NOT NULL,
  `type` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `reference_id` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `title` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `message` text COLLATE utf8mb4_general_ci NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` mediumint UNSIGNED NOT NULL,
  `parent_id` mediumint UNSIGNED DEFAULT NULL,
  `user_id` int UNSIGNED DEFAULT NULL,
  `published_at` datetime DEFAULT NULL,
  `sku` char(8) COLLATE utf8mb4_general_ci NOT NULL,
  `type` enum('simple','configurable') COLLATE utf8mb4_general_ci DEFAULT NULL,
  `name` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `slug` varchar(120) COLLATE utf8mb4_general_ci NOT NULL,
  `price` mediumint UNSIGNED NOT NULL,
  `hpp_total` mediumint NOT NULL DEFAULT '0',
  `weight` decimal(5,2) DEFAULT NULL,
  `length` decimal(5,2) DEFAULT NULL,
  `width` decimal(5,2) DEFAULT NULL,
  `height` decimal(5,2) DEFAULT NULL,
  `short_description` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_general_ci,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `parent_id`, `user_id`, `published_at`, `sku`, `type`, `name`, `slug`, `price`, `hpp_total`, `weight`, `length`, `width`, `height`, `short_description`, `description`, `created_at`, `updated_at`, `deleted_at`) VALUES
(68, NULL, 2, '2026-11-05 09:59:49', 'PST-0001', 'simple', 'Kue Soes', 'kue-soes', 2000, 893, 0.00, 0.00, 0.00, 0.00, 'Kue Soes original dengan isian vla vanilla', 'salah satu menu paestry legendaris kami, kue soes yang lembut di dalam dan kering diluar.', '2026-10-13 20:10:28', '2026-11-05 09:59:49', NULL),
(69, NULL, 2, '2026-10-18 02:27:17', 'MNB-0001', 'configurable', 'Soft Bun', 'soft-bun', 0, 0, 0.00, 0.00, 0.00, 0.00, 'varian roti-roti mini yang lembut dan ekonomis', '1. Roti isi ayam suir = soft bun dengan isian ayam suir gurih di dalamnya\r\n2. Roti isi pisang coklat = isian pisang manis dan coklat di dalamnya\r\n3. Roti selai blueberry, coklat, strawberry = soft bun dengan toping selai di atasnya\r\n4. Roti Mocca = toping selai mocca di atasnya\r\n5. Roti toping meises = coklat glaze+meises\r\n6. Roti abon =roti topping abon dan cream\r\n7. mini pizza = topping sosis, saus dan keju\r\n8. Roti Isi Kacang Ijo = isian kacang ijo', '2026-10-18 00:48:35', '2026-10-18 02:27:17', NULL),
(70, 69, 2, '2026-10-18 02:27:17', 'MNB-0002', 'simple', 'Roti Isi Pisang', 'roti-isi-pisang', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-18 00:49:17', '2026-10-18 02:27:17', NULL),
(71, 69, 2, '2026-10-18 02:27:17', 'MNB-0003', 'simple', 'Roti Isi Ayam suir', 'roti-isi-ayam-suir', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-18 00:49:39', '2026-10-18 02:27:17', NULL),
(72, 69, 2, '2026-10-18 02:27:17', 'MNB-0004', 'simple', 'Roti Selai Blueberry', 'roti-selai-blueberry', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-18 00:49:58', '2026-10-18 02:27:17', NULL),
(73, 69, 2, '2026-11-05 08:54:21', 'MNB-0005', 'simple', 'Roti Selai Coklat', 'roti-selai-coklat', 2500, 0, 0.00, 0.00, 0.00, 0.00, '', '', '2026-10-18 00:50:09', '2026-11-05 08:54:21', NULL),
(74, 69, 2, '2026-10-18 02:27:17', 'MNB-0006', 'simple', 'Roti Selai Strawberry', 'roti-selai-strawberry', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-18 00:50:21', '2026-10-18 02:27:17', NULL),
(75, 69, 2, '2026-10-18 02:27:17', 'MNB-0007', 'simple', 'Roti Isi Kacang Ijo', 'roti-isi-kacang-ijo', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-18 00:50:43', '2026-10-18 02:27:17', NULL),
(76, 69, 2, '2026-11-19 04:02:03', 'MNB-0008', 'simple', 'Pizza Mini', 'pizza-mini', 2000, 0, 0.00, 0.00, 0.00, 0.00, '', '', '2026-10-18 00:50:59', '2026-11-19 04:02:03', NULL),
(77, 69, 2, '2026-10-18 02:27:17', 'MNB-0009', 'simple', 'Roti Mocca', 'roti-mocca', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-18 00:51:16', '2026-10-18 02:27:17', NULL),
(78, 69, 2, '2026-10-18 02:27:17', 'MNB-0010', 'simple', 'Roti Topping Meises', 'roti-topping-meises', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-18 00:51:33', '2026-10-18 02:27:17', NULL),
(80, NULL, 2, '2026-11-14 10:43:02', 'GEN-0000', 'configurable', 'bolu', 'bolu', 0, 0, 0.00, 0.00, 0.00, 0.00, 'bolu series', 'varian:\r\n1. Bolu Maizena\r\n2. Proll Tape\r\n3. Lapis Surabaya\r\n4. Bolu pandan toping keju\r\n- loyang ukuran 22x22 cm\r\n- varian mini all Rp.2000', '2026-11-14 10:02:50', '2026-11-14 10:43:03', NULL),
(81, 80, 2, '2026-11-14 10:43:02', 'BLU-0001', 'simple', 'Bolu Maizena loyang', 'bolu-maizena', 40000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:39:15', '2026-11-14 10:43:03', NULL),
(82, 80, 2, '2026-11-14 10:43:02', 'BLU-0002', 'simple', 'Bolu Maizena mini', 'bolu-maizena-mini', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:39:33', '2026-11-14 10:43:03', NULL),
(83, 80, 2, '2026-11-14 10:43:02', 'BLU-0003', 'simple', 'Proll Tape loyang', 'proll-tape', 50000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:40:11', '2026-11-14 10:43:03', NULL),
(84, 80, 2, '2026-11-14 10:43:02', 'BLU-0004', 'simple', 'Proll Tape mini', 'proll-tape-mini', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:40:32', '2026-11-14 10:43:03', NULL),
(85, 80, 2, '2026-11-14 10:43:02', 'BLU-0005', 'simple', 'Lapis Surabaya loyang', 'lapis-surabaya', 75000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:40:55', '2026-11-14 10:43:03', NULL),
(86, 80, 2, '2026-11-14 10:43:02', 'BLU-0006', 'simple', 'Lapis Surabaya mini', 'lapis-surabaya-mini', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:41:12', '2026-11-14 10:43:03', NULL),
(87, 80, 2, '2026-11-14 10:43:02', 'BLU-0007', 'simple', 'Bolu pandan loyang', 'bolu-pandan', 40000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:41:35', '2026-11-14 10:43:03', NULL),
(88, 80, 2, '2026-11-14 10:43:02', 'BLU-0008', 'simple', 'Bolu pandan mini', 'bolu-pandan-mini', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:42:06', '2026-11-14 10:43:03', NULL),
(89, 80, 2, NULL, 'BLU-0009', 'simple', 'bolu pisang loyang', 'bolu-pisang-loyang', 45000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:57:44', '2026-11-14 10:57:44', NULL),
(90, 80, 2, NULL, 'BLU-0010', 'simple', 'bolu pisang mini', 'bolu-pisang-mini', 2000, 0, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-14 10:58:11', '2026-11-14 10:58:11', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `product_attribute_values`
--

CREATE TABLE `product_attribute_values` (
  `id` int UNSIGNED NOT NULL,
  `parent_product_id` mediumint UNSIGNED DEFAULT NULL,
  `product_id` mediumint UNSIGNED DEFAULT NULL,
  `attribute_id` smallint UNSIGNED DEFAULT NULL,
  `attribute_option_id` smallint UNSIGNED DEFAULT NULL,
  `text_value` text COLLATE utf8mb4_general_ci,
  `boolean_value` tinyint(1) DEFAULT NULL,
  `integer_value` mediumint UNSIGNED DEFAULT NULL,
  `float_value` decimal(6,3) DEFAULT NULL,
  `datetime_value` datetime DEFAULT NULL,
  `date_value` date DEFAULT NULL,
  `json_value` text COLLATE utf8mb4_general_ci,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `product_categories`
--

CREATE TABLE `product_categories` (
  `id` int UNSIGNED NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `category_id` mediumint UNSIGNED NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `product_categories`
--

INSERT INTO `product_categories` (`id`, `product_id`, `category_id`, `created_at`, `updated_at`, `deleted_at`) VALUES
(135, 69, 9, NULL, NULL, NULL),
(136, 70, 9, NULL, NULL, NULL),
(137, 71, 9, NULL, NULL, NULL),
(138, 72, 9, NULL, NULL, NULL),
(140, 74, 9, NULL, NULL, NULL),
(141, 75, 9, NULL, NULL, NULL),
(143, 77, 9, NULL, NULL, NULL),
(144, 78, 9, NULL, NULL, NULL),
(152, 73, 9, NULL, NULL, NULL),
(157, 68, 5, NULL, NULL, NULL),
(161, 81, 8, NULL, NULL, NULL),
(162, 82, 8, NULL, NULL, NULL),
(163, 83, 8, NULL, NULL, NULL),
(164, 84, 8, NULL, NULL, NULL),
(165, 85, 8, NULL, NULL, NULL),
(166, 86, 8, NULL, NULL, NULL),
(167, 87, 8, NULL, NULL, NULL),
(168, 88, 8, NULL, NULL, NULL),
(169, 80, 8, NULL, NULL, NULL),
(170, 89, 8, NULL, NULL, NULL),
(171, 90, 8, NULL, NULL, NULL),
(174, 76, 9, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `product_images`
--

CREATE TABLE `product_images` (
  `id` int UNSIGNED NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `original` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `large` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `medium` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `small` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `product_images`
--

INSERT INTO `product_images` (`id`, `product_id`, `original`, `large`, `medium`, `small`, `created_at`, `updated_at`) VALUES
(16, 68, 'uploads/products/1791899066_b8ff426be47f86a9ee0e.png', 'uploads/products/1791899066_b8ff426be47f86a9ee0e_large.png', 'uploads/products/1791899066_b8ff426be47f86a9ee0e_medium.png', 'uploads/products/1791899066_b8ff426be47f86a9ee0e_small.png', '2026-10-13 20:44:29', '2026-10-13 20:44:29'),
(23, 69, 'uploads/products/1792265363_afbb33596bf9cb18adb5.png', 'uploads/products/1792265363_afbb33596bf9cb18adb5_large.png', 'uploads/products/1792265363_afbb33596bf9cb18adb5_medium.png', 'uploads/products/1792265363_afbb33596bf9cb18adb5_small.png', '2026-10-18 02:29:24', '2026-10-18 02:29:24'),
(24, 70, 'uploads/products/1793494284_0d728d7089e886722886.jpg', 'uploads/products/1793494284_0d728d7089e886722886_large.jpg', 'uploads/products/1793494284_0d728d7089e886722886_medium.jpg', 'uploads/products/1793494284_0d728d7089e886722886_small.jpg', '2026-11-01 07:51:26', '2026-11-01 07:51:26'),
(25, 71, 'uploads/products/1793494476_8533c23bbcaa6577f646.png', 'uploads/products/1793494476_8533c23bbcaa6577f646_large.png', 'uploads/products/1793494476_8533c23bbcaa6577f646_medium.png', 'uploads/products/1793494476_8533c23bbcaa6577f646_small.png', '2026-11-01 07:54:39', '2026-11-01 07:54:39'),
(26, 72, 'uploads/products/1793494534_b2cdd8da6b4cd9f806b5.png', 'uploads/products/1793494534_b2cdd8da6b4cd9f806b5_large.png', 'uploads/products/1793494534_b2cdd8da6b4cd9f806b5_medium.png', 'uploads/products/1793494534_b2cdd8da6b4cd9f806b5_small.png', '2026-11-01 07:55:36', '2026-11-01 07:55:36'),
(27, 73, 'uploads/products/1793494581_23cdcf4afdc02e58b5e0.png', 'uploads/products/1793494581_23cdcf4afdc02e58b5e0_large.png', 'uploads/products/1793494581_23cdcf4afdc02e58b5e0_medium.png', 'uploads/products/1793494581_23cdcf4afdc02e58b5e0_small.png', '2026-11-01 07:56:23', '2026-11-01 07:56:23'),
(28, 74, 'uploads/products/1793494642_520760119004abab1a69.jpg', 'uploads/products/1793494642_520760119004abab1a69_large.jpg', 'uploads/products/1793494642_520760119004abab1a69_medium.jpg', 'uploads/products/1793494642_520760119004abab1a69_small.jpg', '2026-11-01 07:57:25', '2026-11-01 07:57:25'),
(29, 76, 'uploads/products/1793494738_28f5c9d44f318163eaff.jpg', 'uploads/products/1793494738_28f5c9d44f318163eaff_large.jpg', 'uploads/products/1793494738_28f5c9d44f318163eaff_medium.jpg', 'uploads/products/1793494738_28f5c9d44f318163eaff_small.jpg', '2026-11-01 07:59:01', '2026-11-01 07:59:01'),
(31, 78, 'uploads/products/1793494807_f73b5434247d240119e3.jpg', 'uploads/products/1793494807_f73b5434247d240119e3_large.jpg', 'uploads/products/1793494807_f73b5434247d240119e3_medium.jpg', 'uploads/products/1793494807_f73b5434247d240119e3_small.jpg', '2026-11-01 08:00:10', '2026-11-01 08:00:10'),
(32, 77, 'uploads/products/1793758353_c50d8edaafd98fbe3640.jpg', 'uploads/products/1793758353_c50d8edaafd98fbe3640_large.jpg', 'uploads/products/1793758353_c50d8edaafd98fbe3640_medium.jpg', 'uploads/products/1793758353_c50d8edaafd98fbe3640_small.jpg', '2026-11-04 09:12:36', '2026-11-04 09:12:36'),
(33, 80, 'uploads/products/1794627238_6d7df8678b9356e88fe9.png', 'uploads/products/1794627238_6d7df8678b9356e88fe9_large.png', 'uploads/products/1794627238_6d7df8678b9356e88fe9_medium.png', 'uploads/products/1794627238_6d7df8678b9356e88fe9_small.png', '2026-11-14 10:33:59', '2026-11-14 10:33:59'),
(34, 82, 'uploads/products/1794628492_8431c7a7d1c405385d74.png', 'uploads/products/1794628492_8431c7a7d1c405385d74_large.png', 'uploads/products/1794628492_8431c7a7d1c405385d74_medium.png', 'uploads/products/1794628492_8431c7a7d1c405385d74_small.png', '2026-11-14 10:54:54', '2026-11-14 10:54:54'),
(35, 83, 'uploads/products/1794628539_530c5cdfcdeaee8a812f.png', 'uploads/products/1794628539_530c5cdfcdeaee8a812f_large.png', 'uploads/products/1794628539_530c5cdfcdeaee8a812f_medium.png', 'uploads/products/1794628539_530c5cdfcdeaee8a812f_small.png', '2026-11-14 10:55:40', '2026-11-14 10:55:40'),
(36, 85, 'uploads/products/1794628577_36cc767c96a0779999cf.png', 'uploads/products/1794628577_36cc767c96a0779999cf_large.png', 'uploads/products/1794628577_36cc767c96a0779999cf_medium.png', 'uploads/products/1794628577_36cc767c96a0779999cf_small.png', '2026-11-14 10:56:17', '2026-11-14 10:56:17'),
(37, 87, 'uploads/products/1794628616_83143158c548c44c1490.png', 'uploads/products/1794628616_83143158c548c44c1490_large.png', 'uploads/products/1794628616_83143158c548c44c1490_medium.png', 'uploads/products/1794628616_83143158c548c44c1490_small.png', '2026-11-14 10:56:56', '2026-11-14 10:56:56'),
(38, 89, 'uploads/products/1794628726_68f6cbc0ca33e3dbb39b.png', 'uploads/products/1794628726_68f6cbc0ca33e3dbb39b_large.png', 'uploads/products/1794628726_68f6cbc0ca33e3dbb39b_medium.png', 'uploads/products/1794628726_68f6cbc0ca33e3dbb39b_small.png', '2026-11-14 10:58:46', '2026-11-14 10:58:46'),
(39, 90, 'uploads/products/1794628757_4cae97173fd7d1630a6a.png', 'uploads/products/1794628757_4cae97173fd7d1630a6a_large.png', 'uploads/products/1794628757_4cae97173fd7d1630a6a_medium.png', 'uploads/products/1794628757_4cae97173fd7d1630a6a_small.png', '2026-11-14 10:59:18', '2026-11-14 10:59:18');

-- --------------------------------------------------------

--
-- Table structure for table `product_inventories`
--

CREATE TABLE `product_inventories` (
  `id` mediumint UNSIGNED NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `qty` mediumint UNSIGNED NOT NULL,
  `low_stock_threshold` smallint UNSIGNED NOT NULL DEFAULT '10',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `product_inventories`
--

INSERT INTO `product_inventories` (`id`, `product_id`, `qty`, `low_stock_threshold`, `created_at`, `updated_at`) VALUES
(136, 70, 12, 10, '2026-10-18 00:49:17', '2026-10-18 02:27:17'),
(137, 71, 11, 10, '2026-10-18 00:49:39', '2026-10-18 02:27:17'),
(138, 72, 11, 10, '2026-10-18 00:49:58', '2026-11-01 00:10:35'),
(140, 74, 11, 10, '2026-10-18 00:50:21', '2026-10-18 02:27:17'),
(141, 75, 11, 10, '2026-10-18 00:50:43', '2026-10-31 23:39:06'),
(143, 77, 11, 10, '2026-10-18 00:51:16', '2026-10-18 02:27:17'),
(144, 78, 11, 10, '2026-10-18 00:51:33', '2026-10-18 02:27:17'),
(153, 73, 10, 10, NULL, NULL),
(158, 68, 8, 10, NULL, NULL),
(160, 81, 2, 10, '2026-11-14 10:39:15', '2026-11-14 10:43:03'),
(161, 82, 12, 10, '2026-11-14 10:39:33', '2026-11-14 10:43:03'),
(162, 83, 2, 10, '2026-11-14 10:40:11', '2026-11-14 10:43:03'),
(163, 84, 12, 10, '2026-11-14 10:40:32', '2026-11-14 10:43:03'),
(164, 85, 2, 10, '2026-11-14 10:40:55', '2026-11-14 10:43:03'),
(165, 86, 10, 10, '2026-11-14 10:41:12', '2026-11-14 10:43:03'),
(166, 87, 2, 10, '2026-11-14 10:41:35', '2026-11-14 10:43:03'),
(167, 88, 12, 10, '2026-11-14 10:42:06', '2026-11-14 10:43:03'),
(168, 89, 2, 10, '2026-11-14 10:57:44', '2026-11-14 10:57:44'),
(169, 90, 12, 10, '2026-11-14 10:58:11', '2026-11-14 10:58:11'),
(172, 76, 10, 10, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `product_reviews`
--

CREATE TABLE `product_reviews` (
  `id` int UNSIGNED NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `user_id` int UNSIGNED NOT NULL,
  `rating` tinyint UNSIGNED NOT NULL DEFAULT '5',
  `ulasan` text COLLATE utf8mb4_general_ci,
  `is_visible` tinyint UNSIGNED DEFAULT '1',
  `penjualan_detail_id` int UNSIGNED DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `settings`
--

CREATE TABLE `settings` (
  `id` smallint UNSIGNED NOT NULL,
  `setting_key` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `setting_value` text COLLATE utf8mb4_general_ci,
  `setting_group` varchar(50) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'general',
  `label` varchar(150) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `settings`
--

INSERT INTO `settings` (`id`, `setting_key`, `setting_value`, `setting_group`, `label`, `created_at`, `updated_at`) VALUES
(1, 'payment_midtrans_enabled', '0', 'payment', 'Aktifkan Pembayaran Midtrans', NULL, '2026-11-05 04:57:06'),
(2, 'payment_transfer_enabled', '1', 'payment', 'Aktifkan Transfer Bank Manual', NULL, '2026-11-05 04:57:06'),
(3, 'payment_qris_enabled', '1', 'payment', 'Aktifkan QRIS Manual (Upload Bukti)', NULL, '2026-11-05 04:57:06'),
(4, 'manual_bank_name', 'BRI', 'payment', 'Nama Bank Transfer', NULL, NULL),
(5, 'manual_account_number', '582001055057532', 'payment', 'Nomor Rekening', NULL, NULL),
(6, 'manual_account_name', 'hanifatikasari', 'payment', 'Nama Pemilik Rekening', NULL, NULL),
(7, 'payment_cash_enabled', '1', 'general', NULL, '2026-06-26 02:28:11', '2026-11-05 04:57:06'),
(8, 'handling_fee', '500', 'general', NULL, '2026-06-28 10:52:16', '2026-11-05 04:53:10'),
(9, 'delivery_origin_latitude', '-7.099659665102086', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(10, 'delivery_origin_longitude', '109.91718791939815', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(11, 'delivery_fuel_efficiency', '41', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(12, 'delivery_fuel_price', '10000', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(13, 'delivery_free_radius_km', '1', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(14, 'delivery_max_radius_km', '18', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(15, 'delivery_long_distance_km', '6', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(16, 'delivery_minimum_order', '30000', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(17, 'delivery_maintenance_per_km', '100', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(18, 'delivery_rounding', '500', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44'),
(19, 'delivery_geoapify_api_key', 'aad87e87173a4b7399cb37aceddce66b', 'general', NULL, '2026-12-04 12:04:44', '2026-12-04 12:04:44');

-- --------------------------------------------------------

--
-- Table structure for table `t_absensi`
--

CREATE TABLE `t_absensi` (
  `id` int UNSIGNED NOT NULL,
  `user_id` int UNSIGNED NOT NULL,
  `jam_masuk` datetime DEFAULT NULL,
  `status_masuk` enum('Tepat Waktu','Terlambat') COLLATE utf8mb4_general_ci DEFAULT NULL,
  `jam_keluar` datetime DEFAULT NULL,
  `status_keluar` enum('Normal','Pulang Cepat') COLLATE utf8mb4_general_ci DEFAULT NULL,
  `total_jam` decimal(4,2) DEFAULT NULL,
  `keterangan` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `t_penjualan`
--

CREATE TABLE `t_penjualan` (
  `id` int UNSIGNED NOT NULL,
  `invoice_no` char(16) COLLATE utf8mb4_general_ci NOT NULL,
  `midtrans_order_id` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `subtotal_produk` int DEFAULT NULL,
  `diskon` mediumint NOT NULL DEFAULT '0',
  `promo_id` int UNSIGNED DEFAULT NULL,
  `kode_promo` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `grand_total` int DEFAULT NULL,
  `pembayaran` enum('Cash','QRIS','Transfer','Midtrans') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'Cash',
  `uang_diterima` int UNSIGNED NOT NULL DEFAULT '0',
  `kasir_id` int UNSIGNED NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `customer_id` int UNSIGNED DEFAULT NULL,
  `order_status` enum('pending','processing','shipped','completed','cancelled') COLLATE utf8mb4_general_ci DEFAULT 'pending',
  `payment_status` enum('unpaid','pending_verification','paid','rejected','expired','cancelled') COLLATE utf8mb4_general_ci DEFAULT 'unpaid',
  `payment_proof` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `snap_token` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `midtrans_transaction_id` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `midtrans_payment_type` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `midtrans_status` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_address` text COLLATE utf8mb4_general_ci,
  `delivery_type` enum('pickup','delivery') COLLATE utf8mb4_general_ci DEFAULT 'pickup',
  `shipping_area_id` smallint UNSIGNED DEFAULT NULL,
  `shipping_cost` mediumint UNSIGNED DEFAULT '0',
  `handling_fee` mediumint UNSIGNED DEFAULT '0',
  `delivery_courier_id` int UNSIGNED DEFAULT NULL,
  `catatan_customer` text COLLATE utf8mb4_general_ci,
  `verified_at` datetime DEFAULT NULL,
  `verified_by` int UNSIGNED DEFAULT NULL,
  `shipping_recipient_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_recipient_phone` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_area_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_province` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_city` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_postal_code` varchar(10) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_latitude` decimal(10,7) DEFAULT NULL,
  `shipping_longitude` decimal(10,7) DEFAULT NULL,
  `shipping_gmaps_link` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_distance_km` decimal(8,2) DEFAULT NULL,
  `shipping_fuel_cost` int UNSIGNED DEFAULT NULL,
  `shipping_operational_cost` int UNSIGNED DEFAULT NULL,
  `shipping_rate_source` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `t_penjualan_detail`
--

CREATE TABLE `t_penjualan_detail` (
  `id` int UNSIGNED NOT NULL,
  `penjualan_id` int UNSIGNED NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `qty` smallint UNSIGNED NOT NULL,
  `hpp_price` mediumint UNSIGNED NOT NULL DEFAULT '0',
  `selling_price` mediumint UNSIGNED NOT NULL,
  `subtotal` int UNSIGNED NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `t_produksi`
--

CREATE TABLE `t_produksi` (
  `id` int UNSIGNED NOT NULL,
  `kode_produksi` char(16) COLLATE utf8mb4_general_ci NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `user_id` int UNSIGNED DEFAULT NULL,
  `qty_hasil` smallint NOT NULL DEFAULT '0',
  `tanggal_produksi` date NOT NULL,
  `status_qc` enum('Lolos','Reject') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'Lolos',
  `catatan` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `t_produksi_detail`
--

CREATE TABLE `t_produksi_detail` (
  `id` int UNSIGNED NOT NULL,
  `produksi_id` int UNSIGNED NOT NULL,
  `bahan_baku_id` mediumint UNSIGNED NOT NULL,
  `qty_digunakan` decimal(7,3) NOT NULL,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `t_stok_masuk`
--

CREATE TABLE `t_stok_masuk` (
  `id` int UNSIGNED NOT NULL,
  `bahan_baku_id` mediumint UNSIGNED NOT NULL,
  `qty` mediumint UNSIGNED NOT NULL,
  `isi_per_satuan` decimal(10,2) NOT NULL DEFAULT '1.00',
  `harga_satuan` mediumint UNSIGNED NOT NULL,
  `total_harga` int UNSIGNED NOT NULL DEFAULT '0',
  `nama_supplier` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `tanggal_masuk` date NOT NULL,
  `keterangan` varchar(150) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int UNSIGNED NOT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_general_ci NOT NULL,
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `email` varchar(254) COLLATE utf8mb4_general_ci NOT NULL,
  `activation_selector` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `activation_code` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `forgotten_password_selector` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `forgotten_password_code` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `forgotten_password_time` int UNSIGNED DEFAULT NULL,
  `remember_selector` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `remember_code` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_on` int UNSIGNED NOT NULL,
  `last_login` int UNSIGNED DEFAULT NULL,
  `active` datetime DEFAULT NULL,
  `first_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `last_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `address` text COLLATE utf8mb4_general_ci,
  `city` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `province` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `postal_code` char(5) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipping_area_id` smallint UNSIGNED DEFAULT NULL,
  `gmaps` text COLLATE utf8mb4_general_ci,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `avatar` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  `google_id` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `ip_address`, `username`, `password`, `email`, `activation_selector`, `activation_code`, `forgotten_password_selector`, `forgotten_password_code`, `forgotten_password_time`, `remember_selector`, `remember_code`, `created_on`, `last_login`, `active`, `first_name`, `last_name`, `phone`, `address`, `city`, `province`, `postal_code`, `shipping_area_id`, `gmaps`, `latitude`, `longitude`, `avatar`, `deleted_at`, `google_id`) VALUES
(1, '127.0.0.1', 'hani', '$2y$10$cjTyDN2smU6Gtqq911B.semQt06Un3znT1IhV1oNDSGKMIDrTZt3S', 'hanifa@gmail.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1776563353, 1791884644, '2026-04-19 01:49:13', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(2, '127.0.0.1', 'admin', '$2y$12$1TfCXs1S6nIYa7Q2cq9eyuu.c3oYPolU12KcrOFdy8x1/oZoeh60i', 'admin@batterbit.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1776563353, 1796511605, '2026-04-19 01:49:13', 'hani', 'admin', '0812-3456-7890', 'jl sunan ampel, kecamatan bawang, rt 12, rw 04', 'Batang', 'Jawa Tengah', '51274', 4, '', -7.0951187, 109.9134133, NULL, NULL, NULL),
(3, '127.0.0.1', 'gudang', '$2y$10$XfLmviVQME2CrIdl53bARe16BJfh9QiorjXA0dHDkhurcI22LvdAO', 'gudang@batterbit.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1776563353, 1783659082, '2026-04-19 01:49:13', 'Gudang', 'User', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(4, '127.0.0.1', 'kurir', '$2y$10$P6Piwl/7jeH5leeWNvzbROYzO6Bm4fMDRt4lcVWsuIBqA4x3N7ADC', 'kurir@batterbit.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '0000-00-00 00:00:00', 'Joko', 'Kendil', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, '127.0.0.1', 'pemilik', '$2y$10$BoNXhHVUarhntBsDqnl5gen3cQIMiAgWoRB8zMFBWKekBdWzDmPCS', 'pemilik@batterbit.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1783061371, 1783822719, '2026-07-03 06:49:31', 'Pemilik', 'User', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(6, '127.0.0.1', 'produksi', '$2y$10$EdoEfIBfffk5WSFEERFFauegx6kY1A722lCBg2OqqCVj01BOdiBNS', 'produksi@batterbit.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1783061391, NULL, '2026-07-03 06:49:51', 'Produksi', 'User', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(7, '127.0.0.1', 'penjualan', '$2y$10$ro.VCcTWWTShR46MB4PgO.4roj/z6TYNUAsNy8c38SZQ6rUUQ.ldK', 'penjualan@batterbit.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1783061447, 1783795581, '2026-07-03 06:50:47', 'Penjualan', 'User', '085212345678', 'jalan jalan dengan sepatu rodaku', 'batang', 'jawa tengah', '51274', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(9, '::1', 'hanigudang', '$2y$10$PKE9F8UfwaF4AgigJFnZAe4fSNHJW5piLCj5cAbjDmvoofTWZWxP.', 'hanigudang@gmail.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1783063240, 1783822757, '2026-07-03 07:20:40', 'hani', 'gudang', '08123456789', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(12, '::1', 'hanifatikasari03', '$2y$10$1f/Rrr/MMA.ypvgo58pRXOVaJ3fEiT1GgLy1vz1UbxZxuEOerNOja', 'hanifatikasari03@gmail.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1793566741, 1795037340, '2026-11-02 03:59:01', '0020_', 'Hanifatikasari', '01234567890', 'jl situbondo', 'Batang', 'Jawa Tengah', '51274', 4, '', NULL, NULL, NULL, NULL, '118211292369507312751');

-- --------------------------------------------------------

--
-- Table structure for table `users_groups`
--

CREATE TABLE `users_groups` (
  `id` int UNSIGNED NOT NULL,
  `user_id` int UNSIGNED NOT NULL,
  `group_id` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users_groups`
--

INSERT INTO `users_groups` (`id`, `user_id`, `group_id`) VALUES
(1, 1, 2),
(3, 2, 1),
(4, 3, 5),
(5, 4, 7),
(6, 5, 6),
(7, 6, 3),
(8, 7, 4),
(10, 9, 5),
(13, 12, 2);

-- --------------------------------------------------------

--
-- Table structure for table `user_cart_items`
--

CREATE TABLE `user_cart_items` (
  `id` int UNSIGNED NOT NULL,
  `user_id` int UNSIGNED NOT NULL,
  `product_id` mediumint UNSIGNED NOT NULL,
  `qty` mediumint UNSIGNED NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `activity_logs`
--
ALTER TABLE `activity_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `module` (`module`),
  ADD KEY `action` (`action`),
  ADD KEY `created_at` (`created_at`);

--
-- Indexes for table `attributes`
--
ALTER TABLE `attributes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- Indexes for table `attribute_categories`
--
ALTER TABLE `attribute_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `attribute_id_category_id` (`attribute_id`,`category_id`),
  ADD KEY `attribute_categories_category_id_foreign` (`category_id`);

--
-- Indexes for table `attribute_options`
--
ALTER TABLE `attribute_options`
  ADD PRIMARY KEY (`id`),
  ADD KEY `attribute_options_attribute_id_foreign` (`attribute_id`),
  ADD KEY `slug` (`slug`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `categories_parent_id_foreign` (`parent_id`),
  ADD KEY `slug` (`slug`);

--
-- Indexes for table `groups`
--
ALTER TABLE `groups`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `login_attempts`
--
ALTER TABLE `login_attempts`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `m_bahan_baku`
--
ALTER TABLE `m_bahan_baku`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kode_bahan` (`kode_bahan`),
  ADD KEY `m_bahan_baku_category_id_foreign` (`category_id`);

--
-- Indexes for table `m_promo`
--
ALTER TABLE `m_promo`
  ADD PRIMARY KEY (`id`),
  ADD KEY `tipe_promo` (`tipe_promo`),
  ADD KEY `is_active` (`is_active`);

--
-- Indexes for table `m_recipes`
--
ALTER TABLE `m_recipes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `product_id_bahan_baku_id` (`product_id`,`bahan_baku_id`),
  ADD KEY `m_recipes_bahan_baku_id_foreign` (`bahan_baku_id`);

--
-- Indexes for table `m_shipping_area`
--
ALTER TABLE `m_shipping_area`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `products_user_id_foreign` (`user_id`),
  ADD KEY `slug` (`slug`),
  ADD KEY `sku` (`sku`),
  ADD KEY `parent_id` (`parent_id`);

--
-- Indexes for table `product_attribute_values`
--
ALTER TABLE `product_attribute_values`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_attribute_values_attribute_option_id_foreign` (`attribute_option_id`),
  ADD KEY `product_attribute_values_attribute_id_foreign` (`attribute_id`),
  ADD KEY `product_attribute_values_product_id_foreign` (`product_id`),
  ADD KEY `product_attribute_values_parent_product_id_foreign` (`parent_product_id`);

--
-- Indexes for table `product_categories`
--
ALTER TABLE `product_categories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_categories_product_id_foreign` (`product_id`),
  ADD KEY `product_categories_category_id_foreign` (`category_id`);

--
-- Indexes for table `product_images`
--
ALTER TABLE `product_images`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_images_product_id_foreign` (`product_id`);

--
-- Indexes for table `product_inventories`
--
ALTER TABLE `product_inventories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `product_id` (`product_id`);

--
-- Indexes for table `product_reviews`
--
ALTER TABLE `product_reviews`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `product_id_user_id` (`product_id`,`user_id`),
  ADD KEY `product_reviews_user_id_foreign` (`user_id`);

--
-- Indexes for table `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `setting_key` (`setting_key`);

--
-- Indexes for table `t_absensi`
--
ALTER TABLE `t_absensi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `t_absensi_user_id_foreign` (`user_id`);

--
-- Indexes for table `t_penjualan`
--
ALTER TABLE `t_penjualan`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `invoice_no` (`invoice_no`),
  ADD KEY `t_penjualan_kasir_id_foreign` (`kasir_id`),
  ADD KEY `fk_t_penjualan_customer` (`customer_id`),
  ADD KEY `fk_t_penjualan_verified_by` (`verified_by`),
  ADD KEY `fk_shipping_area` (`shipping_area_id`),
  ADD KEY `fk_delivery_courier` (`delivery_courier_id`),
  ADD KEY `fk_penjualan_promo` (`promo_id`);

--
-- Indexes for table `t_penjualan_detail`
--
ALTER TABLE `t_penjualan_detail`
  ADD PRIMARY KEY (`id`),
  ADD KEY `t_penjualan_detail_penjualan_id_foreign` (`penjualan_id`),
  ADD KEY `t_penjualan_detail_product_id_foreign` (`product_id`);

--
-- Indexes for table `t_produksi`
--
ALTER TABLE `t_produksi`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kode_produksi` (`kode_produksi`),
  ADD KEY `t_produksi_product_id_foreign` (`product_id`),
  ADD KEY `t_produksi_user_id_foreign` (`user_id`);

--
-- Indexes for table `t_produksi_detail`
--
ALTER TABLE `t_produksi_detail`
  ADD PRIMARY KEY (`id`),
  ADD KEY `t_produksi_detail_produksi_id_foreign` (`produksi_id`),
  ADD KEY `t_produksi_detail_bahan_baku_id_foreign` (`bahan_baku_id`);

--
-- Indexes for table `t_stok_masuk`
--
ALTER TABLE `t_stok_masuk`
  ADD PRIMARY KEY (`id`),
  ADD KEY `t_stok_masuk_bahan_baku_id_foreign` (`bahan_baku_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `activation_selector` (`activation_selector`),
  ADD UNIQUE KEY `forgotten_password_selector` (`forgotten_password_selector`),
  ADD UNIQUE KEY `remember_selector` (`remember_selector`),
  ADD UNIQUE KEY `google_id` (`google_id`);

--
-- Indexes for table `users_groups`
--
ALTER TABLE `users_groups`
  ADD PRIMARY KEY (`id`),
  ADD KEY `users_groups_user_id_foreign` (`user_id`),
  ADD KEY `users_groups_group_id_foreign` (`group_id`);

--
-- Indexes for table `user_cart_items`
--
ALTER TABLE `user_cart_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_product_unique` (`user_id`,`product_id`),
  ADD KEY `user_id` (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `activity_logs`
--
ALTER TABLE `activity_logs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `attributes`
--
ALTER TABLE `attributes`
  MODIFY `id` smallint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `attribute_categories`
--
ALTER TABLE `attribute_categories`
  MODIFY `id` mediumint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `attribute_options`
--
ALTER TABLE `attribute_options`
  MODIFY `id` smallint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` mediumint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `groups`
--
ALTER TABLE `groups`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `login_attempts`
--
ALTER TABLE `login_attempts`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT for table `m_bahan_baku`
--
ALTER TABLE `m_bahan_baku`
  MODIFY `id` mediumint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `m_promo`
--
ALTER TABLE `m_promo`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `m_recipes`
--
ALTER TABLE `m_recipes`
  MODIFY `id` mediumint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- AUTO_INCREMENT for table `m_shipping_area`
--
ALTER TABLE `m_shipping_area`
  MODIFY `id` smallint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` mediumint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=91;

--
-- AUTO_INCREMENT for table `product_attribute_values`
--
ALTER TABLE `product_attribute_values`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=65;

--
-- AUTO_INCREMENT for table `product_categories`
--
ALTER TABLE `product_categories`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=175;

--
-- AUTO_INCREMENT for table `product_images`
--
ALTER TABLE `product_images`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- AUTO_INCREMENT for table `product_inventories`
--
ALTER TABLE `product_inventories`
  MODIFY `id` mediumint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=173;

--
-- AUTO_INCREMENT for table `product_reviews`
--
ALTER TABLE `product_reviews`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `settings`
--
ALTER TABLE `settings`
  MODIFY `id` smallint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `t_absensi`
--
ALTER TABLE `t_absensi`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `t_penjualan`
--
ALTER TABLE `t_penjualan`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `t_penjualan_detail`
--
ALTER TABLE `t_penjualan_detail`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `t_produksi`
--
ALTER TABLE `t_produksi`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `t_produksi_detail`
--
ALTER TABLE `t_produksi_detail`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `t_stok_masuk`
--
ALTER TABLE `t_stok_masuk`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `users_groups`
--
ALTER TABLE `users_groups`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `user_cart_items`
--
ALTER TABLE `user_cart_items`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `attribute_categories`
--
ALTER TABLE `attribute_categories`
  ADD CONSTRAINT `attribute_categories_attribute_id_foreign` FOREIGN KEY (`attribute_id`) REFERENCES `attributes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `attribute_categories_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `attribute_options`
--
ALTER TABLE `attribute_options`
  ADD CONSTRAINT `attribute_options_attribute_id_foreign` FOREIGN KEY (`attribute_id`) REFERENCES `attributes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `categories_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE ON UPDATE SET NULL;

--
-- Constraints for table `m_bahan_baku`
--
ALTER TABLE `m_bahan_baku`
  ADD CONSTRAINT `m_bahan_baku_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE ON UPDATE SET NULL;

--
-- Constraints for table `m_recipes`
--
ALTER TABLE `m_recipes`
  ADD CONSTRAINT `m_recipes_bahan_baku_id_foreign` FOREIGN KEY (`bahan_baku_id`) REFERENCES `m_bahan_baku` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `m_recipes_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE SET NULL;

--
-- Constraints for table `product_attribute_values`
--
ALTER TABLE `product_attribute_values`
  ADD CONSTRAINT `product_attribute_values_attribute_id_foreign` FOREIGN KEY (`attribute_id`) REFERENCES `attributes` (`id`),
  ADD CONSTRAINT `product_attribute_values_attribute_option_id_foreign` FOREIGN KEY (`attribute_option_id`) REFERENCES `attribute_options` (`id`),
  ADD CONSTRAINT `product_attribute_values_parent_product_id_foreign` FOREIGN KEY (`parent_product_id`) REFERENCES `products` (`id`),
  ADD CONSTRAINT `product_attribute_values_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`);

--
-- Constraints for table `product_categories`
--
ALTER TABLE `product_categories`
  ADD CONSTRAINT `product_categories_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `product_categories_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `product_images`
--
ALTER TABLE `product_images`
  ADD CONSTRAINT `product_images_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`);

--
-- Constraints for table `product_inventories`
--
ALTER TABLE `product_inventories`
  ADD CONSTRAINT `product_inventories_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`);

--
-- Constraints for table `product_reviews`
--
ALTER TABLE `product_reviews`
  ADD CONSTRAINT `product_reviews_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `product_reviews_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `t_absensi`
--
ALTER TABLE `t_absensi`
  ADD CONSTRAINT `t_absensi_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `t_penjualan`
--
ALTER TABLE `t_penjualan`
  ADD CONSTRAINT `fk_delivery_courier` FOREIGN KEY (`delivery_courier_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_penjualan_promo` FOREIGN KEY (`promo_id`) REFERENCES `m_promo` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_shipping_area` FOREIGN KEY (`shipping_area_id`) REFERENCES `m_shipping_area` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_t_penjualan_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_t_penjualan_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `t_penjualan_kasir_id_foreign` FOREIGN KEY (`kasir_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `t_penjualan_detail`
--
ALTER TABLE `t_penjualan_detail`
  ADD CONSTRAINT `t_penjualan_detail_penjualan_id_foreign` FOREIGN KEY (`penjualan_id`) REFERENCES `t_penjualan` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `t_penjualan_detail_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `t_produksi`
--
ALTER TABLE `t_produksi`
  ADD CONSTRAINT `t_produksi_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `t_produksi_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE SET NULL;

--
-- Constraints for table `t_produksi_detail`
--
ALTER TABLE `t_produksi_detail`
  ADD CONSTRAINT `t_produksi_detail_bahan_baku_id_foreign` FOREIGN KEY (`bahan_baku_id`) REFERENCES `m_bahan_baku` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `t_produksi_detail_produksi_id_foreign` FOREIGN KEY (`produksi_id`) REFERENCES `t_produksi` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `t_stok_masuk`
--
ALTER TABLE `t_stok_masuk`
  ADD CONSTRAINT `t_stok_masuk_bahan_baku_id_foreign` FOREIGN KEY (`bahan_baku_id`) REFERENCES `m_bahan_baku` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `users_groups`
--
ALTER TABLE `users_groups`
  ADD CONSTRAINT `users_groups_group_id_foreign` FOREIGN KEY (`group_id`) REFERENCES `groups` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `users_groups_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
