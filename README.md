# VideoBelajar — Database Design, ERD & MySQL Preparation

Proyek ini merupakan hasil pengerjaan **Mission Intermediate Backend 1A** (*Mission Card 1.1 - FSD - BE: Identifying the systematic data relations*) untuk aplikasi platform pembelajaran video **VideoBelajar (Edu Course)**.

Fokus utama mission ini adalah merancang struktur basis data relasional yang lengkap, ternormalisasi (3NF), terindeks dengan tepat, konsisten dalam penamaan, serta siap diimplementasikan ke backend Node.js + Express + Sequelize pada mission berikutnya.

---

## Identitas & Spesifikasi Teknis

- **Aplikasi:** VideoBelajar (Edu Course)
- **Referensi Desain:** Figma *VideoBelajar 1.0* (`fileKey: hJn1aCKvjjMyebOQWkSLjV`)
- **Sumber Tugas:** Google Slides *Mission Card 1.1 - FSD - BE* (Slide 1–10) & lampiran Google Classroom **`Template_Dokumentasi_Skema_Database_FSD20.docx`**
- **Form Pengumpulan:** `https://bit.ly/MissionSubmission_FSD21`
- **Catatan Pengumpulan Resmi:** Sesuai petunjuk template Harisenin, **Diagram ERD dibuat dan dilampirkan TERPISAH** (`erd/videobelajar_erd.pdf`, `.png`, `.drawio`) dari **Dokumen Skema Database** (`submission/`) — bukan ditempel di dalam dokumen template.
- **Target RDBMS:** **MySQL 8.0**
- **Storage Engine:** `InnoDB` (mendukung transaksi ACID & Foreign Key constraint)
- **Charset / Collation:** `utf8mb4` / `utf8mb4_unicode_ci` (mendukung karakter internasional & emoji pada ulasan/profil)
- **Alasan Pemilihan MySQL 8.0:** Selaras dengan stack backend bootcamp (`Node.js` + `Express` + `Sequelize` + `mysql2` + `MySQL / Laragon / phpMyAdmin`).

---

## Struktur Folder Proyek

```text
videobelajar_database/
├── .gitignore
├── README.md
├── docs/
│   ├── 01_entity_analysis_and_naming.md   # Analisis Figma, pemetaan 13 tabel & naming convention (5%)
│   ├── 02_data_dictionary_and_types.md    # Kamus data & alasan pemilihan tipe data (5%)
│   └── 03_indexing_and_relations.md       # Matriks relasi/kardinalitas & strategi indexing (10%)
├── erd/
│   ├── videobelajar_erd.drawio            # Source diagram ERD editable (draw.io) (80%)
│   ├── videobelajar_erd.svg               # Ekspor vektor ERD
│   ├── videobelajar_erd.png               # Ekspor gambar resolusi tinggi ERD
│   └── videobelajar_erd.pdf               # File PDF ERD terpisah untuk pengumpulan
├── sql/
│   ├── 01_schema_videobelajar.sql         # DDL pembuatan database, tabel, constraint & index
│   └── 02_seed_videobelajar.sql           # Data awal realistis untuk verifikasi relasi
└── submission/
    ├── M. Zainul Arifin_21049_Dokumentasi_Skema_Database_VideoBelajar.docx
    └── M. Zainul Arifin_21049_Dokumentasi_Skema_Database_VideoBelajar.pdf
```

---

## Pemetaan Entitas (11 Wajib Slide 5 + 2 Pendukung 3NF = 13 Tabel)

| No | Entitas di Slide 5 | Nama Tabel DB | Kategori Domain | Peran Utama |
| :-: | --- | --- | --- | --- |
| 1 | User | `users` | Auth & User | Akun pengguna, login, registrasi & profil |
| 2 | Kategori Kelas | `course_categories` | Catalog & Learning | Pengelompokan bidang studi kelas |
| 3 | Tutor | `tutors` | Catalog & Learning | Profil instruktur profesional pengampu kelas |
| 4 | Produk/Kelas | `courses` | Catalog & Learning | Informasi utama kelas, harga, diskon, fasilitas & rating |
| 5 | Modul Kelas | `course_modules` | Catalog & Learning | Silabus/bab pengelompokan materi di dalam kelas |
| 6 | Material (Rangkuman, Video, Quiz) | `materials` | Catalog & Learning | Konten belajar per modul (video, rangkuman, quiz) |
| 7 | Pretest | `pretests` | Catalog & Learning | Definisi aturan, durasi & nilai lulus pretest kelas |
| 8 | Order | `orders` | Transaction & Enrollment | Header pesanan & nomor invoice pembelian kelas |
| 9 | Pembayaran | `payments` | Transaction & Enrollment | Detail metode bayar, VA, biaya admin & status bayar |
| 10 | Kelas Saya | `user_courses` | Transaction & Enrollment | Enrollment kelas milik user, progres & sertifikat |
| 11 | Review | `reviews` | Feedback & Assessment | Rating bintang (1–5) & ulasan alumni kelas |
| 12 | *(Pendukung 3NF)* Pretest Attempt | `pretest_attempts` | Feedback & Assessment | Riwayat skor & hasil pengerjaan pretest per user |
| 13 | *(Pendukung 3NF)* Progres Material User | `user_material_progress` | Transaction & Enrollment | Pelacakan status selesai tiap material per enrollment |

---

## Roadmap Pengerjaan (6 Step)

- [x] **Step 1:** Setup folder proyek & Git, `.gitignore`, `README.md`, analisis entitas Figma & standar naming convention (`docs/01_entity_analysis_and_naming.md`).
- [x] **Step 2:** Kamus data lengkap seluruh 13 tabel & alasan pemilihan tipe data (`docs/02_data_dictionary_and_types.md`).
- [x] **Step 3:** Matriks relasi/kardinalitas & strategi indexing lengkap seluruh 13 tabel (`docs/03_indexing_and_relations.md`).
- [x] **Step 4:** Visualisasi Diagram ERD (`erd/videobelajar_erd.drawio`, `.svg`, `.png`, `.pdf` — file terpisah sesuai template resmi).
- [x] **Step 5:** Preparation Database MySQL 8.0 (`sql/01_schema_videobelajar.sql` & `sql/02_seed_videobelajar.sql`).
- [x] **Step 6:** Penyusunan dokumen skema database final PDF & DOCX (`submission/`, mengikuti 4 bagian `Template_Dokumentasi_Skema_Database_FSD20.docx` tanpa menempel ERD di dalamnya).

---

## Cara Import & Menjalankan Database (MySQL 8.0)

### 1. Melalui MySQL CLI (PowerShell / Terminal / Laragon)
```bash
# Buat database & seluruh 13 tabel + index + 17 foreign key
mysql -u root -p < sql/01_schema_videobelajar.sql

# Isi data awal realistis sesuai desain Figma VideoBelajar
mysql -u root -p < sql/02_seed_videobelajar.sql
```

### 2. Melalui phpMyAdmin (Laragon / XAMPP)
1. Pastikan service **MySQL 8.0** sedang aktif di Laragon/XAMPP.
2. Buka `http://localhost/phpmyadmin`.
3. Pilih tab **Import** → unggah `sql/01_schema_videobelajar.sql` → klik **Go/Import**.
4. Ulangi tab **Import** → unggah `sql/02_seed_videobelajar.sql` → klik **Go/Import**.

### 3. Konfigurasi `.env` (Read-Only Reference)
Sesuai instruksi Google Classroom, repository ini tidak menyimpan file `.env` berisi kredensial asli. Untuk kesiapan integrasi backend Node.js + Express + Sequelize pada mission berikutnya, salin `.env.example` menjadi `.env`:

```env
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=videobelajar_db
DB_USER=root
DB_PASSWORD=
```
