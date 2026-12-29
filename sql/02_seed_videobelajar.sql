-- ============================================================================
-- VideoBelajar (Edu Course) — Sample Seed Data
-- Mission Intermediate Backend 1A (FSD Batch 21)
-- Selaras dengan contoh data pada desain Figma VideoBelajar 1.0
-- Jalankan setelah: sql/01_schema_videobelajar.sql
-- ============================================================================

USE `videobelajar_db`;

-- 1. users (3 akun contoh)
INSERT INTO `users`
  (`id`, `full_name`, `email`, `password_hash`, `google_id`, `phone_country_code`, `phone_number`, `gender`, `avatar_url`, `role`, `is_verified`)
VALUES
  (1, 'Jennie Ruby Jane', 'rubyjane@gmail.com', '$2b$10$exampleHashJenniePlaceholder000000000000000000000001', NULL, '+62', '81234567890', 'female', '/assets/avatars/jennie.png', 'student', 1),
  (2, 'Gregorius Edrik Lawanto', 'gregorius.edrik@gmail.com', NULL, '109876543210123456789', '+62', '81398765432', 'male', '/assets/avatars/gregorius.png', 'student', 1),
  (3, 'Admin VideoBelajar', 'admin@videobelajar.id', '$2b$10$exampleHashAdminPlaceholder0000000000000000000000002', NULL, '+62', '87771231234', NULL, '/assets/avatars/admin.png', 'admin', 1);

-- 2. course_categories (5 kategori persis Figma)
INSERT INTO `course_categories`
  (`id`, `name`, `slug`, `description`)
VALUES
  (1, 'Digital & Teknologi', 'digital-teknologi', 'Kursus pemrograman, data, cloud, dan produktivitas digital.'),
  (2, 'Pemasaran', 'pemasaran', 'Strategi digital marketing, SEO, iklan berbayar, dan branding.'),
  (3, 'Manajemen Bisnis', 'manajemen-bisnis', 'Analisis keuangan, operasional bisnis, dan strategi manajemen.'),
  (4, 'Pengembangan Diri', 'pengembangan-diri', 'Keterampilan komunikasi, kepemimpinan, dan persiapan karier.'),
  (5, 'Desain', 'desain', 'UI/UX design, desain grafis, prototyping, dan product design.');

-- 3. tutors (3 tutor profesional dari Figma)
INSERT INTO `tutors`
  (`id`, `full_name`, `job_title`, `company`, `bio`, `avatar_url`)
VALUES
  (1, 'Gregorius Edrik Lawanto', 'Senior Talent Acquisition', 'WingsGroup', 'Berkarier di bidang HR selama lebih dari 3 tahun. Saat ini bekerja sebagai Senior Talent Acquisition Specialist di WingsGroup Indonesia (Sayap Mas Utama).', '/assets/tutors/gregorius.png'),
  (2, 'Jenna Ortega', 'Senior Accountant', 'Gojek', 'Berpengalaman dalam audit keuangan dan pelaporan perusahaan teknologi serta konsultasi Big 4.', '/assets/tutors/jenna.png'),
  (3, 'Budi Santoso', 'Lead Product Designer', 'Tokopedia', 'Memimpin tim riset dan desain produk digital berskala jutaan pengguna aktif.', '/assets/tutors/budi.png');

-- 4. courses (3 kelas nyata dari Figma)
INSERT INTO `courses`
  (`id`, `category_id`, `tutor_id`, `title`, `slug`, `subtitle`, `description`, `thumbnail_url`, `price`, `discount_price`, `discount_percent`, `language`, `total_duration_minutes`, `has_certificate`, `has_pretest`, `has_final_exam`, `rating_avg`, `review_count`, `status`)
VALUES
  (1, 5, 3, 'Gapai Karier Impianmu sebagai Seorang UI/UX Designer & Product Manager.', 'ui-ux-designer-product-manager', 'Belajar bersama tutor profesional di Video Course. Kapanpun, di manapun.', 'Foundations of User Experience (UX) Design adalah langkah pertama untuk membekali Anda dengan keterampilan melamar pekerjaan tingkat pemula dalam desain pengalaman pengguna, mulai dari riset pengguna, wireframe, prototype, hingga pengujian desain.', '/assets/thumbnails/course-1.jpg', 500000.00, 250000.00, 50, 'Bahasa Indonesia', 360, 1, 1, 1, 3.50, 86, 'published'),
  (2, 3, 2, 'Big 4 Auditor Financial Analyst', 'big-4-auditor-financial-analyst', 'Mulai transformasi dengan instruktur profesional, harga yang terjangkau, dan kurikulum terbaik.', 'Kelas komprehensif membahas fundamental audit keuangan, analisis laporan laba rugi, arus kas, dan studi kasus standar firma Big 4.', '/assets/thumbnails/course-2.jpg', 300000.00, NULL, 0, 'Bahasa Indonesia', 360, 1, 1, 1, 4.20, 42, 'published'),
  (3, 1, 1, 'Belajar Microsoft Office dan Google Workspace untuk Pemula', 'microsoft-office-google-workspace-pemula', 'Kuasai keterampilan kolaborasi dokumen, spreadsheet, dan presentasi modern.', 'Panduan praktis dari dasar hingga mahir menggunakan Microsoft Word, Excel, PowerPoint, Google Docs, Sheets, dan Slides untuk dunia kerja.', '/assets/thumbnails/course-3.jpg', 300000.00, NULL, 0, 'Bahasa Indonesia', 210, 1, 0, 1, 4.60, 31, 'published');

-- 5. course_modules (4 modul silabus Figma)
INSERT INTO `course_modules`
  (`id`, `course_id`, `title`, `description`, `sort_order`)
VALUES
  (1, 1, 'Introduction to Course 1: Foundations of User Experience Design', 'Dasar-dasar pengalaman pengguna dan siklus hidup pengembangan produk.', 1),
  (2, 1, 'Universal design, inclusive design, and equity-focused design', 'Merancang produk digital yang inklusif dan dapat diakses semua pengguna.', 2),
  (3, 2, 'Introduction to Financial Audit & Big 4 Standards', 'Memahami kerangka kerja audit dan prinsip akuntansi standar industri.', 1),
  (4, 3, 'Productive Documents with Microsoft Office & Google Workspace', 'Praktik pembuatan laporan dan kolaborasi tim secara real-time.', 1);

-- 6. materials (6 materi mencakup 3 tipe: video, summary, quiz)
INSERT INTO `materials`
  (`id`, `module_id`, `title`, `material_type`, `content_url`, `summary_text`, `duration_minutes`, `question_count`, `passing_score`, `sort_order`)
VALUES
  (1, 1, 'The basics of user experience design', 'video', 'https://cdn.videobelajar.id/videos/ux-basics.mp4', NULL, 12, 0, NULL, 1),
  (2, 1, 'Jobs in the field of user experience', 'video', 'https://cdn.videobelajar.id/videos/ux-jobs.mp4', NULL, 12, 0, NULL, 2),
  (3, 1, 'Rangkuman: Foundations of UX Design', 'summary', 'https://cdn.videobelajar.id/docs/ux-foundations-summary.pdf', 'Ringkasan konsep inti UX design, empati pengguna, dan product development life cycle.', 12, 0, NULL, 3),
  (4, 1, 'Quiz: Foundations of UX Design', 'quiz', NULL, NULL, 10, 10, 70, 4),
  (5, 3, 'Video: Financial Statement Overview', 'video', 'https://cdn.videobelajar.id/videos/audit-overview.mp4', NULL, 15, 0, NULL, 1),
  (6, 4, 'Video: Kolaborasi Real-Time Google Workspace', 'video', 'https://cdn.videobelajar.id/videos/gworkspace-collab.mp4', NULL, 18, 0, NULL, 1);

-- 7. pretests (2 pretest dengan valid JSON payload dari layar 4.4 Soal)
INSERT INTO `pretests`
  (`id`, `course_id`, `title`, `rules_description`, `duration_minutes`, `total_questions`, `passing_score`, `questions_payload`)
VALUES
  (1, 1, 'Pre-Test: Foundations of User Experience Design', 'Kerjakan pretest dengan sebaik mungkin untuk mengukur pemahaman awalmu terkait materi yang akan kamu pelajari. Total skor tidak memengaruhi kelulusan akhir.', 5, 10, NULL,
    '{"questions":[{"no":1,"prompt":"Memikirkan dan mengantisipasi secara teliti adanya user secara tidak sengaja mengutak-atik konfigurasi dengan membuat default yang aman adalah pengertian dari ...","options":["Memikirkan tentang default","Mempertimbangkan page layout berdasarkan tujuan tertentu","Memastikan sistem berjalan sesuai kondisi saat itu","Menciptakan konsistensi dan elemen UI umum"],"answer_index":0}]}'),
  (2, 2, 'Pre-Test: Financial Audit Fundamentals', 'Evaluasi awal pengetahuan dasar akuntansi dan audit keuangan sebelum memulai modul utama.', 10, 10, 60,
    '{"questions":[{"no":1,"prompt":"Laporan keuangan yang menunjukkan posisi aset, liabilitas, dan ekuitas pada suatu titik waktu adalah ...","options":["Neraca (Balance Sheet)","Laporan Laba Rugi","Laporan Arus Kas","Catatan atas Laporan Keuangan"],"answer_index":0}]}');

-- 8. orders (3 order: paid, pending, failed)
INSERT INTO `orders`
  (`id`, `user_id`, `course_id`, `invoice_number`, `course_price`, `admin_fee`, `total_amount`, `status`, `expired_at`)
VALUES
  (1, 1, 1, 'HEL/VI/10062023', 250000.00, 7000.00, 257000.00, 'paid', '2026-12-20 15:17:00'),
  (2, 1, 2, 'HEL/VI/10062024', 300000.00, 7000.00, 307000.00, 'pending', '2026-12-30 23:59:59'),
  (3, 2, 3, 'HEL/VI/10062025', 300000.00, 7000.00, 307000.00, 'failed', '2026-12-18 12:00:00');

-- 9. payments (4 baris — Order #1 menunjukkan relasi 1:N saat user ganti metode bayar)
INSERT INTO `payments`
  (`id`, `order_id`, `payment_category`, `payment_provider`, `virtual_account_number`, `payment_reference`, `amount`, `status`, `paid_at`)
VALUES
  (1, 1, 'e_wallet', 'OVO', NULL, 'PAY-REF-20261220-001', 257000.00, 'expired', NULL),
  (2, 1, 'bank_transfer', 'BCA', '11739 081234567890', 'PAY-REF-20261220-002', 257000.00, 'success', '2026-12-20 14:17:00'),
  (3, 2, 'bank_transfer', 'BNI', '88081 081234567890', 'PAY-REF-20261229-003', 307000.00, 'pending', NULL),
  (4, 3, 'e_wallet', 'Dana', NULL, 'PAY-REF-20261218-004', 307000.00, 'failed', NULL);

-- 10. user_courses (2 enrollment: 1 selesai + sertifikat, 1 sedang berjalan)
INSERT INTO `user_courses`
  (`id`, `user_id`, `course_id`, `order_id`, `completed_materials_count`, `total_materials_count`, `progress_percent`, `status`, `certificate_url`, `certificate_issued_at`, `completed_at`)
VALUES
  (1, 1, 1, 1, 4, 4, 100.00, 'completed', 'https://cdn.videobelajar.id/certificates/jennie-ux-2026.pdf', '2026-12-28 16:00:00', '2026-12-28 16:00:00');

-- Tambahkan 1 order paid kedua untuk demonstrasi status in_progress pada user_courses
INSERT INTO `orders`
  (`id`, `user_id`, `course_id`, `invoice_number`, `course_price`, `admin_fee`, `total_amount`, `status`, `expired_at`)
VALUES
  (4, 2, 2, 'HEL/VI/10062026', 300000.00, 7000.00, 307000.00, 'paid', '2026-12-25 18:00:00');

INSERT INTO `payments`
  (`id`, `order_id`, `payment_category`, `payment_provider`, `virtual_account_number`, `payment_reference`, `amount`, `status`, `paid_at`)
VALUES
  (5, 4, 'bank_transfer', 'Mandiri', '70012 081398765432', 'PAY-REF-20261225-005', 307000.00, 'success', '2026-12-25 17:12:00');

INSERT INTO `user_courses`
  (`id`, `user_id`, `course_id`, `order_id`, `completed_materials_count`, `total_materials_count`, `progress_percent`, `status`, `certificate_url`, `certificate_issued_at`, `completed_at`)
VALUES
  (2, 2, 2, 4, 0, 1, 0.00, 'in_progress', NULL, NULL, NULL);

-- 11. reviews (2 ulasan alumni Figma)
INSERT INTO `reviews`
  (`id`, `user_id`, `course_id`, `rating`, `comment`, `batch_label`)
VALUES
  (1, 1, 1, 4, 'Materinya sangat terstruktur, mudah diikuti pemula, dan contoh kasus UI/UX-nya relevan dengan kebutuhan industri.', 'Alumni Batch 2'),
  (2, 2, 2, 5, 'Penjelasan audit keuangan sangat jelas dan aplikatif, serasa dibimbing langsung oleh praktisi Big 4.', 'Alumni Batch 4');

-- 12. pretest_attempts (2 percobaan: 1 gagal/Try Again, 1 lulus/Congrats)
INSERT INTO `pretest_attempts`
  (`id`, `user_id`, `pretest_id`, `score`, `total_questions`, `correct_count`, `wrong_count`, `is_passed`, `taken_at`)
VALUES
  (1, 1, 1, 40.00, 10, 4, 6, 0, '2026-12-20 14:30:00'),
  (2, 1, 1, 100.00, 10, 10, 0, 1, '2026-12-20 14:45:00');

-- 13. user_material_progress (4 baris progres untuk enrollment #1)
INSERT INTO `user_material_progress`
  (`id`, `user_course_id`, `material_id`, `is_completed`, `quiz_score`, `last_watched_seconds`, `completed_at`)
VALUES
  (1, 1, 1, 1, NULL, 720, '2026-12-21 10:00:00'),
  (2, 1, 2, 1, NULL, 720, '2026-12-22 11:30:00'),
  (3, 1, 3, 1, NULL, 0, '2026-12-23 09:15:00'),
  (4, 1, 4, 1, 90.00, 0, '2026-12-28 16:00:00');

-- ============================================================================
-- CONTOH QUERY VERIFIKASI & EVALUASI INDEX (Hapus tanda komentar untuk uji)
-- ============================================================================

-- Q1. Katalog kelas terpublikasi + filter kategori + urut harga (menggunakan idx_courses_status_category_price)
-- EXPLAIN SELECT c.id, c.title, c.price, c.discount_price, cat.name AS category_name, t.full_name AS tutor_name
-- FROM courses c
-- JOIN course_categories cat ON cat.id = c.category_id
-- JOIN tutors t ON t.id = c.tutor_id
-- WHERE c.status = 'published' AND c.category_id = 5
-- ORDER BY c.price ASC;

-- Q2. Daftar riwayat pesanan user (layar Figma 3.1 Pesanan, menggunakan idx_orders_user_status_created)
-- SELECT o.invoice_number, c.title, o.total_amount, o.status, p.payment_provider, p.paid_at
-- FROM orders o
-- JOIN courses c ON c.id = o.course_id
-- LEFT JOIN payments p ON p.order_id = o.id AND p.status = 'success'
-- WHERE o.user_id = 1
-- ORDER BY o.created_at DESC;

-- Q3. Progres Kelas Saya (layar Figma 3.2 Kelas, menggunakan idx_user_courses_user_status)
-- SELECT uc.id, c.title, uc.completed_materials_count, uc.total_materials_count, uc.progress_percent, uc.status, uc.certificate_url
-- FROM user_courses uc
-- JOIN courses c ON c.id = uc.course_id
-- WHERE uc.user_id = 1 AND uc.status = 'completed';

-- Q4. Struktur silabus modul & material berurutan (menggunakan uq_course_modules_course_sort & uq_materials_module_sort)
-- SELECT cm.sort_order AS module_no, cm.title AS module_title, m.sort_order AS material_no, m.title AS material_title, m.material_type
-- FROM course_modules cm
-- JOIN materials m ON m.module_id = cm.id
-- WHERE cm.course_id = 1
-- ORDER BY cm.sort_order ASC, m.sort_order ASC;
