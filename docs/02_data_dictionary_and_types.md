# Kamus Data & Justifikasi Tipe Data per Kolom — VideoBelajar

Dokumen ini merupakan **Single Source of Truth** struktur kolom dan tipe data basis data **VideoBelajar (Edu Course)** pada **MySQL 8.0** (`InnoDB`, `utf8mb4` / `utf8mb4_unicode_ci`). Dokumen ini disusun untuk memenuhi:

- **Rubrik Penilaian Slide 9:** *Penjelasan Tipe Data (bobot 5%)* — setiap atribut dijelaskan tipe data, kapasitas penyimpanan, rentang nilai, efisiensi memori, serta kebutuhan skalabilitasnya.
- **Template Resmi Harisenin:** *Bagian 3 — Justifikasi Tipe Data per Kolom* pada `Template_Dokumentasi_Skema_Database_FSD20.docx`.

---

## Ringkasan Kapasitas Tipe Bilangan Bulat MySQL 8.0 (Acuan Perbandingan)

| Tipe Data | Ukuran | Rentang `UNSIGNED` | Penggunaan pada Skema Ini |
| --- | :-: | --- | --- |
| `TINYINT` | 1 byte | `0` s/d `255` | Boolean (`TINYINT(1)`), rating (`1–5`), persen diskon (`0–100`), nilai lulus (`0–100`) |
| `SMALLINT` | 2 byte | `0` s/d `65.535` | PK `course_categories`, durasi menit, urutan modul/materi, jumlah soal/materi |
| `INT` | 4 byte | `0` s/d `4.294.967.295` | PK `tutors`, `review_count`, `last_watched_seconds` |
| `BIGINT` | 8 byte | `0` s/d `18,4 × 10¹⁸` | PK tabel transaksional & berpertumbuhan tinggi (`users`, `courses`, `orders`, dll.) |

---

### 1. Tabel: `users` *(Entitas Slide 5: User)*
Menyimpan akun pengguna untuk autentikasi lokal maupun Google OAuth, profil diri, nomor HP, peran otorisasi, dan status verifikasi.

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Tabel pengguna tumbuh terus seiring akuisisi siswa. `BIGINT UNSIGNED` (8 byte) menjamin kapasitas hingga ~18,4 kuintiliun baris dan selaras dengan kebutuhan skalabilitas jangka panjang dibanding `INT` (4 byte) yang berpotensi habis pada platform berskala besar. `UNSIGNED` menghilangkan rentang negatif yang tidak dipakai untuk ID. |
| `full_name` | `VARCHAR(100)` | `NOT NULL` | Panjang nama lengkap realistis umumnya 10–60 karakter; batas 100 karakter cukup menampung nama panjang beserta gelar tanpa memboroskan ruang karena `VARCHAR` menyimpan panjang dinamis. |
| `email` | `VARCHAR(150)` | `NOT NULL`, `UNIQUE` | Standar praktis email modern berada di bawah 100–150 karakter. Lebih hemat untuk index `UNIQUE` dibanding `VARCHAR(255)` atau `TEXT` (tidak bisa diindeks penuh tanpa prefix pada InnoDB). |
| `password_hash` | `VARCHAR(255)` | `NULL` | Hash `bcrypt` (60 karakter) atau `argon2` (~100–130 karakter) membutuhkan ruang fleksibel hingga 255 karakter agar aman jika algoritma hashing di-upgrade di masa depan. Dibuat `NULL` untuk mendukung login via Google OAuth yang tidak memiliki password lokal. |
| `google_id` | `VARCHAR(100)` | `NULL`, `UNIQUE` | Subject ID Google OAuth berupa string numerik ~21 digit (bukan integer untuk perhitungan); batas 100 karakter aman untuk perubahan format provider. `NULL` bagi akun yang mendaftar manual dengan email/password. |
| `phone_country_code` | `VARCHAR(6)` | `NOT NULL`, `DEFAULT '+62'` | Kode negara telepon internasional (E.164) maksimal `+` diikuti 3–4 digit (mis. `+62`, `+60`, `+65`, `+1868`). `VARCHAR(6)` sangat hemat dan lebih tepat daripada `INT` karena harus mempertahankan tanda `+` dan angka nol jika ada. |
| `phone_number` | `VARCHAR(20)` | `NOT NULL`, `UNIQUE` | Standar internasional E.164 maksimal 15 digit; batas 20 memberi ruang cadangan. Wajib `VARCHAR` (bukan `BIGINT`) agar leading zero (`0812...`) tidak hilang dan tidak diperlukan operasi aritmetika. |
| `gender` | `ENUM('male','female','other')` | `NULL` | Domain pilihan jenis kelamin bersifat tetap dan terbatas. `ENUM` hanya memakai 1 byte per baris dan memvalidasi nilai langsung di level database, jauh lebih hemat dibanding `VARCHAR(20)`. |
| `avatar_url` | `VARCHAR(255)` | `NULL` | Menyimpan path/URL objek gambar (mis. CDN/S3/lokal), bukan file biner `BLOB`, agar ukuran tabel tetap ringan dan query cepat. `255` karakter cukup untuk URL standar dan aman diindeks. |
| `role` | `ENUM('student','admin')` | `NOT NULL`, `DEFAULT 'student'` | Pilihan peran otorisasi terbatas. `ENUM` (1 byte) menjamin konsistensi nilai tanpa perlu join ke tabel lookup tambahan untuk skema saat ini. |
| `is_verified` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 0` | Di MySQL, `BOOLEAN` secara internal dipetakan ke `TINYINT(1)` (1 byte, nilai `0`/`1`). Jauh lebih efisien daripada `VARCHAR('true'/'false')`. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Menyimpan audit waktu pembuatan akun dalam format UTC (4 byte, hemat 4 byte dibanding `DATETIME`). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Memperbarui waktu modifikasi baris secara otomatis di level RDBMS setiap kali profil diubah (4 byte). |

---

### 2. Tabel: `course_categories` *(Entitas Slide 5: Kategori Kelas)*
Master kategori/bidang studi kelas (mis. *Digital & Teknologi*, *Pemasaran*, *Manajemen Bisnis*, *Pengembangan Diri*, *Desain*) untuk navigasi tab, breadcrumb, dan filter.

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `SMALLINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Jumlah kategori kelas sangat kecil (puluhan hingga ratusan). `SMALLINT UNSIGNED` (2 byte, maks `65.535`) menghemat **6 byte per baris** dibanding `BIGINT` — penghematan berlipat saat direferensikan sebagai FK dan index di tabel `courses`. |
| `name` | `VARCHAR(80)` | `NOT NULL`, `UNIQUE` | Nama kategori ringkas (mis. `Digital & Teknologi`). Batas 80 karakter memadai tanpa overhead ruang berlebih dibanding `VARCHAR(255)`. |
| `slug` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` | Digunakan untuk URL SEO-friendly (`/courses?category=digital-teknologi`). Sedikit lebih panjang dari `name` untuk mengantisipasi karakter pemisah `-` dan transliterasi simbol. |
| `description` | `TEXT` | `NULL` | Deskripsi kategori bersifat opsional dan dapat berupa paragraf panjang sehingga `TEXT` lebih fleksibel daripada `VARCHAR(255)`. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu penambahan kategori (4 byte, UTC). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu pembaruan terakhir kategori secara otomatis (4 byte). |

---

### 3. Tabel: `tutors` *(Entitas Slide 5: Tutor)*
Master data instruktur profesional yang mengampu kelas VideoBelajar, mencakup nama, jabatan, perusahaan, bio pengalaman, dan foto avatar.

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `INT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Pertumbuhan jumlah instruktur jauh lebih lambat dibanding pengguna/order. `INT UNSIGNED` (4 byte, kapasitas ~4,29 miliar) sudah sangat lega sekaligus menghemat **4 byte per baris** dibanding `BIGINT`. |
| `full_name` | `VARCHAR(100)` | `NOT NULL` | Cukup menampung nama lengkap tutor beserta gelar profesional. |
| `job_title` | `VARCHAR(100)` | `NOT NULL` | Menyimpan jabatan seperti *Senior Talent Acquisition* atau *Senior Accountant*. |
| `company` | `VARCHAR(100)` | `NOT NULL` | Menyimpan nama instansi/perusahaan tempat tutor bekerja (mis. *WingsGroup*, *Gojek*). |
| `bio` | `TEXT` | `NULL` | Riwayat pengalaman tutor pada halaman `1.3 Detail Produk` dapat terdiri dari beberapa paragraf panjang sehingga tepat memakai `TEXT`. |
| `avatar_url` | `VARCHAR(255)` | `NULL` | URL foto profil instruktur di penyimpanan objek/CDN (bukan `BLOB`) agar query join ke daftar kelas tetap ringan. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pembuatan profil tutor (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu perubahan profil tutor secara otomatis (4 byte). |

---

### 4. Tabel: `courses` *(Entitas Slide 5: Produk/Kelas)*
Tabel inti katalog kelas yang menyimpan relasi ke kategori & tutor, detail konten, harga normal/diskon, fasilitas kelas, agregat rating, dan status publikasi.

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Entitas bisnis inti yang menjadi target FK di banyak tabel (`course_modules`, `pretests`, `orders`, `user_courses`, `reviews`). `BIGINT UNSIGNED` (8 byte) menjamin ruang ekspansi jangka panjang dan seragam dengan tabel transaksional. |
| `category_id` | `SMALLINT UNSIGNED` | FK → `course_categories.id`, `NOT NULL` | **Wajib identik** dengan PK `course_categories.id` (`SMALLINT UNSIGNED`, 2 byte) agar constraint Foreign Key InnoDB valid tanpa error `errno 150`. |
| `tutor_id` | `INT UNSIGNED` | FK → `tutors.id`, `NOT NULL` | **Wajib identik** dengan PK `tutors.id` (`INT UNSIGNED`, 4 byte) untuk menjamin kompatibilitas Foreign Key InnoDB. |
| `title` | `VARCHAR(150)` | `NOT NULL` | Judul kelas di Figma cukup deskriptif (mis. *Gapai Karier Impianmu sebagai Seorang UI/UX Designer & Product Manager.*). Batas 150 karakter menampung judul penuh sekaligus efisien untuk `FULLTEXT` dan index pencarian. |
| `slug` | `VARCHAR(180)` | `NOT NULL`, `UNIQUE` | Identifier URL ramah SEO yang berasal dari `title` ditambah potensi akhiran unik jika ada judul mirip. |
| `subtitle` | `VARCHAR(255)` | `NULL` | Ringkasan singkat 1–2 baris yang tampil di kartu kelas (`1.1 Beranda` & `1.2 Semua Produk`). |
| `description` | `TEXT` | `NOT NULL` | Deskripsi lengkap silabus/tujuan belajar pada halaman `1.3 Detail Produk` bisa melebihi 255 karakter sehingga wajib `TEXT`. |
| `thumbnail_url` | `VARCHAR(255)` | `NULL` | Menyimpan path/URL gambar thumbnail kelas tanpa membebani tabel dengan data biner gambar. |
| `price` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (price >= 0)` | Data finansial **wajib `DECIMAL`** (presisi eksak desimal), **bukan `FLOAT`/`DOUBLE`** yang rentan *floating-point rounding error*. Presisi `(12,2)` menampung hingga `Rp 9.999.999.999,99` (~10 miliar rupiah). |
| `discount_price` | `DECIMAL(12,2)` | `NULL`, `CHECK (discount_price >= 0)` | Sama seperti `price` agar konsisten secara finansial. Bernilai `NULL` jika kelas tidak sedang diskon. |
| `discount_percent` | `TINYINT UNSIGNED` | `NOT NULL`, `DEFAULT 0`, `CHECK (discount_percent <= 100)` | Persentase diskon hanya bernilai bulat `0–100`. `TINYINT UNSIGNED` (1 byte, maks `255`) sangat efisien dibanding `INT` (4 byte). |
| `language` | `VARCHAR(50)` | `NOT NULL`, `DEFAULT 'Bahasa Indonesia'` | Menyimpan bahasa pengantar (mis. `Bahasa Indonesia`, `English`). `VARCHAR(50)` cukup fleksibel untuk mendukung multi-bahasa di masa depan dibanding `ENUM` yang kaku. |
| `total_duration_minutes` | `SMALLINT UNSIGNED` | `NOT NULL`, `DEFAULT 0` | Rentang hingga `65.535` menit (~1.092 jam), lebih dari cukup untuk kursus video daring (di Figma contohnya `360 Menit` = 6 jam) dan hemat 2 byte vs `INT`. |
| `has_certificate` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 1` | Flag fasilitas sertifikat (`1` = ya, `0` = tidak), cukup 1 byte. |
| `has_pretest` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 1` | Flag fasilitas pretest, cukup 1 byte. |
| `has_final_exam` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 1` | Flag fasilitas ujian akhir, cukup 1 byte. |
| `rating_avg` | `DECIMAL(3,2)` | `NOT NULL`, `DEFAULT 0.00`, `CHECK (rating_avg <= 5.00)` | Skor rating rata-rata (mis. `3.50`, `4.85`) memerlukan presisi pasti 2 digit di belakang koma pada rentang `0.00–5.00`. `DECIMAL(3,2)` hanya 2 byte dan bebas pembulatan biner. |
| `review_count` | `INT UNSIGNED` | `NOT NULL`, `DEFAULT 0` | Menyimpan total ulasan kelas (denormalisasi terkendali agar pengurutan & kartu katalog cepat tanpa `COUNT(*)` berat). `INT UNSIGNED` cukup hingga ~4,29 miliar ulasan. |
| `status` | `ENUM('draft','published','archived')` | `NOT NULL`, `DEFAULT 'published'` | Status siklus hidup kelas bersifat terbatas. `ENUM` (1 byte) mencegah salah ketik status dan mempercepat filter katalog publik (`WHERE status = 'published'`). |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pembuatan kelas (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu pembaruan terakhir kelas (4 byte). |

---

### 5. Tabel: `course_modules` *(Entitas Slide 5: Modul Kelas)*
Mengelompokkan materi pembelajaran ke dalam bab/modul yang terurut di dalam setiap kelas (tampil sebagai *accordion* pada `1.3 Detail Produk` dan sidebar `Daftar Modul` di ruang belajar).

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Jumlah modul adalah kelipatan dari total kelas (puluhan modul per kelas) sehingga `BIGINT UNSIGNED` aman untuk pertumbuhan jangka panjang dan konsisten dengan `materials.module_id`. |
| `course_id` | `BIGINT UNSIGNED` | FK → `courses.id`, `NOT NULL` | Wajib sama dengan tipe PK `courses.id` (`BIGINT UNSIGNED`) untuk integritas Foreign Key InnoDB. |
| `title` | `VARCHAR(150)` | `NOT NULL` | Judul bab/modul (mis. *Introduction to Course 1: Foundations of User Experience Design*) umumnya 30–120 karakter; batas 150 karakter cukup lega. |
| `description` | `TEXT` | `NULL` | Ringkasan tujuan pembelajaran per modul bersifat opsional dan dapat panjang. |
| `sort_order` | `SMALLINT UNSIGNED` | `NOT NULL` | Nomor urut modul di dalam satu kelas (maks `65.535`). Jauh lebih hemat (2 byte) dibanding `INT` (4 byte) karena satu kelas tidak mungkin memiliki lebih dari puluhan ribu modul. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pembuatan modul (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu perubahan modul (4 byte). |

---

### 6. Tabel: `materials` *(Entitas Slide 5: Material — Rangkuman, Video, Quiz)*
Menyimpan unit konten belajar di dalam setiap modul dengan dukungan 3 jenis materi (`video`, `summary`, `quiz`).

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Tabel ini berkembang paling cepat di domain katalog (satu kelas dapat memiliki 40–100+ materi video/dokumen/quiz). `BIGINT UNSIGNED` sangat tepat untuk skalabilitas. |
| `module_id` | `BIGINT UNSIGNED` | FK → `course_modules.id`, `NOT NULL` | Cocok dengan PK `course_modules.id` (`BIGINT UNSIGNED`). |
| `title` | `VARCHAR(150)` | `NOT NULL` | Judul unit materi (mis. *The basics of user experience design* atau *Rangkuman: Introduction to HR*). |
| `material_type` | `ENUM('video','summary','quiz')` | `NOT NULL` | Tipe materi sesuai Slide 5 & Figma bersifat tetap 3 nilai. `ENUM` (1 byte) menjamin hanya jenis yang valid yang masuk ke database. |
| `content_url` | `VARCHAR(255)` | `NULL` | URL stream video (HLS/MP4/YouTube) atau URL file PDF rangkuman (`Download Rangkuman`). `NULL` bila konten bertipe `quiz` atau berupa teks langsung. |
| `summary_text` | `TEXT` | `NULL` | Catatan/rangkuman tertulis di halaman `4.10 Rangkuman` yang dapat panjang sehingga membutuhkan `TEXT`. |
| `duration_minutes` | `SMALLINT UNSIGNED` | `NOT NULL`, `DEFAULT 0` | Durasi satu video/bacaan dalam menit (contoh Figma: `12 Menit`). Kapasitas `65.535` menit jauh melampaui kebutuhan per unit materi dan hemat 2 byte vs `INT`. |
| `question_count` | `SMALLINT UNSIGNED` | `NOT NULL`, `DEFAULT 0` | Jumlah pertanyaan untuk materi bertipe `quiz` (contoh Figma: `10 Pertanyaan`). `SMALLINT UNSIGNED` cukup hingga `65.535` soal. |
| `passing_score` | `TINYINT UNSIGNED` | `NULL`, `CHECK (passing_score <= 100)` | Syarat nilai kelulusan quiz (0–100). `TINYINT UNSIGNED` (1 byte) tepat dan efisien; `NULL` untuk tipe `video` dan `summary`. |
| `sort_order` | `SMALLINT UNSIGNED` | `NOT NULL` | Menentukan urutan tampil materi di dalam modul (2 byte). |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu penambahan materi (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu perubahan materi (4 byte). |

---

### 7. Tabel: `pretests` *(Entitas Slide 5: Pretest)*
Menyimpan definisi master aturan pretest untuk setiap kelas (judul, aturan di `4.2 Aturan`, durasi ujian, syarat lulus, dan struktur soal).

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Konsisten dengan standar PK entitas utama dan siap dirujuk oleh `pretest_attempts.pretest_id`. |
| `course_id` | `BIGINT UNSIGNED` | FK → `courses.id`, `NOT NULL`, `UNIQUE` | Identik dengan PK `courses.id`. Constraint **`UNIQUE`** menegakkan aturan relasi **1 : 1** bahwa satu kelas hanya memiliki satu definisi pretest. |
| `title` | `VARCHAR(150)` | `NOT NULL` | Judul pretest (mis. *Pre-Test: Introduction to HR*). |
| `rules_description` | `TEXT` | `NOT NULL` | Teks panduan/aturan pengerjaan pretest di layar `4.2 Aturan` bisa berupa beberapa paragraf sehingga tepat menggunakan `TEXT`. |
| `duration_minutes` | `SMALLINT UNSIGNED` | `NOT NULL`, `DEFAULT 5` | Durasi ujian dalam menit (contoh Figma: `5 Menit`). `SMALLINT UNSIGNED` (2 byte) menampung hingga `65.535` menit dengan aman. |
| `total_questions` | `SMALLINT UNSIGNED` | `NOT NULL`, `DEFAULT 10` | Jumlah soal pretest (contoh Figma: `10 Pertanyaan`), cukup hingga `65.535` soal. |
| `passing_score` | `TINYINT UNSIGNED` | `NULL`, `CHECK (passing_score <= 100)` | Ambang batas nilai lulus (`0–100`). Di Figma pretest tertulis *"Syarat Nilai Kelulusan: -"*, sehingga dibuat `NULL` agar mendukung pretest tanpa ambang lulus maupun yang mensyaratkan nilai minimum. |
| `questions_payload` | `JSON` | `NULL` | MySQL 8.0 memiliki tipe `JSON` native yang otomatis memvalidasi sintaks JSON dan menghemat ruang secara biner dibanding menyimpan string mentah di `TEXT`. Praktis untuk daftar pertanyaan & opsi jawaban pretest yang belum perlu dipecah menjadi tabel bank soal terpisah pada tahap ini. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pembuatan pretest (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu pembaruan aturan/soal pretest (4 byte). |

---

### 8. Tabel: `orders` *(Entitas Slide 5: Order)*
Header transaksi pembelian kelas oleh pengguna, menyimpan nomor invoice, *snapshot* harga saat transaksi, biaya admin, total tagihan, status pesanan, dan batas waktu pembayaran.

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Tabel transaksi akan terus bertambah tanpa batas seiring penjualan kelas. `BIGINT UNSIGNED` (8 byte) mencegah risiko *integer overflow*. |
| `user_id` | `BIGINT UNSIGNED` | FK → `users.id`, `NOT NULL` | Wajib identik dengan PK `users.id` (`BIGINT UNSIGNED`). |
| `course_id` | `BIGINT UNSIGNED` | FK → `courses.id`, `NOT NULL` | Wajib identik dengan PK `courses.id` (`BIGINT UNSIGNED`). |
| `invoice_number` | `VARCHAR(50)` | `NOT NULL`, `UNIQUE` | Format invoice di Figma bersifat alfanumerik (mis. `HEL/VI/10062023`). `VARCHAR(50)` menampung format panjang & suffix unik serta efisien diindeks `UNIQUE`. |
| `course_price` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (course_price >= 0)` | Menyimpan **snapshot** harga kelas saat order dibuat (agar riwayat invoice tidak berubah meski harga katalog diubah nanti). Wajib `DECIMAL(12,2)` untuk presisi uang eksak. |
| `admin_fee` | `DECIMAL(12,2)` | `NOT NULL`, `DEFAULT 0.00`, `CHECK (admin_fee >= 0)` | Biaya admin transaksi (contoh Figma: `Rp 7.000`). Wajib `DECIMAL(12,2)` agar penjumlahan `course_price + admin_fee = total_amount` selalu akurat hingga sen. |
| `total_amount` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (total_amount >= 0)` | Total tagihan akhir dalam `DECIMAL(12,2)` bebas error pembulatan `FLOAT`/`DOUBLE`. |
| `status` | `ENUM('pending','paid','failed','expired','cancelled')` | `NOT NULL`, `DEFAULT 'pending'` | Mencakup tab filter Figma (`Menunggu/Belum Bayar`, `Berhasil`, `Gagal`) ditambah `expired` dan `cancelled` untuk kesiapan alur backend nyata. `ENUM` hanya 1 byte dan menjaga validitas nilai. |
| `expired_at` | `DATETIME` | `NOT NULL` | Batas waktu pembayaran (countdown pada `2.2 Bayar`). Memakai **`DATETIME`** (8 byte) agar bebas dari batas *Year 2038 problem* milik `TIMESTAMP` dan menyimpan tanggal/jam jadwal bisnis secara eksplisit. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pembuatan pesanan dalam UTC (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu perubahan status pesanan otomatis (4 byte). |

---

### 9. Tabel: `payments` *(Entitas Slide 5: Pembayaran)*
Mencatat detail upaya pembayaran untuk sebuah order (mendukung skenario user mengganti metode bayar pada `2.3 Ubah Metode`, sehingga relasinya `1 : N` terhadap `orders`).

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Volume baris ≥ jumlah `orders` (karena satu order bisa memiliki percobaan ganti metode bayar), sehingga `BIGINT UNSIGNED` wajib untuk jangka panjang. |
| `order_id` | `BIGINT UNSIGNED` | FK → `orders.id`, `NOT NULL` | Cocok dengan PK `orders.id` (`BIGINT UNSIGNED`). |
| `payment_category` | `ENUM('bank_transfer','e_wallet','credit_debit_card')` | `NOT NULL` | Sesuai persis 3 kategori metode pembayaran pada Figma `2.1 Metode` (*Transfer Bank*, *E-Wallet*, *Kartu Kredit/Debit*). Hemat 1 byte dan tervalidasi otomatis. |
| `payment_provider` | `VARCHAR(50)` | `NOT NULL` | Menyimpan nama kanal seperti `BCA`, `BNI`, `BRI`, `Mandiri`, `Dana`, `OVO`, `LinkAja`, `ShopeePay`, `Visa`, `Mastercard`, `JCB`. Memakai `VARCHAR(50)` (bukan `ENUM`) agar mudah menambah bank/e-wallet baru tanpa `ALTER TABLE`. |
| `virtual_account_number` | `VARCHAR(50)` | `NULL` | Nomor VA di Figma (mis. `11739 081234567890`) **wajib string** (`VARCHAR`), bukan `BIGINT`, agar leading zero/spasi/prefix bank terjaga. `NULL` untuk pembayaran non-VA seperti kartu kredit/e-wallet tertentu. |
| `payment_reference` | `VARCHAR(100)` | `NULL`, `UNIQUE` | ID referensi unik dari *payment gateway* (mis. Midtrans/Xendit) untuk keperluan rekonsiliasi & *idempotency webhook*. |
| `amount` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (amount >= 0)` | Nominal pembayaran dengan presisi eksak finansial (`DECIMAL(12,2)`). |
| `status` | `ENUM('pending','success','failed','expired')` | `NOT NULL`, `DEFAULT 'pending'` | Domain status pembayaran tetap 4 nilai (1 byte, tervalidasi). |
| `paid_at` | `DATETIME` | `NULL` | Waktu penyelesaian pembayaran (`Waktu Pembayaran: 10 Juni 2023, 14.17` di `3.1 Pesanan`). `DATETIME` bebas batas tahun 2038 dan `NULL` selama belum dibayar. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pembuatan instruksi pembayaran (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu pembaruan status pembayaran (4 byte). |

---

### 10. Tabel: `user_courses` *(Entitas Slide 5: Kelas Saya)*
Tabel kepemilikan (*enrollment*) yang terbentuk setelah pembayaran berhasil. Menyimpan ringkasan progres belajar, status kelulusan kelas, dan URL sertifikat.

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Jumlah enrollment bertambah seiring transaksi berhasil; `BIGINT UNSIGNED` konsisten dengan FK di `user_material_progress`. |
| `user_id` | `BIGINT UNSIGNED` | FK → `users.id`, `NOT NULL` | Cocok dengan PK `users.id`. Bersama `course_id` membentuk `UNIQUE (user_id, course_id)` agar satu user tidak memiliki duplikat enrollment untuk kelas yang sama. |
| `course_id` | `BIGINT UNSIGNED` | FK → `courses.id`, `NOT NULL` | Cocok dengan PK `courses.id`. |
| `order_id` | `BIGINT UNSIGNED` | FK → `orders.id`, `NOT NULL`, `UNIQUE` | Menunjukkan order pemicu akses kelas. Constraint **`UNIQUE`** menegakkan relasi **1 : 1** bahwa satu order yang dibayar hanya menerbitkan satu akses kelas. |
| `completed_materials_count` | `SMALLINT UNSIGNED` | `NOT NULL`, `DEFAULT 0` | Menyimpan cache angka materi selesai (mis. `2`, `10`, `12` di `3.2 Kelas` dan header `10/12`). `SMALLINT UNSIGNED` (2 byte) cukup hingga `65.535` materi. |
| `total_materials_count` | `SMALLINT UNSIGNED` | `NOT NULL`, `DEFAULT 0` | Menyimpan total materi pada kelas tersebut untuk perhitungan progres cepat tanpa join/count berulang (2 byte). |
| `progress_percent` | `DECIMAL(5,2)` | `NOT NULL`, `DEFAULT 0.00`, `CHECK (progress_percent <= 100.00)` | Persentase progres (mis. `28.00`, `66.67`, `100.00`). `DECIMAL(5,2)` (3 byte) menampung tepat hingga `999.99` dengan presisi desimal konsisten. |
| `status` | `ENUM('in_progress','completed')` | `NOT NULL`, `DEFAULT 'in_progress'` | Sesuai persis tab filter di `3.2 Kelas` (`Sedang Berjalan`, `Selesai`). Hanya 1 byte. |
| `certificate_url` | `VARCHAR(255)` | `NULL` | Path/URL file PDF sertifikat (`4.12 Sertifikat`). `NULL` selama kelas belum selesai 100%. |
| `certificate_issued_at` | `DATETIME` | `NULL` | Tanggal/jam penerbitan sertifikat resmi. `DATETIME` aman jangka panjang (> tahun 2038). |
| `enrolled_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Waktu user resmi terdaftar di kelas (4 byte). |
| `completed_at` | `DATETIME` | `NULL` | Waktu user menuntaskan 100% materi kelas; `NULL` jika masih `in_progress`. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pembuatan baris enrollment (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu pembaruan progres terakhir (4 byte). |

---

### 11. Tabel: `reviews` *(Entitas Slide 5: Review)*
Menyimpan rating bintang (1–5) dan ulasan teks pengguna terhadap kelas yang telah diikuti (modal `4.9 Review` & tampilan `1.3 Detail Produk`).

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Konsisten dengan standar PK entitas berpertumbuhan tinggi. |
| `user_id` | `BIGINT UNSIGNED` | FK → `users.id`, `NOT NULL` | Identik dengan PK `users.id`. Dipasangkan dengan `course_id` dalam `UNIQUE (user_id, course_id)` agar 1 user hanya memberi 1 ulasan per kelas. |
| `course_id` | `BIGINT UNSIGNED` | FK → `courses.id`, `NOT NULL` | Identik dengan PK `courses.id`. |
| `rating` | `TINYINT UNSIGNED` | `NOT NULL`, `CHECK (rating BETWEEN 1 AND 5)` | Nilai bintang hanya bulat `1–5`. `TINYINT UNSIGNED` (1 byte) jauh lebih hemat dibanding `INT` (4 byte) dan dibatasi `CHECK` constraint agar tidak mungkin bernilai `0` atau `> 5`. |
| `comment` | `TEXT` | `NULL` | Ulasan alumni dapat berupa komentar singkat maupun panjang sehingga memerlukan `TEXT` (mendukung emoji via `utf8mb4`). Opsional bila user hanya memberi rating bintang. |
| `batch_label` | `VARCHAR(50)` | `NULL` | Menampilkan keterangan angkatan seperti `Alumni Batch 2` atau `Alumni Batch 4` di `1.3 Detail Produk`. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pengiriman ulasan (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu penyuntingan ulasan (4 byte). |

---

### 12. Tabel: `pretest_attempts` *(Tabel Pendukung 3NF — Riwayat Hasil Pretest)*
Memisahkan riwayat percobaan & skor pretest pengguna (`4.7 Congrats`, `4.8 Try Again`) dari definisi aturan master pada tabel `pretests` agar bebas redundansi 3NF.

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | Satu user dapat mencoba pretest lebih dari sekali (`Try Again`), sehingga pertumbuhan tabel ini tinggi. |
| `user_id` | `BIGINT UNSIGNED` | FK → `users.id`, `NOT NULL` | Cocok dengan PK `users.id` (`BIGINT UNSIGNED`). |
| `pretest_id` | `BIGINT UNSIGNED` | FK → `pretests.id`, `NOT NULL` | Cocok dengan PK `pretests.id` (`BIGINT UNSIGNED`). |
| `score` | `DECIMAL(5,2)` | `NOT NULL`, `CHECK (score >= 0 AND score <= 100.00)` | Skor akhir (mis. `100.00`, `66.67`). Memakai `DECIMAL(5,2)` agar akurat hingga 2 desimal dan dibatasi rentang valid `0–100`. |
| `total_questions` | `SMALLINT UNSIGNED` | `NOT NULL` | Menyimpan snapshot jumlah soal saat pengerjaan (2 byte), sehingga histori nilai tetap akurat meski jumlah soal di `pretests` berubah di kemudian hari. |
| `correct_count` | `SMALLINT UNSIGNED` | `NOT NULL` | Jumlah jawaban benar (contoh Figma: `10`). Hemat 2 byte vs `INT`. |
| `wrong_count` | `SMALLINT UNSIGNED` | `NOT NULL` | Jumlah jawaban salah (contoh Figma: `0`). Hemat 2 byte vs `INT`. |
| `is_passed` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 1` | Menentukan apakah hasil masuk kategori `4.7 Congrats` (`1`) atau `4.8 Try Again` (`0`). Cukup 1 byte. |
| `taken_at` | `DATETIME` | `NOT NULL` | Menampilkan `Tanggal Pretest` (contoh Figma: `23 September 2022, 10:20 AM`). `DATETIME` bebas batas tahun 2038. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu pencatatan hasil (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu pembaruan terakhir (4 byte). |

---

### 13. Tabel: `user_material_progress` *(Tabel Pendukung 3NF — Progres Penyelesaian Material)*
Tabel junction/pivot yang mencatat status selesai (centang hijau di `4.1`–`4.10`), nilai quiz, dan posisi detik tontonan terakhir untuk setiap pasangan enrollment (`user_courses`) dan materi (`materials`).

| Kolom | Tipe Data (MySQL 8.0) | Key / Constraint | Justifikasi Pemilihan Tipe Data |
| --- | --- | --- | --- |
| `id` | `BIGINT UNSIGNED` | PK, `AUTO_INCREMENT`, `NOT NULL` | **Tabel dengan volume baris terbesar** (jumlah enrollment × jumlah materi per kelas, bisa jutaan baris). `BIGINT UNSIGNED` wajib dipakai untuk mencegah *overflow*. |
| `user_course_id` | `BIGINT UNSIGNED` | FK → `user_courses.id`, `NOT NULL` | Cocok dengan PK `user_courses.id`. Bersama `material_id` membentuk `UNIQUE (user_course_id, material_id)` agar tidak ada catatan progres ganda. |
| `material_id` | `BIGINT UNSIGNED` | FK → `materials.id`, `NOT NULL` | Cocok dengan PK `materials.id`. |
| `is_completed` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 0` | Menandai status centang hijau pada sidebar `Daftar Modul` (`1` = selesai, `0` = belum). Sangat hemat (1 byte) pada tabel berjuta baris. |
| `quiz_score` | `DECIMAL(5,2)` | `NULL`, `CHECK (quiz_score >= 0 AND quiz_score <= 100.00)` | Skor jika materi bertipe `quiz` (presisi 2 desimal, rentang `0–100`). Bernilai `NULL` untuk `video` dan `summary`. |
| `last_watched_seconds` | `INT UNSIGNED` | `NOT NULL`, `DEFAULT 0` | Menyimpan posisi detik terakhir pemutar video untuk fitur *resume playback*. `INT UNSIGNED` (4 byte, maks ~4,29 miliar detik) aman untuk video berdurasi panjang apa pun (jauh lebih aman daripada `SMALLINT` yang hanya ~18 jam). |
| `completed_at` | `DATETIME` | `NULL` | Timestamp saat materi ditandai selesai; `NULL` jika belum selesai. |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Audit waktu record progres pertama dibuat (4 byte). |
| `updated_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Audit waktu interaksi terakhir user pada materi tersebut (4 byte). |

---

## Prinsip Umum Pemilihan Tipe Data

Mengacu pada petunjuk **Bagian 3 — Justifikasi Tipe Data per Kolom** (`Template_Dokumentasi_Skema_Database_FSD20.docx`), skema ini memegang 6 prinsip utama:

1. ***Right-sizing* bilangan bulat + `UNSIGNED`:** Tidak semua kolom angka dipaksa memakai `INT` atau `BIGINT`. Digunakan `TINYINT` (1B) untuk flag/persen/rating, `SMALLINT` (2B) untuk master kecil & durasi menit, `INT` (4B) untuk `tutors`/counter/detik video, dan `BIGINT` (8B) khusus tabel transaksional berpertumbuhan tinggi. Penambahan `UNSIGNED` menggandakan rentang positif karena ID, harga, durasi, dan counter tidak pernah negatif.
2. **Presisi finansial & metrik wajib `DECIMAL`:** Seluruh nilai uang (`price`, `discount_price`, `course_price`, `admin_fee`, `total_amount`, `amount`) menggunakan `DECIMAL(12,2)`, sedangkan rating dan persentase/skor menggunakan `DECIMAL(3,2)` atau `DECIMAL(5,2)` — **bukan `FLOAT`/`DOUBLE`** yang menimbulkan galat pembulatan biner pada operasi penjumlahan & pelaporan.
3. **`VARCHAR(N)` untuk teks terukur vs `TEXT` untuk narasi panjang:** Kolom yang sering diindeks, difilter, atau berbatas jelas (email, slug, kode negara, nomor HP, nomor VA, invoice, URL) memakai `VARCHAR(N)` sesuai kebutuhan realistis. Teks deskripsi/bio/ulasan/aturan yang panjangnya tak pasti memakai `TEXT`.
4. **`ENUM` hanya untuk domain tertutup & stabil:** Status pesanan, status pembayaran, status kelas, kategori metode bayar, jenis materi, dan role memakai `ENUM` (1 byte + validasi bawaan DB). Untuk daftar yang dinamis seperti `payment_provider` (bank/e-wallet baru), dipilih `VARCHAR(50)` agar tidak memerlukan `ALTER TABLE`.
5. **Pemisahan `TIMESTAMP` (audit) vs `DATETIME` (waktu bisnis):** Kolom audit teknis (`created_at`, `updated_at`, `enrolled_at`) memakai `TIMESTAMP` (4 byte, UTC otomatis). Waktu peristiwa/batas bisnis (`expired_at`, `paid_at`, `taken_at`, `completed_at`, `certificate_issued_at`) memakai `DATETIME` (8 byte) agar terhindar dari *Year 2038 problem*.
6. **Kesamaan mutlak tipe & signedness PK ↔ FK:** Pada MySQL InnoDB, tipe data Foreign Key wajib persis sama dengan Primary Key yang dirujuk (contoh: `courses.category_id` = `SMALLINT UNSIGNED` mengikuti `course_categories.id`; `courses.tutor_id` = `INT UNSIGNED` mengikuti `tutors.id`). Pelanggaran aturan ini menyebabkan kegagalan pembuatan tabel (`errno 150`).

---

> **Langkah Selanjutnya:** Setelah struktur kolom & tipe data seluruh 13 tabel ditetapkan, **Step 3** akan mendokumentasikan **Matriks Relasi/Kardinalitas** dan **Strategi Indexing** lengkap (`docs/03_indexing_and_relations.md`, bobot penilaian **10%**).
