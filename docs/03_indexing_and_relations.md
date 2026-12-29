# Matriks Relasi & Strategi Indexing — VideoBelajar

Dokumen ini melengkapi desain basis data **VideoBelajar (Edu Course)** pada **MySQL 8.0** (`InnoDB`, `utf8mb4` / `utf8mb4_unicode_ci`) untuk memenuhi:

- **Rubrik Penilaian Slide 8:** *Penjelasan Indeks (Indexing) — bobot 10%* (setiap tabel dijelaskan atribut index, jenis index, serta alasan teknis & pola query-nya).
- **Template Resmi Harisenin:** *Bagian 2 — Daftar Tabel dan Relasi* dan *Bagian 4 — Strategi Indexing* pada `Template_Dokumentasi_Skema_Database_FSD20.docx`.

---

## 1. Daftar Tabel dan Relasi (17 Foreign Key pada 13 Tabel)

| No | Tabel Induk | Tabel Anak | Kardinalitas | Foreign Key *(Nama Constraint)* | `ON DELETE` / `ON UPDATE` | Penjelasan Relasi |
| :-: | --- | --- | :-: | --- | :-: | --- |
| 1 | `course_categories` | `courses` | `1 : N` | `courses.category_id` (`fk_courses_category`) | `RESTRICT / CASCADE` | Satu kategori bidang studi menaungi banyak kelas; setiap kelas wajib memiliki tepat satu kategori. |
| 2 | `tutors` | `courses` | `1 : N` | `courses.tutor_id` (`fk_courses_tutor`) | `RESTRICT / CASCADE` | Satu tutor profesional dapat mengajar banyak kelas; setiap kelas diampu oleh satu tutor utama. |
| 3 | `courses` | `course_modules` | `1 : N` | `course_modules.course_id` (`fk_course_modules_course`) | `CASCADE / CASCADE` | Satu kelas terdiri dari banyak modul/bab silabus berurutan. |
| 4 | `course_modules` | `materials` | `1 : N` | `materials.module_id` (`fk_materials_module`) | `CASCADE / CASCADE` | Satu modul berisi banyak unit materi (`video`, `summary`, atau `quiz`). |
| 5 | `courses` | `pretests` | `1 : 0..1` | `pretests.course_id` *UNIQUE* (`fk_pretests_course`) | `CASCADE / CASCADE` | Satu kelas opsional memiliki paling banyak satu definisi aturan pretest. |
| 6 | `users` | `orders` | `1 : N` | `orders.user_id` (`fk_orders_user`) | `RESTRICT / CASCADE` | Satu pengguna dapat membuat banyak transaksi pembelian kelas dari waktu ke waktu. |
| 7 | `courses` | `orders` | `1 : N` | `orders.course_id` (`fk_orders_course`) | `RESTRICT / CASCADE` | Satu kelas dapat dibeli berkali-kali melalui banyak order oleh berbagai pengguna. |
| 8 | `orders` | `payments` | `1 : N` | `payments.order_id` (`fk_payments_order`) | `RESTRICT / CASCADE` | Satu order dapat memiliki satu atau lebih catatan pembayaran (mendukung fitur ganti metode bayar & *retry*). |
| 9 | `users` | `user_courses` | `1 : N` *(M : N)* | `user_courses.user_id` (`fk_user_courses_user`) | `RESTRICT / CASCADE` | Bagian dari relasi **Many-to-Many** `users ↔ courses`; satu user dapat memiliki banyak kelas di `Kelas Saya`. |
| 10 | `courses` | `user_courses` | `1 : N` *(M : N)* | `user_courses.course_id` (`fk_user_courses_course`) | `RESTRICT / CASCADE` | Bagian dari relasi **Many-to-Many** `users ↔ courses`; satu kelas dapat diikuti banyak user. |
| 11 | `orders` | `user_courses` | `1 : 0..1` | `user_courses.order_id` *UNIQUE* (`fk_user_courses_order`) | `RESTRICT / CASCADE` | Satu order yang berstatus `paid` menerbitkan tepat satu akses enrollment kelas; order `pending`/`failed` belum memiliki baris di `user_courses`. |
| 12 | `users` | `reviews` | `1 : N` | `reviews.user_id` (`fk_reviews_user`) | `CASCADE / CASCADE` | Satu user dapat menuliskan ulasan untuk beberapa kelas berbeda yang diikutinya. |
| 13 | `courses` | `reviews` | `1 : N` | `reviews.course_id` (`fk_reviews_course`) | `CASCADE / CASCADE` | Satu kelas menerima banyak ulasan & rating bintang dari para alumni. |
| 14 | `users` | `pretest_attempts` | `1 : N` | `pretest_attempts.user_id` (`fk_pretest_attempts_user`) | `CASCADE / CASCADE` | Satu user dapat mencatat banyak percobaan pengerjaan pretest (termasuk mengulang saat *Try Again*). |
| 15 | `pretests` | `pretest_attempts` | `1 : N` | `pretest_attempts.pretest_id` (`fk_pretest_attempts_pretest`) | `CASCADE / CASCADE` | Satu definisi pretest dapat dikerjakan oleh banyak user dalam banyak sesi percobaan. |
| 16 | `user_courses` | `user_material_progress` | `1 : N` *(M : N)* | `user_material_progress.user_course_id` (`fk_user_material_progress_user_course`) | `CASCADE / CASCADE` | Bagian dari relasi **Many-to-Many** `user_courses ↔ materials`; melacak setiap materi untuk satu enrollment kelas milik user. |
| 17 | `materials` | `user_material_progress` | `1 : N` *(M : N)* | `user_material_progress.material_id` (`fk_user_material_progress_material`) | `CASCADE / CASCADE` | Bagian dari relasi **Many-to-Many** `user_courses ↔ materials`; satu materi dilacak progresnya pada banyak enrollment user. |

### Catatan Desain Relasi

1. **Pemecahan Relasi *Many-to-Many* (`M : N`) melalui Junction Table:**
   - **`user_courses`** memecah relasi `M : N` antara `users` dan `courses` sekaligus menyimpan atribut bisnis enrollment (`progress_percent`, `completed_materials_count`, `status`, `certificate_url`, `certificate_issued_at`). Dilengkapi `UNIQUE (user_id, course_id)` agar tidak terjadi duplikat kepemilikan kelas.
   - **`user_material_progress`** memecah relasi `M : N` antara `user_courses` dan `materials` untuk menyimpan tanda centang selesai (`is_completed`), skor quiz (`quiz_score`), dan posisi tontonan video terakhir (`last_watched_seconds`). Dilengkapi `UNIQUE (user_course_id, material_id)`.
   - **`pretest_attempts`** memecah relasi `M : N` antara `users` dan `pretests` tanpa `UNIQUE` agar seorang user tetap bisa mengulang pretest (*Try Again* → *Congrats*) dan seluruh riwayat nilainya tersimpan utuh.
2. **Relasi `1 : 0..1` Opsional dibanding `1 : N`:**
   - **`courses → pretests`** (`UNIQUE course_id`): Memisahkan atribut pretest yang bersifat opsional dari tabel `courses` sehingga tidak ada banyak kolom `NULL` pada kelas yang tidak menyediakan pretest, sekaligus menjamin 1 kelas maksimal punya 1 definisi pretest.
   - **`orders → user_courses`** (`UNIQUE order_id`): Tidak semua order menghasilkan akses kelas (order yang masih `pending`, `failed`, atau `expired` tidak boleh memiliki baris di `user_courses`). Constraint `UNIQUE` memastikan 1 order lunas hanya memicu 1 enrollment.
3. **Mengapa `orders → payments` Dibuat `1 : N` (bukan `1 : 1`):**
   - Pada layar Figma `2.3 Ubah Metode`, pengguna dapat mengganti metode pembayaran (misalnya dari BCA VA ke Dana atau BRI VA) saat order masih menunggu pembayaran.
   - Dengan desain `1 : N`, setiap upaya pembayaran baru tersimpan sebagai baris terpisah di `payments`, sementara riwayat percobaan sebelumnya tetap utuh untuk keperluan rekonsiliasi dan audit finansial.
4. **Kebijakan Integritas Referensial (`RESTRICT` vs `CASCADE`):**
   - **`ON DELETE RESTRICT`** diterapkan pada relasi master/finansial (`course_categories`, `tutors`, `users → orders/user_courses`, `courses → orders/user_courses`, `orders → payments/user_courses`) agar penghapusan data induk secara tidak sengaja **diblokir** oleh MySQL apabila sudah memiliki transaksi, riwayat invoice, atau sertifikat.
   - **`ON DELETE CASCADE`** diterapkan pada data turunan struktural (`courses → course_modules → materials`, `courses → pretests`, `pretest_attempts`, `reviews`, dan `user_material_progress`) karena data anak tersebut tidak bermakna lagi jika induknya benar-benar dihapus.

---

## 2. Strategi Indexing Seluruh 13 Tabel (Bobot 10%)

Seluruh index di bawah ini dipetakan 1-to-1 ke skema SQL DDL pada **Step 5** (`sql/01_schema_videobelajar.sql`).

| Tabel | Nama Index | Kolom | Jenis Index | Alasan Pemilihan & Pola Query |
| --- | --- | --- | --- | --- |
| **`users`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Index bawaan InnoDB untuk pencarian user berdasarkan ID (`GET /api/users/:id`, `JOIN` dari tabel transaksi). |
| `users` | `uq_users_email` | `email` | UNIQUE | Mencegah duplikasi registrasi email sekaligus mempercepat query login (`WHERE email = ?`). |
| `users` | `uq_users_phone_number` | `phone_number` | UNIQUE | Mencegah satu nomor HP dipakai beberapa akun dan mempercepat validasi ketersediaan nomor saat registrasi/edit profil. |
| `users` | `uq_users_google_id` | `google_id` | UNIQUE | Mencegah duplikasi akun Google OAuth dan mempercepat lookup saat login dengan Google (`WHERE google_id = ?`). |
| `users` | `idx_users_role_verified` | `(role, is_verified)` | COMPOSITE | Mengoptimalkan filter manajemen pengguna di panel admin (`WHERE role = 'student' AND is_verified = 1`). |
| **`course_categories`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup cepat kategori berdasarkan PK saat `JOIN` dengan `courses`. |
| `course_categories` | `uq_course_categories_name` | `name` | UNIQUE | Menjamin tidak ada dua kategori bernama sama. |
| `course_categories` | `uq_course_categories_slug` | `slug` | UNIQUE | Mempercepat filter kategori berbasis URL SEO (`WHERE slug = 'desain'`). |
| **`tutors`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup cepat profil instruktur saat `JOIN` dari `courses`. |
| `tutors` | `idx_tutors_full_name` | `full_name` | SINGLE | Mempercepat pencarian tutor berdasarkan nama di katalog/panel admin. |
| `tutors` | `idx_tutors_company` | `company` | SINGLE | Mendukung filter/pengelompokan instruktur berdasarkan perusahaan asal. |
| **`courses`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup utama halaman detail kelas (`1.3 Detail Produk`) dan `JOIN` dari tabel anak. |
| `courses` | `uq_courses_slug` | `slug` | UNIQUE | Mempercepat pembukaan halaman detail lewat URL slug (`/courses/ui-ux-designer`) dan mencegah duplikat URL. |
| `courses` | `idx_courses_category_id` | `category_id` | SINGLE *(FK)* | Mengindeks FK `category_id` secara eksplisit (menghindari auto-index tersembunyi InnoDB) untuk mempercepat `JOIN courses ↔ course_categories` dan pengecekan `ON DELETE RESTRICT`. |
| `courses` | `idx_courses_tutor_id` | `tutor_id` | SINGLE *(FK)* | Mengoptimalkan `JOIN courses ↔ tutors` serta daftar kelas yang diajar seorang tutor. |
| `courses` | `idx_courses_status_category_price` | `(status, category_id, price)` | COMPOSITE | Mengoptimalkan query katalog `1.1 Beranda` & `1.2 Semua Produk`: filter kelas terbit + bidang studi + rentang/sorting harga (`WHERE status='published' AND category_id=? ORDER BY price`). |
| `courses` | `idx_courses_status_rating` | `(status, rating_avg)` | COMPOSITE | Mengoptimalkan pengurutan `Rating Tertinggi / Terendah` pada kelas yang berstatus `published`. |
| `courses` | `idx_courses_status_duration` | `(status, total_duration_minutes)` | COMPOSITE | Mengoptimalkan filter durasi di `1.2 Semua Produk` (`< 4 Jam`, `4–8 Jam`, `> 8 Jam`). |
| `courses` | `ft_courses_title_subtitle` | `(title, subtitle)` | FULLTEXT | Mempercepat fitur pencarian kata kunci `Cari Kelas` (`MATCH(title, subtitle) AGAINST (? IN BOOLEAN MODE)`) tanpa *full table scan* lambat seperti `LIKE '%kata%'`. |
| **`course_modules`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup modul saat `JOIN` ke `materials`. |
| `course_modules` | `uq_course_modules_course_sort` | `(course_id, sort_order)` | COMPOSITE UNIQUE | Mencegah dua modul memiliki nomor urut yang sama dalam satu kelas, sekaligus mengindeks FK `course_id` (*leftmost-prefix*) dan mempercepat `WHERE course_id=? ORDER BY sort_order`. |
| **`materials`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup unit materi saat user membuka video/rangkuman/quiz. |
| `materials` | `uq_materials_module_sort` | `(module_id, sort_order)` | COMPOSITE UNIQUE | Menjamin urutan materi unik di tiap modul, mengindeks FK `module_id`, dan mempercepat tampilan silabus terurut. |
| `materials` | `idx_materials_module_type` | `(module_id, material_type)` | COMPOSITE | Mempercepat agregasi jumlah video/dokumen/quiz per modul (`Kelas Ini Sudah Termasuk: 49 Video, 7 Dokumen` di `1.3 Detail Produk`). |
| **`pretests`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup pretest berdasarkan PK saat `JOIN` dari `pretest_attempts`. |
| `pretests` | `uq_pretests_course_id` | `course_id` | UNIQUE *(FK)* | Menegakkan aturan `1 : 0..1` per kelas sekaligus mempercepat lookup aturan pretest dari `course_id` (`4.2 Aturan`). |
| **`orders`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup transaksi untuk detail order & `JOIN` dari `payments`/`user_courses`. |
| `orders` | `uq_orders_invoice_number` | `invoice_number` | UNIQUE | Menjamin nomor invoice (`HEL/VI/10062023`) unik dan mempercepat pencarian invoice oleh user/admin. |
| `orders` | `idx_orders_course_id` | `course_id` | SINGLE *(FK)* | Mengoptimalkan `JOIN orders ↔ courses` dan laporan jumlah pesanan per kelas. |
| `orders` | `idx_orders_user_status_created` | `(user_id, status, created_at)` | COMPOSITE | Mengoptimalkan halaman `3.1 Pesanan`: filter tab status (`Semua`, `Menunggu`, `Berhasil`, `Gagal`) per user dan urutkan dari transaksi terbaru. |
| `orders` | `idx_orders_status_expired` | `(status, expired_at)` | COMPOSITE | Mempercepat *cron job* backend yang mengecek order `pending` yang sudah melewati batas countdown pembayaran (`WHERE status='pending' AND expired_at < NOW()`). |
| **`payments`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup baris pembayaran. |
| `payments` | `uq_payments_reference` | `payment_reference` | UNIQUE | Menjamin *idempotency* callback/webhook *payment gateway* agar tidak memproses pembayaran ganda. |
| `payments` | `idx_payments_order_status` | `(order_id, status)` | COMPOSITE | Mengindeks FK `order_id` sekaligus mempercepat pengecekan pembayaran aktif/sukses untuk suatu order (`2.2 Bayar` & `2.3 Ubah Metode`). |
| `payments` | `idx_payments_virtual_account` | `virtual_account_number` | SINGLE | Mempercepat pencocokan manual/otomatis saat pengguna membayar melalui nomor Virtual Account. |
| **`user_courses`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup enrollment saat `JOIN` ke `user_material_progress`. |
| `user_courses` | `uq_user_courses_user_course` | `(user_id, course_id)` | COMPOSITE UNIQUE | Mencegah duplikat enrollment untuk kelas yang sama sekaligus mengecek cepat apakah user sudah membeli kelas tertentu. |
| `user_courses` | `uq_user_courses_order_id` | `order_id` | UNIQUE *(FK)* | Menegakkan relasi `1 : 0..1` dari `orders` ke `user_courses`. |
| `user_courses` | `idx_user_courses_course_id` | `course_id` | SINGLE *(FK)* | Mempercepat perhitungan total peserta terdaftar per kelas (`JOIN user_courses ↔ courses`). |
| `user_courses` | `idx_user_courses_user_status` | `(user_id, status)` | COMPOSITE | Mengoptimalkan halaman `3.2 Kelas` pada filter tab `Semua Kelas`, `Sedang Berjalan`, dan `Selesai`. |
| **`reviews`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup ulasan berdasarkan PK. |
| `reviews` | `uq_reviews_user_course` | `(user_id, course_id)` | COMPOSITE UNIQUE | Memastikan satu user hanya dapat mengirim satu ulasan per kelas dan mengindeks FK `user_id`. |
| `reviews` | `idx_reviews_course_created` | `(course_id, created_at)` | COMPOSITE | Mengoptimalkan tampilan ulasan terbaru di halaman `1.3 Detail Produk` (`WHERE course_id=? ORDER BY created_at DESC`). |
| `reviews` | `idx_reviews_course_rating` | `(course_id, rating)` | COMPOSITE | Mempercepat filter ulasan per bintang (mis. tampilkan bintang 5) dan penghitungan distribusi rating. |
| **`pretest_attempts`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup hasil percobaan pretest berdasarkan PK. |
| `pretest_attempts` | `idx_pretest_attempts_pretest_id` | `pretest_id` | SINGLE *(FK)* | Mengoptimalkan `JOIN pretest_attempts ↔ pretests` dan analitik tingkat kelulusan pretest. |
| `pretest_attempts` | `idx_pretest_attempts_user_pretest_taken` | `(user_id, pretest_id, taken_at)` | COMPOSITE | Mengoptimalkan pengambilan riwayat & percobaan terakhir user pada suatu pretest (`4.7 Congrats` / `4.8 Try Again`). |
| **`user_material_progress`** | `PRIMARY` | `id` | PRIMARY *(Clustered)* | Lookup baris progres materi berdasarkan PK. |
| `user_material_progress` | `uq_user_material_progress_uc_mat` | `(user_course_id, material_id)` | COMPOSITE UNIQUE | Mencegah duplikasi catatan progres untuk materi yang sama pada satu enrollment sekaligus lookup cepat status centang satu materi. |
| `user_material_progress` | `idx_user_material_progress_material_id` | `material_id` | SINGLE *(FK)* | Mengoptimalkan pengecekan integritas FK saat `materials` dihapus/diubah dan analitik materi paling banyak diselesaikan. |
| `user_material_progress` | `idx_user_material_progress_uc_completed` | `(user_course_id, is_completed)` | COMPOSITE | Mempercepat penghitungan progres modul/materi selesai (`SELECT COUNT(*) WHERE user_course_id=? AND is_completed=1`) untuk bar progres `2/12` & `10/12`. |

---

## 3. Pertimbangan Tambahan Strategi Indexing

Mengacu pada petunjuk **Bagian 4 — Strategi Indexing** (`Template_Dokumentasi_Skema_Database_FSD20.docx`), perancangan index ini memperhatikan 4 prinsip berikut:

1. **Primary Key otomatis menjadi Clustered Index (InnoDB):** Pada engine InnoDB, seluruh baris data fisik disimpan terurut mengikuti kolom Primary Key (`id`). Oleh karena itu, pencarian berdasarkan `id` langsung mencapai lokasi data tanpa memerlukan index sekunder tambahan.
2. **Seluruh Foreign Key terindeks (eksplisit atau via kolom paling kiri composite index):** Semua kolom FK (`category_id`, `tutor_id`, `course_id`, `module_id`, `user_id`, `order_id`, `pretest_id`, `user_course_id`, `material_id`) dilindungi index sehingga proses `JOIN` dan pengecekan referential integrity saat `DELETE`/`UPDATE` pada tabel induk tidak memicu *full table scan*.
3. **Aturan *Leftmost-Prefix* pada Composite Index & penghindaran index redundan:**
   - Pada composite index, kolom filter kesamaan (`=`) selalu diletakkan di kiri sebelum kolom *range* (`<`, `>`, `BETWEEN`) atau pengurutan (`ORDER BY`), misalnya `(status, category_id, price)` dan `(user_id, status, created_at)`.
   - Tidak dibuat index tunggal tambahan pada kolom yang sudah menjadi **kolom paling kiri** sebuah `UNIQUE` atau `COMPOSITE` index (mis. `user_id` di `orders`, `user_courses`, `reviews`, dan `pretest_attempts` tidak diindeks ganda) sehingga menghemat memori dan mengurangi beban tulis.
4. **Evaluasi berkala dengan `EXPLAIN` / `EXPLAIN ANALYZE` & pencegahan *over-indexing*:** Setiap index mempercepat pembacaan (`SELECT`), tetapi menambah biaya pada operasi tulis (`INSERT`, `UPDATE`, `DELETE`) dan penggunaan disk. Setelah database berjalan di produksi, efektivitas tiap index wajib dievaluasi menggunakan `EXPLAIN ANALYZE` serta metrik `performance_schema.table_io_waits_summary_by_index_usage` untuk menyesuaikan atau menghapus index yang jarang terpakai.

---

> **Langkah Selanjutnya:** Setelah relasi (17 FK) dan strategi indexing seluruh 13 tabel ditetapkan, **Step 4** akan membuat visualisasi **Diagram ERD** lengkap dan terpisah (`erd/videobelajar_erd.drawio`, `.svg`, `.png`, dan `.pdf` — bobot penilaian **80%**).
