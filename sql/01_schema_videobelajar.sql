-- ============================================================================
-- VideoBelajar (Edu Course) — Database Schema DDL
-- Mission Intermediate Backend 1A (FSD Batch 21)
-- Author      : M. Zainul Arifin (21049)
-- Target RDBMS: MySQL 8.0+
-- Engine      : InnoDB | Charset: utf8mb4 | Collation: utf8mb4_unicode_ci
-- Total Tables: 13 (11 core entities Slide 5 + 2 supporting 3NF tables)
-- Total FKs   : 17 (topological order: parent -> child, no FK check bypass)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `videobelajar_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `videobelajar_db`;

-- ============================================================================
-- 1. users (Entitas Slide 5: User)
-- ============================================================================
CREATE TABLE `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `password_hash` VARCHAR(255) NULL,
  `google_id` VARCHAR(100) NULL,
  `phone_country_code` VARCHAR(6) NOT NULL DEFAULT '+62',
  `phone_number` VARCHAR(20) NOT NULL,
  `gender` ENUM('male', 'female', 'other') NULL,
  `avatar_url` VARCHAR(255) NULL,
  `role` ENUM('student', 'admin') NOT NULL DEFAULT 'student',
  `is_verified` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`),
  UNIQUE KEY `uq_users_phone_number` (`phone_number`),
  UNIQUE KEY `uq_users_google_id` (`google_id`),
  KEY `idx_users_role_verified` (`role`, `is_verified`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. course_categories (Entitas Slide 5: Kategori Kelas)
-- ============================================================================
CREATE TABLE `course_categories` (
  `id` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(80) NOT NULL,
  `slug` VARCHAR(100) NOT NULL,
  `description` TEXT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_course_categories_name` (`name`),
  UNIQUE KEY `uq_course_categories_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 3. tutors (Entitas Slide 5: Tutor)
-- ============================================================================
CREATE TABLE `tutors` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(100) NOT NULL,
  `job_title` VARCHAR(100) NOT NULL,
  `company` VARCHAR(100) NOT NULL,
  `bio` TEXT NULL,
  `avatar_url` VARCHAR(255) NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_tutors_full_name` (`full_name`),
  KEY `idx_tutors_company` (`company`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. courses (Entitas Slide 5: Produk/Kelas)
-- ============================================================================
CREATE TABLE `courses` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `category_id` SMALLINT UNSIGNED NOT NULL,
  `tutor_id` INT UNSIGNED NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `slug` VARCHAR(180) NOT NULL,
  `subtitle` VARCHAR(255) NULL,
  `description` TEXT NOT NULL,
  `thumbnail_url` VARCHAR(255) NULL,
  `price` DECIMAL(12,2) NOT NULL,
  `discount_price` DECIMAL(12,2) NULL,
  `discount_percent` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `language` VARCHAR(50) NOT NULL DEFAULT 'Bahasa Indonesia',
  `total_duration_minutes` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `has_certificate` TINYINT(1) NOT NULL DEFAULT 1,
  `has_pretest` TINYINT(1) NOT NULL DEFAULT 1,
  `has_final_exam` TINYINT(1) NOT NULL DEFAULT 1,
  `rating_avg` DECIMAL(3,2) NOT NULL DEFAULT 0.00,
  `review_count` INT UNSIGNED NOT NULL DEFAULT 0,
  `status` ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'published',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_courses_slug` (`slug`),
  KEY `idx_courses_category_id` (`category_id`),
  KEY `idx_courses_tutor_id` (`tutor_id`),
  KEY `idx_courses_status_category_price` (`status`, `category_id`, `price`),
  KEY `idx_courses_status_rating` (`status`, `rating_avg`),
  KEY `idx_courses_status_duration` (`status`, `total_duration_minutes`),
  FULLTEXT KEY `ft_courses_title_subtitle` (`title`, `subtitle`),
  CONSTRAINT `chk_courses_price_non_negative` CHECK (`price` >= 0),
  CONSTRAINT `chk_courses_discount_price_non_negative` CHECK (`discount_price` IS NULL OR `discount_price` >= 0),
  CONSTRAINT `chk_courses_discount_percent` CHECK (`discount_percent` <= 100),
  CONSTRAINT `chk_courses_rating_avg` CHECK (`rating_avg` <= 5.00),
  CONSTRAINT `fk_courses_category` FOREIGN KEY (`category_id`) REFERENCES `course_categories` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_courses_tutor` FOREIGN KEY (`tutor_id`) REFERENCES `tutors` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 5. course_modules (Entitas Slide 5: Modul Kelas)
-- ============================================================================
CREATE TABLE `course_modules` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `course_id` BIGINT UNSIGNED NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `description` TEXT NULL,
  `sort_order` SMALLINT UNSIGNED NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_course_modules_course_sort` (`course_id`, `sort_order`),
  CONSTRAINT `fk_course_modules_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 6. materials (Entitas Slide 5: Material - Rangkuman, Video, Quiz)
-- ============================================================================
CREATE TABLE `materials` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `module_id` BIGINT UNSIGNED NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `material_type` ENUM('video', 'summary', 'quiz') NOT NULL,
  `content_url` VARCHAR(255) NULL,
  `summary_text` TEXT NULL,
  `duration_minutes` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `question_count` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `passing_score` TINYINT UNSIGNED NULL,
  `sort_order` SMALLINT UNSIGNED NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_materials_module_sort` (`module_id`, `sort_order`),
  KEY `idx_materials_module_type` (`module_id`, `material_type`),
  CONSTRAINT `chk_materials_passing_score` CHECK (`passing_score` IS NULL OR `passing_score` <= 100),
  CONSTRAINT `fk_materials_module` FOREIGN KEY (`module_id`) REFERENCES `course_modules` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 7. pretests (Entitas Slide 5: Pretest)
-- ============================================================================
CREATE TABLE `pretests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `course_id` BIGINT UNSIGNED NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `rules_description` TEXT NOT NULL,
  `duration_minutes` SMALLINT UNSIGNED NOT NULL DEFAULT 5,
  `total_questions` SMALLINT UNSIGNED NOT NULL DEFAULT 10,
  `passing_score` TINYINT UNSIGNED NULL,
  `questions_payload` JSON NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pretests_course_id` (`course_id`),
  CONSTRAINT `chk_pretests_passing_score` CHECK (`passing_score` IS NULL OR `passing_score` <= 100),
  CONSTRAINT `fk_pretests_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 8. orders (Entitas Slide 5: Order)
-- ============================================================================
CREATE TABLE `orders` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `course_id` BIGINT UNSIGNED NOT NULL,
  `invoice_number` VARCHAR(50) NOT NULL,
  `course_price` DECIMAL(12,2) NOT NULL,
  `admin_fee` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `total_amount` DECIMAL(12,2) NOT NULL,
  `status` ENUM('pending', 'paid', 'failed', 'expired', 'cancelled') NOT NULL DEFAULT 'pending',
  `expired_at` DATETIME NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_orders_invoice_number` (`invoice_number`),
  KEY `idx_orders_course_id` (`course_id`),
  KEY `idx_orders_user_status_created` (`user_id`, `status`, `created_at`),
  KEY `idx_orders_status_expired` (`status`, `expired_at`),
  CONSTRAINT `chk_orders_course_price` CHECK (`course_price` >= 0),
  CONSTRAINT `chk_orders_admin_fee` CHECK (`admin_fee` >= 0),
  CONSTRAINT `chk_orders_total_amount` CHECK (`total_amount` >= 0),
  CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_orders_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 9. payments (Entitas Slide 5: Pembayaran)
-- ============================================================================
CREATE TABLE `payments` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `payment_category` ENUM('bank_transfer', 'e_wallet', 'credit_debit_card') NOT NULL,
  `payment_provider` VARCHAR(50) NOT NULL,
  `virtual_account_number` VARCHAR(50) NULL,
  `payment_reference` VARCHAR(100) NULL,
  `amount` DECIMAL(12,2) NOT NULL,
  `status` ENUM('pending', 'success', 'failed', 'expired') NOT NULL DEFAULT 'pending',
  `paid_at` DATETIME NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_payments_reference` (`payment_reference`),
  KEY `idx_payments_order_status` (`order_id`, `status`),
  KEY `idx_payments_virtual_account` (`virtual_account_number`),
  CONSTRAINT `chk_payments_amount` CHECK (`amount` >= 0),
  CONSTRAINT `fk_payments_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 10. user_courses (Entitas Slide 5: Kelas Saya — Junction Table M:N)
-- ============================================================================
CREATE TABLE `user_courses` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `course_id` BIGINT UNSIGNED NOT NULL,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `completed_materials_count` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `total_materials_count` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `progress_percent` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `status` ENUM('in_progress', 'completed') NOT NULL DEFAULT 'in_progress',
  `certificate_url` VARCHAR(255) NULL,
  `certificate_issued_at` DATETIME NULL,
  `enrolled_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `completed_at` DATETIME NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_courses_user_course` (`user_id`, `course_id`),
  UNIQUE KEY `uq_user_courses_order_id` (`order_id`),
  KEY `idx_user_courses_course_id` (`course_id`),
  KEY `idx_user_courses_user_status` (`user_id`, `status`),
  CONSTRAINT `chk_user_courses_progress_percent` CHECK (`progress_percent` <= 100.00),
  CONSTRAINT `fk_user_courses_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_courses_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_courses_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 11. reviews (Entitas Slide 5: Review)
-- ============================================================================
CREATE TABLE `reviews` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `course_id` BIGINT UNSIGNED NOT NULL,
  `rating` TINYINT UNSIGNED NOT NULL,
  `comment` TEXT NULL,
  `batch_label` VARCHAR(50) NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_reviews_user_course` (`user_id`, `course_id`),
  KEY `idx_reviews_course_created` (`course_id`, `created_at`),
  KEY `idx_reviews_course_rating` (`course_id`, `rating`),
  CONSTRAINT `chk_reviews_rating_range` CHECK (`rating` BETWEEN 1 AND 5),
  CONSTRAINT `fk_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_reviews_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 12. pretest_attempts (Tabel Pendukung 3NF — Riwayat Hasil Pretest)
-- ============================================================================
CREATE TABLE `pretest_attempts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `pretest_id` BIGINT UNSIGNED NOT NULL,
  `score` DECIMAL(5,2) NOT NULL,
  `total_questions` SMALLINT UNSIGNED NOT NULL,
  `correct_count` SMALLINT UNSIGNED NOT NULL,
  `wrong_count` SMALLINT UNSIGNED NOT NULL,
  `is_passed` TINYINT(1) NOT NULL DEFAULT 1,
  `taken_at` DATETIME NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_pretest_attempts_pretest_id` (`pretest_id`),
  KEY `idx_pretest_attempts_user_pretest_taken` (`user_id`, `pretest_id`, `taken_at`),
  CONSTRAINT `chk_pretest_attempts_score_range` CHECK (`score` >= 0 AND `score` <= 100.00),
  CONSTRAINT `fk_pretest_attempts_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pretest_attempts_pretest` FOREIGN KEY (`pretest_id`) REFERENCES `pretests` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 13. user_material_progress (Tabel Pendukung 3NF — Progres Material M:N)
-- ============================================================================
CREATE TABLE `user_material_progress` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_course_id` BIGINT UNSIGNED NOT NULL,
  `material_id` BIGINT UNSIGNED NOT NULL,
  `is_completed` TINYINT(1) NOT NULL DEFAULT 0,
  `quiz_score` DECIMAL(5,2) NULL,
  `last_watched_seconds` INT UNSIGNED NOT NULL DEFAULT 0,
  `completed_at` DATETIME NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_material_progress_uc_mat` (`user_course_id`, `material_id`),
  KEY `idx_user_material_progress_material_id` (`material_id`),
  KEY `idx_user_material_progress_uc_completed` (`user_course_id`, `is_completed`),
  CONSTRAINT `chk_user_material_progress_quiz_score` CHECK (`quiz_score` IS NULL OR (`quiz_score` >= 0 AND `quiz_score` <= 100.00)),
  CONSTRAINT `fk_user_material_progress_user_course` FOREIGN KEY (`user_course_id`) REFERENCES `user_courses` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_user_material_progress_material` FOREIGN KEY (`material_id`) REFERENCES `materials` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
