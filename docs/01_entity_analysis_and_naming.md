# Analisis Entitas & Standar Naming Convention — VideoBelajar

Dokumen ini merupakan bagian pertama dari dokumentasi perancangan basis data **VideoBelajar (Edu Course)** untuk **Mission Intermediate Backend 1A** (*Mission Card 1.1 - FSD - BE*). Dokumen ini mencakup:

1. Analisis kebutuhan data berdasarkan seluruh layar desain **Figma VideoBelajar 1.0**.
2. Pemetaan **11 entitas wajib (Slide 5)** ditambah **2 tabel pendukung normalisasi 3NF** (total **13 tabel**).
3. Standar **Naming Convention** (poin penilaian — **bobot 5%**).

---

## 1. Analisis Kebutuhan Data Berdasarkan Desain Figma VideoBelajar

Analisis dilakukan dengan meninjau layar Desktop (`1440px`) dan Mobile (`360px`) serta alur *Flow Login* dan *Flow Belum Login* pada file Figma `VideoBelajar 1.0` (`fileKey: hJn1aCKvjjMyebOQWkSLjV`). Seluruh kebutuhan data dikelompokkan menjadi 4 domain fungsional utama:

### A. Autentikasi & Profil Pengguna
- **Layar Sumber:** `5.1 Login`, `5.2 Register`, `3.3 Profil`
- **Kebutuhan Data yang Terlihat di UI:**
  - Registrasi akun baru dengan Nama Lengkap, E-Mail, Jenis Kelamin, Nomor HP lengkap dengan kode negara (`+62`, `+60`, `+65`), Kata Sandi, serta opsi autentikasi Google.
  - Login menggunakan E-Mail dan Kata Sandi (atau akun Google).
  - Halaman `3.3 Profil` menampilkan serta memungkinkan pengguna memperbarui Nama Lengkap, E-Mail, kode negara + Nomor HP, dan **Foto Profil** (`Ganti Foto Profil`).
  - Kebutuhan backend tambahan: `role` pengguna (`student`, `admin`) untuk otorisasi, serta status verifikasi akun.

### B. Katalog & Eksplorasi Kelas
- **Layar Sumber:** `1.1 Beranda`, `1.2 Semua Produk`, `1.3 Detail Produk`
- **Kebutuhan Data yang Terlihat di UI:**
  - Pengelompokan kelas berdasarkan **Kategori / Bidang Studi**: *Digital & Teknologi*, *Pemasaran*, *Manajemen Bisnis*, *Pengembangan Diri*, dan *Desain*.
  - Fitur **filter** di halaman `1.2 Semua Produk` berdasarkan:
    - Bidang Studi / Kategori
    - Rentang Harga (termasuk harga normal dan harga diskon, mis. `Rp 250K`, coret `Rp 500K`, badge `Diskon 50%`)
    - Durasi kelas (`Kurang dari 4 Jam`, `4 - 8 Jam`, `Lebih dari 8 Jam`)
  - Fitur **pencarian** (`Cari Kelas`) dan **pengurutan** (*Sorting*): `Harga Rendah`, `Harga Tinggi`, `A to Z`, `Z to A`, `Rating Tertinggi`, dan `Rating Terendah`.
  - Informasi **Tutor Profesional** di kartu kelas dan section `Belajar bersama Tutor Profesional` pada `1.3 Detail Produk`: nama tutor, jabatan/role, perusahaan (mis. *Senior Talent Acquisition di WingsGroup*, *Senior Accountant di Gojek*), bio pengalaman, dan foto avatar.
  - Fasilitas & metadata kelas (`Kelas Ini Sudah Termasuk`): status adanya `Ujian Akhir`, jumlah `Video` (mis. `49 Video`), jumlah `Dokumen/Rangkuman` (mis. `7 Dokumen`), ketersediaan `Sertifikat`, `Pretest`, `Bahasa Pengantar` (mis. `Bahasa Indonesia`), total modul, dan total durasi (mis. `12 Modul`, `360 Menit`).
  - Silabus bertingkat pada section `Kamu akan Mempelajari`: daftar **Modul Kelas** yang dapat dibuka/tutup (*accordion*), dan di dalam setiap modul terdapat daftar **Material** beserta tipe (`Video`, `Rangkuman`, `Quiz`) dan durasinya (mis. `12 Menit`).

### C. Transaksi & Pembayaran
- **Layar Sumber:** `2.1 Metode`, `2.2 Bayar`, `2.3 Ubah Metode`, `2.4 Selesai`, `2.5 Tertunda`, `3.1 Pesanan`
- **Kebutuhan Data yang Terlihat di UI:**
  - Ringkasan pesanan di `2.1 Metode` dan `2.2 Bayar`: judul kelas, harga kelas, **Biaya Admin** (mis. `Rp 7.000`), dan **Total Pembayaran**.
  - Pilihan **Metode Pembayaran** dalam 3 kategori:
    - *Transfer Bank:* Bank BCA, Bank BNI, Bank BRI, Bank Mandiri
    - *E-Wallet:* Dana, OVO, LinkAja, Shopee Pay
    - *Kartu Kredit/Debit:* Mastercard, Visa, JCB
  - Halaman `2.2 Bayar`: **Virtual Account** (mis. `11739 081234567890`), **countdown batas waktu pembayaran** (`Selesaikan pemesanan dalam 00:50:55`), dan tombol `Ganti Metode Pembayaran` (`2.3 Ubah Metode`).
  - Halaman `3.1 Pesanan`: daftar riwayat pesanan dengan **No. Invoice** unik (mis. `HEL/VI/10062023`), **Waktu Pembayaran** (`10 Juni 2023, 14.17`), harga, total pembayaran, serta filter tab status pesanan: `Semua Pesanan`, `Menunggu` (`Belum Bayar`), `Berhasil`, dan `Gagal`. Dilengkapi pencarian nama kelas dan pengurutan.

### D. Pembelajaran, Pretest, Quiz, Progres, Review & Sertifikat
- **Layar Sumber:** `3.2 Kelas`, `4.1 Video`, `4.2 Aturan`, `4.4 Soal`, `4.7 Congrats`, `4.8 Try Again`, `4.9 Review`, `4.10 Rangkuman`, `4.12 Sertifikat`
- **Kebutuhan Data yang Terlihat di UI:**
  - Halaman `3.2 Kelas` (*Kelas Saya*): daftar kelas yang sudah dimiliki user setelah pembayaran berhasil, dengan filter tab `Semua Kelas`, `Sedang Berjalan`, dan `Selesai`.
  - Indikator progres belajar: jumlah modul selesai vs total (mis. `2 / 12 Modul Terselesaikan`, `10/12`, `12 / 12 Modul Terselesaikan`), persentase progres (`25%`, `28%`, `100%`), serta tombol `Unduh Sertifikat` dan `Lihat Detail Kelas` ketika kelas selesai.
  - Ruang belajar (`4.1 Video`, `4.10 Rangkuman`): sidebar `Daftar Modul` menampilkan daftar modul & material dengan tanda centang hijau untuk material yang sudah selesai, pemutar video, serta tautan unduh file rangkuman (`Download Rangkuman`).
  - **Pretest & Quiz** (`4.2 Aturan`, `4.4 Soal`, `4.7 Congrats`, `4.8 Try Again`):
    - Aturan ujian: `Syarat Nilai Kelulusan`, `Durasi Ujian` (mis. `5 Menit`), dan jumlah pertanyaan (mis. `10 Pertanyaan`).
    - Hasil pengerjaan pretest: `Tanggal Pretest`, `Nilai` (0–100), jumlah `Soal`, jumlah `Benar`, dan jumlah `Salah`, serta status kelulusan (`Congrats` / `Try Again`).
  - **Review & Rating** (`4.9 Review` & `1.3 Detail Produk`): modal `Tulis Review Terbaikmu!` berisi input rating bintang (1–5) dan teks ulasan; ditampilkan kembali di halaman detail kelas beserta label batch alumni (mis. `Alumni Batch 2`).
  - **Sertifikat** (`4.12 Sertifikat`): tampilan dan unduhan sertifikat penyelesaian kelas setelah progres mencapai 100%, sehingga membutuhkan penyimpanan URL file sertifikat dan waktu penerbitannya.

---

## 2. Pemetaan Entitas (11 Wajib Slide 5 + 2 Pendukung 3NF = 13 Tabel)

Sesuai instruksi pada **Slide 4 & Slide 5**, terdapat **11 entitas wajib** yang telah ditentukan. Untuk memastikan basis data memenuhi kaidah **Normalisasi 3NF** dan benar-benar dapat menyimpan seluruh fitur yang terlihat di Figma (khususnya riwayat nilai pretest dan centang progres per material), ditambahkan **2 tabel pendukung 3NF**.

| No | Entitas di Slide 5 | Nama Tabel DB | Kategori Domain | Peran & Sumber Layar Figma |
| :-: | --- | --- | --- | --- |
| 1 | User | `users` | Auth & User | Menyimpan akun, kredensial login, no HP, foto profil & role (`5.1`, `5.2`, `3.3`). |
| 2 | Kategori Kelas | `course_categories` | Catalog & Learning | Master kategori/bidang studi kelas untuk tab, filter & breadcrumb (`1.1`, `1.2`, `1.3`). |
| 3 | Tutor | `tutors` | Catalog & Learning | Master data instruktur profesional beserta jabatan, perusahaan, bio & avatar (`1.1`, `1.3`, `3.2`). |
| 4 | Produk/Kelas | `courses` | Catalog & Learning | Katalog kelas, harga normal/diskon, fasilitas, total durasi & ringkasan rating (`1.1`, `1.2`, `1.3`). |
| 5 | Modul Kelas | `course_modules` | Catalog & Learning | Bab/silabus terurut yang mengelompokkan materi di dalam satu kelas (`1.3`, `4.1`–`4.10`). |
| 6 | Material *(Rangkuman, Video, Quiz)* | `materials` | Catalog & Learning | Unit konten pembelajaran per modul dengan tipe `video`, `summary`, atau `quiz` (`1.3`, `4.1`, `4.4`, `4.10`). |
| 7 | Pretest | `pretests` | Catalog & Learning | Definisi/aturan pretest per kelas: judul, deskripsi aturan, durasi & passing grade (`1.3`, `4.2`). |
| 8 | Order | `orders` | Transaction & Enrollment | Header transaksi pembelian kelas oleh user, nomor invoice, harga & status pesanan (`2.1`, `2.2`, `3.1`). |
| 9 | Pembayaran | `payments` | Transaction & Enrollment | Detail pembayaran dari sebuah order: kategori metode, provider, VA, biaya admin, batas waktu & status (`2.1`–`2.5`). |
| 10 | Kelas Saya | `user_courses` | Transaction & Enrollment | Relasi kepemilikan (*enrollment*) user terhadap kelas setelah order berhasil, progres & sertifikat (`3.2`, `4.1`, `4.12`). |
| 11 | Review | `reviews` | Feedback & Assessment | Rating bintang (1–5) dan ulasan tertulis dari user terhadap kelas yang diikuti (`1.3`, `4.9`). |
| 12 | *(Pendukung 3NF)* Pretest Attempt | `pretest_attempts` | Feedback & Assessment | Menyimpan riwayat hasil pengerjaan pretest per user (`taken_at`, `score`, `total_questions`, `correct_count`, `wrong_count`, `is_passed`) (`4.7`, `4.8`). |
| 13 | *(Pendukung 3NF)* Progres Material User | `user_material_progress` | Transaction & Enrollment | Menyimpan status selesai (centang hijau) setiap material bagi masing-masing enrollment user (`4.1`–`4.10`, `3.2`). |

### Mengapa 2 Tabel Pendukung 3NF Ditambahkan?

1. **Pemisahan `pretests` dan `pretest_attempts`:**
   - Tabel `pretests` bersifat **data master/definisi** (aturan, durasi, passing grade) yang jumlahnya 1 per kelas.
   - Tabel `pretest_attempts` bersifat **data transaksional** yang mencatat hasil pengerjaan setiap user — termasuk ketika user mengulang pretest (`4.8 Try Again` lalu lulus `4.7 Congrats`).
   - Jika digabung menjadi satu tabel, informasi aturan pretest akan terduplikasi di setiap percobaan user (melanggar **2NF & 3NF** dan rawan *update anomaly*).
2. **Penambahan `user_material_progress`:**
   - Layar `4.1 Video` hingga `4.4 Soal` menampilkan centang hijau individual pada setiap video, rangkuman, dan quiz, sedangkan `3.2 Kelas` menampilkan ringkasan seperti `2 / 12 Modul Terselesaikan` dan `10/12`.
   - Tanpa tabel penghubung antara `user_courses` dan `materials`, sistem tidak dapat menyimpan material mana saja yang sudah dituntaskan oleh masing-masing pengguna (relasi *Many-to-Many* wajib dipecah ke tabel pivot/junction agar memenuhi **1NF–3NF**).

> **Catatan Kepatuhan Slide 5:** Seluruh **11 entitas wajib** pada Slide 5 tetap hadir secara eksplisit sebagai tabel mandiri dan dapat langsung ditelusuri satu per satu.

---

## 3. Standar Naming Convention (Poin Penilaian — Bobot 5%)

Penamaan skema database yang konsisten mempermudah kolaborasi tim developer, mencegah error lintas sistem operasi, dan membuat query SQL maupun integrasi ORM (seperti Sequelize pada Node.js) jauh lebih mudah dibaca.

### A. Tabel Aturan Naming Convention

| Aspek | Aturan Baku | Contoh Benar | Contoh Salah | Alasan Pemilihan |
| --- | --- | --- | --- | --- |
| **Huruf & Pemisah** | `snake_case`, seluruhnya `lowercase` | `course_categories`, `created_at` | `CourseCategories`, `createdAt`, `course-categories` | Menghindari bug *case-sensitivity* MySQL antara Windows (`lower_case_table_names=1`) dan server Linux (`=0`). |
| **Bahasa** | Bahasa Inggris standar industri | `orders`, `payments`, `user_courses` | `pesanan`, `tabel_bayar`, `kelas_user` | Konsisten dengan ekosistem Node.js/Sequelize/REST API dan mudah dipahami tim pengembang global. |
| **Nama Database** | `<nama_aplikasi>_db` | `videobelajar_db` | `VideoBelajar`, `db1` | Jelas menandakan konteks proyek dan tidak bentrok dengan database sistem. |
| **Nama Tabel** | Kata benda **jamak (*plural*)** | `users`, `courses`, `orders`, `reviews` | `user`, `order`, `tbl_course` | Menyatakan bahwa tabel menyimpan *kumpulan* baris data, sekaligus **menghindari SQL reserved keywords** seperti `ORDER` dan `USER`. Tanpa prefix redundan `tbl_`. |
| **Primary Key** | Selalu `id` | `id` | `user_id` sebagai PK di `users`, `ID` | Seragam, ringkas, dan merupakan konvensi bawaan Sequelize & Express REST API. |
| **Foreign Key** | `<nama_tabel_tunggal>_id` | `user_id`, `course_id`, `category_id`, `order_id`, `pretest_id` | `id_user`, `fkUser`, `userRef` | Langsung menunjukkan tabel induk yang dirujuk dan konsisten dengan pola ORM. |
| **Kolom Boolean** | Prefix `is_` atau `has_` | `is_verified`, `is_completed`, `is_passed`, `has_certificate`, `has_pretest` | `verified`, `flag_cert`, `status_lulus` | Langsung terbaca sebagai pertanyaan Ya/Tidak (`true`/`false` atau `1`/`0`). |
| **Kolom Waktu / Tanggal** | Suffix `_at` | `created_at`, `updated_at`, `paid_at`, `expired_at`, `enrolled_at`, `completed_at`, `taken_at` | `tgl_bayar`, `date_create`, `expired` | Membedakan kolom waktu peristiwa (*timestamp*) dari status atau durasi dengan jelas. |
| **Kolom Metrik / Satuan** | Cantumkan satuan secara eksplisit | `duration_minutes`, `total_duration_minutes`, `discount_percent`, `progress_percent` | `duration`, `discount`, `progress` | Menghilangkan ambiguitas apakah durasi dalam detik/menit/jam atau apakah diskon berupa nominal/persentase. |
| **Kolom Urutan & Agregat** | Nama deskriptif konsisten | `sort_order`, `rating_avg`, `review_count`, `total_questions`, `correct_count`, `wrong_count` | `no`, `rat`, `jml` | Mudah dipahami tanpa perlu menebak arti singkatan. |

### B. Standar Penamaan Constraint & Index

| Jenis Objek | Pola Penamaan | Contoh Penerapan |
| --- | --- | --- |
| **Primary Key** | `PRIMARY` *(bawaan InnoDB pada kolom `id`)* | `PRIMARY KEY (id)` |
| **Foreign Key** | `fk_<tabel_asal>_<referensi>` | `fk_courses_category`, `fk_orders_user`, `fk_payments_order` |
| **Unique Constraint / Index** | `uq_<tabel>_<kolom>` | `uq_users_email`, `uq_orders_invoice_number`, `uq_user_courses_user_course` |
| **Single / Composite Index** | `idx_<tabel>_<kolom1>_<kolom2>` | `idx_courses_status_category_price`, `idx_orders_user_status_created` |
| **Fulltext Index** | `ft_<tabel>_<kolom>` | `ft_courses_title_subtitle` |
| **Check Constraint** | `chk_<tabel>_<aturan>` | `chk_reviews_rating_range`, `chk_courses_discount_percent` |

### C. Daftar Hal yang Dihindari
- **Spasi atau tanda hubung (`-`)** pada nama database, tabel, maupun kolom.
- **Huruf kapital campuran (`camelCase` / `PascalCase`)** di level skema SQL.
- **Singkatan ambigu** (seperti `usr`, `crs`, `dt`, `sts`, `jml`).
- **SQL Reserved Keywords** sebagai nama tabel atau kolom tanpa perlindungan (contoh: `order`, `user`, `group`, `select`, `index`, `key`, `desc`).
- **Prefix tidak perlu** seperti `tbl_`, `tb_`, atau `col_` yang hanya memperpanjang query tanpa menambah informasi.

### D. Alasan Pemilihan Konvensi Ini (Keterkaitan dengan MySQL 8.0 & Sequelize ORM)

Sesuai petunjuk bagian **1. Naming Convention** pada `Template_Dokumentasi_Skema_Database_FSD20.docx`, berikut 4 alasan utama pemilihan standar penamaan di atas:

1. **Kompatibilitas `snake_case` huruf kecil lintas OS pada MySQL 8.0:** Di Windows, MySQL umumnya berjalan dengan `lower_case_table_names=1` (*case-insensitive*), sedangkan server Linux produksi memakai `=0` (*case-sensitive*). Dengan mewajibkan seluruh nama tabel dan kolom berupa `snake_case` huruf kecil, risiko error `Table doesn't exist` saat deployment lintas sistem operasi dapat dihilangkan sepenuhnya.
2. **Makna nama tabel jamak (*plural*) sekaligus menghindari SQL reserved keyword:** Setiap tabel merepresentasikan *kumpulan* record (mis. `users` berisi banyak pengguna, `orders` berisi banyak pesanan). Selain lebih alami secara semantik, bentuk jamak juga otomatis menghindari bentrok dengan kata kunci cadangan SQL seperti `USER`, `ORDER`, dan `GROUP`.
3. **Kejelasan pola Foreign Key `<singular>_id` untuk membaca arah relasi:** Penamaan seperti `user_id`, `course_id`, `category_id`, dan `order_id` membuat arah relasi *parent–child* langsung terlihat hanya dari nama kolomnya, sehingga penulisan maupun *code review* query `JOIN` menjadi jauh lebih cepat dan minim kesalahan.
4. **Kesesuaian penuh dengan konvensi Sequelize ORM (Node.js):** Pada mission backend berikutnya, proyek menggunakan Express + Sequelize. Konvensi PK `id`, opsi `underscored: true` (yang otomatis memetakan `createdAt`/`updatedAt` ke `created_at`/`updated_at`), serta prefix boolean `is_`/`has_` langsung sinkron dengan model JavaScript tanpa perlu mapping manual tambahan.

---

> **Langkah Selanjutnya:** Setelah struktur entitas dan standar penamaan ini ditetapkan, **Step 2** akan merinci **Kamus Data** lengkap untuk seluruh 13 tabel beserta tipe data MySQL 8.0 dan alasan teknis pemilihannya (`docs/02_data_dictionary_and_types.md`).
