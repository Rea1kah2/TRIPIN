# Panduan Setup Database Neon PostgreSQL untuk TRIPIN

Semua akun pengguna (`users`), ulasan destinasi (`reviews`), rencana perjalanan & anggaran (`rencana_perjalanan`), favorit (`user_favorit`), riwayat kunjungan (`riwayat_kunjungan`), dan checklist (`user_checklist`) disimpan otomatis di **Neon PostgreSQL**.

Tabel dibuat **otomatis** oleh backend saat server menyala — tidak perlu menjalankan SQL manual!

---

## Langkah 1: Buat Database Gratis di Neon (2 Menit)

1. Buka [https://neon.tech](https://neon.tech) dan klik **Sign Up** (bisa langsung pakai akun GitHub atau Google).
2. Klik **Create Project**, lalu isi:
   - **Project name:** `tripin-db`
   - **Region:** pilih **AWS Asia Pacific (Singapore) `ap-southeast-1`** *(terdekat ke Indonesia & Render)*.
   - **Postgres version:** biarkan default (`16` atau `17`).
3. Klik **Create project**.
4. Di halaman project Neon, klik tombol **Connect**:
   - Pastikan **Connection pooling** dalam keadaan **ON** (di hostname ada `-pooler`).
   - Salin **Connection String** yang bentuknya seperti:
     ```text
     postgresql://neondb_owner:xxxx@ep-xxxx-pooler.ap-southeast-1.aws.neon.tech/neondb?sslmode=require
     ```

---

## Langkah 2: Pasang di Render Dashboard (`tripin-backend`)

1. Buka [https://dashboard.render.com](https://dashboard.render.com) → klik service **`tripin-backend`**.
2. Klik tab **Environment** di menu kiri.
3. Tambahkan 2 variabel baru:
   - `DATABASE_URL` = *(paste Connection String dari Neon tadi)*
   - `AUTH_SECRET` = *(string acak minimal 32 karakter — jangan dibagikan ke publik)*
4. Klik **Save, rebuild, and deploy** → tunggu status menjadi **`Live`** (hijau).
5. Cek `https://tripin-backend.onrender.com/health` di browser: pastikan muncul `"database":"terhubung"` dan `"auth":"siap"`.

---

## Langkah 3: Cara Melihat Daftar User & Data di Neon

1. Buka [https://console.neon.tech](https://console.neon.tech) → pilih project **`tripin-db`**.
2. Di menu kiri, klik **Tables**.
3. Pilih tabel **`users`** untuk melihat semua user yang mendaftar dari Android maupun iPhone secara *real-time* (beserta nama, email, dan waktu pendaftaran; password tersimpan aman dalam bentuk hash `scrypt`).
4. Kamu juga bisa membuka tabel `reviews`, `rencana_perjalanan`, `user_favorit`, `riwayat_kunjungan`, dan `user_checklist`.
