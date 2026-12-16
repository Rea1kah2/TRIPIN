TRIPIN

Aplikasi Rekomendasi dan Informasi Destinasi Wisata Berbasis AI

Proyek akhir Pemrograman Mobile, Program Studi Ilmu Komputer, Universitas Sumatera Utara, Semester Ganjil T.A. 2026/2027.

## Unduh Aplikasi (Android, Versi Release)

| Berkas | Tautan |
|---|---|
| APK release (Google Drive) | https://drive.google.com/drive/folders/12KtQFxO8xiWXMsUcbDnAmcXm7vlFOxqL |
| GitHub Release | **`https://github.com/Rea1kah2/TRIPIN.git`** |

Aplikasi memerlukan koneksi internet untuk fitur chatbot Tripy dan peta.

1. Deskripsi Aplikasi

TRIPIN adalah aplikasi mobile yang dikembangkan untuk membantu pengguna mencari informasi dan rekomendasi destinasi wisata dengan lebih mudah. Aplikasi ini dibuat karena banyak orang masih bingung menentukan tempat wisata yang ingin dikunjungi dan harus mencari informasi dari berbagai sumber.

Melalui TRIPIN, pengguna dapat menjelajahi destinasi wisata berdasarkan beberapa kategori, seperti alam, pantai, budaya, kuliner, dan adventure. Aplikasi ini diharapkan dapat membantu pengguna menemukan tempat wisata yang sesuai dengan minat dan kebutuhan mereka.

**Tambahan (versi final):** TRIPIN berfokus pada wisata **Sumatera Utara** dan dilengkapi asisten AI bernama **Tripy**.

* Target pengguna: wisatawan lokal maupun pendatang yang ingin berlibur di Sumatera Utara.
* Masalah yang diselesaikan: informasi wisata tersebar di banyak sumber, pengguna sulit memilih destinasi, dan sulit menyusun rencana perjalanan.
* Konten: destinasi nyata dalam 5 kategori.
![img.png](img.png)
![img_1.png](img_1.png)
![img_2.png](img_2.png)
![img_3.png](img_3.png)
![img_4.png](img_4.png)
![img_5.png](img_5.png)
![img_6.png](img_6.png)
![img_7.png](img_7.png)
![img_8.png](img_8.png)
![img_9.png](img_9.png)
![img_10.png](img_10.png)
![img_12.png](img_12.png)
![img_11.png](img_11.png)
![img_13.png](img_13.png)
* 
2. Tujuan Aplikasi

Tujuan pengembangan aplikasi TRIPIN adalah:

1. Memudahkan pengguna dalam mencari informasi destinasi wisata.
2. Membantu pengguna menemukan pilihan wisata berdasarkan kategori.
3. Menyediakan informasi destinasi dalam satu aplikasi.
4. Memberikan pengalaman mencari informasi wisata yang lebih praktis dan mudah digunakan.

3. Teknologi yang Digunakan

Teknologi yang digunakan dalam pengembangan TRIPIN meliputi:

* Flutter: framework untuk membuat aplikasi mobile.
* Dart: bahasa pemrograman yang digunakan untuk mengembangkan aplikasi Flutter.
* Android Studio: aplikasi pengembangan untuk menulis kode, menjalankan, dan menguji aplikasi.
* Express.js: teknologi backend untuk menangani permintaan dari aplikasi, jika digunakan pada versi project ini.

**Tambahan (teknologi yang dipakai pada versi final):**

| Bagian | Teknologi |
|---|---|
| Aplikasi | Flutter 3.24.1, Dart 3.5.1, Provider (state management) |
| Peta dan lokasi | flutter_map (OpenStreetMap), flutter_map_marker_cluster, geolocator, latlong2, url_launcher |
| Penyimpanan lokal | shared_preferences |
| Jaringan | http (streaming SSE dari backend) |
| Keamanan kata sandi | crypto (PBKDF2-HMAC-SHA256) |
| Backend chatbot | Node.js 18+, **Fastify**, TypeScript, Zod, `@google/genai` (Google Gemini). Catatan: backend project ini memakai Fastify, bukan Express.js. |
| Hosting backend | Render (lihat `render.yaml` dan `PANDUAN_HOSTING_RENDER.md`) |

Arsitektur singkat:

```
Aplikasi Flutter  --HTTP/SSE-->  Backend Fastify  --API-->  Google Gemini
 (favorit, rencana,               (katalog 32 destinasi,     (function calling)
  ulasan disimpan lokal)           tool: cari_destinasi,
                                   detail_destinasi,
                                   daftar_kategori,
                                   usulkan_rencana)
```

API key Gemini hanya ada di backend (`backend/.env`), tidak ada di dalam aplikasi.

4. Persyaratan Sistem

Sebelum menjalankan TRIPIN, pastikan perangkat pengembangan sudah memiliki:

1. Flutter SDK yang sudah terpasang.
2. Dart SDK yang sesuai dengan versi Flutter.
3. Android Studio atau editor kode yang mendukung Flutter.
4. Emulator Android atau perangkat Android untuk menjalankan aplikasi.
5. Node.js dan dependensi backend apabila project menggunakan server Express.

**Tambahan (versi yang dibutuhkan project ini):**

* Flutter **3.24.1** (versi 3.27 ke atas dapat membuat build gagal) dengan Dart 3.5.1.
* JDK **17**.
* Node.js 18 atau lebih baru (untuk backend lokal).
* API key Google Gemini (gratis di https://aistudio.google.com/apikey), hanya jika menjalankan backend sendiri.

5. Cara Instalasi dan Menjalankan Aplikasi

Ikuti langkah-langkah berikut untuk menjalankan TRIPIN.

A. Menyiapkan Project

1. Ekstrak file ZIP source code TRIPIN.
2. Buka folder project menggunakan Android Studio.
3. Buka terminal pada folder utama project, yaitu folder yang berisi file pubspec.yaml.
4. Jalankan perintah berikut untuk mengunduh dependensi Flutter:

flutter pub get

Perintah tersebut digunakan untuk memasang paket yang dibutuhkan aplikasi.

B. Menjalankan Aplikasi

1. Jalankan emulator Android atau hubungkan perangkat Android.
2. Pastikan perangkat sudah terdeteksi oleh Flutter dengan perintah:

flutter devices

3. Jalankan aplikasi menggunakan perintah:

flutter run

4. Tunggu sampai proses build selesai dan aplikasi terbuka pada perangkat.

C. Menjalankan Backend

Jika TRIPIN menggunakan backend Express.js, ikuti petunjuk berikut:

1. Buka terminal pada folder backend.
2. Pasang dependensi backend menggunakan perintah:

npm install

3. Jalankan backend menggunakan perintah yang sesuai dengan konfigurasi project, misalnya:

npm run dev

Pastikan alamat server dan konfigurasi koneksi sudah sesuai. Jika aplikasi dijalankan menggunakan emulator Android, alamat server mungkin perlu disesuaikan dengan konfigurasi emulator.

Catatan: Langkah backend hanya diperlukan jika versi aplikasi yang dikumpulkan memang menggunakan backend. Sesuaikan perintah dengan konfigurasi project yang sebenarnya.

**Tambahan untuk project ini:**

* Backend yang dipakai project ini adalah Fastify (folder `backend/`); langkah `npm install` dan `npm run dev` di atas tetap berlaku.
* Salin `backend/.env.example` menjadi `backend/.env`, lalu isi `GEMINI_API_KEY`. Cek backend dengan membuka `http://localhost:3000/health`.
* Secara bawaan aplikasi memakai backend yang sudah di-host di `https://tripin-backend.onrender.com` (lihat `lib/config/app_config.dart`), sehingga backend lokal tidak wajib dijalankan. Untuk memakai backend lokal: `flutter run --dart-define=API_BASE_URL=http://localhost:3000`.
* Backend di Render paket gratis dapat "tidur" saat lama tidak dipakai, sehingga chat pertama bisa lambat.
* Panduan lengkap: `PANDUAN_MENJALANKAN.md` dan `PANDUAN_HOSTING_RENDER.md`.

D. Membangun Versi Release Android

1. Buat keystore (sekali saja) dan simpan di luar repo:

keytool -genkey -v -keystore ~/tripin-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias tripin

2. Buat berkas `android/key.properties` (sudah masuk `.gitignore`, jangan di-commit) dengan isi:

storePassword=ISI_KATA_SANDI
keyPassword=ISI_KATA_SANDI
keyAlias=tripin
storeFile=/path/ke/tripin-release.jks

3. Jalankan:

flutter build apk --release

4. Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Berkas ini diunggah ke Google Drive dan/atau GitHub Releases (tautan ada di bagian "Unduh Aplikasi" di atas).

6. Data Dummy

Data dummy adalah data contoh yang digunakan untuk mencoba fitur aplikasi selama proses pengembangan dan pengujian.

Contoh data destinasi wisata:

Nama Destinasi	Kategori	Lokasi
Danau Toba	Alam	Sumatera Utara
Pantai Kuta	Pantai	Bali
Istana Maimun	Budaya	Medan, Sumatera Utara

Data tersebut hanya contoh. Daftar data dummy yang sebenarnya harus disesuaikan dengan data yang tersedia di dalam project TRIPIN.

**Tambahan (data yang benar-benar ada di project):** TRIPIN memuat 32 destinasi di Sumatera Utara (`lib/data/dummy_destinasi.dart` dan `backend/src/data/destinasi.json`) dan 5 kategori (Alam, Pantai, Budaya, Kuliner, Adventure). Contoh data sebenarnya:

| Nama Destinasi | Kategori | Lokasi |
|---|---|---|
| Danau Toba | Alam | Sumatera Utara |
| Bukit Lawang | Adventure | Langkat |
| Berastagi | Alam | Karo |
| Istana Maimun | Budaya | Medan |
| Pantai Cermin | Pantai | Serdang Bedagai |
| Pasar Ikan Belawan | Kuliner | Medan |
| Tangkahan | Adventure | Langkat |
| Tjong A Fie Mansion | Budaya | Medan |

Catatan: contoh "Pantai Kuta, Bali" pada tabel awal hanya ilustrasi dan tidak ada di data aplikasi. Selain data destinasi, tersedia data contoh rencana perjalanan (`lib/data/dummy_rencana.dart`). Foto destinasi ada di `assets/destinasi/`.

7. Fitur Aplikasi

Fitur TRIPIN disesuaikan dengan implementasi yang tersedia pada source code, antara lain:

* Login: membantu pengguna masuk ke aplikasi jika fitur autentikasi tersedia.
* Register: memungkinkan pengguna membuat akun jika fitur registrasi tersedia.
* Beranda: menampilkan halaman utama aplikasi.
* Kategori wisata: membantu pengguna menjelajahi destinasi berdasarkan kategori.
* Informasi destinasi: menampilkan informasi tempat wisata yang dipilih.
* Rekomendasi wisata: membantu pengguna menemukan pilihan destinasi jika fitur rekomendasi sudah diterapkan.

Fitur yang belum tersedia atau belum berfungsi tidak boleh dianggap sebagai fitur yang sudah selesai.

**Tambahan (fitur yang sudah tersedia pada versi final):**

| Kelompok | Fitur |
|---|---|
| Akun | Register dan login (disimpan lokal di perangkat, kata sandi di-hash PBKDF2-HMAC-SHA256), profil, tema terang/gelap |
| Destinasi | Beranda, kategori, daftar dan detail destinasi, galeri foto, pencarian dan rekomendasi, favorit, riwayat destinasi yang dilihat, ulasan dan rating |
| Peta | Peta interaktif (OpenStreetMap) dengan marker cluster, posisi pengguna lewat GPS, tombol rute ke Google Maps |
| Perencanaan | Rencana perjalanan (judul, tanggal, daftar destinasi), peta rencana, checklist persiapan |
| Asisten AI | Chat dengan Tripy (Google Gemini lewat backend) yang dapat mencari destinasi, menampilkan detail, dan mengusulkan rencana perjalanan |
| Lainnya | Halaman kredit foto (foto dari Wikimedia Commons) |

8. Skenario Simulasi Aplikasi

Skenario simulasi adalah langkah-langkah untuk menunjukkan cara menggunakan aplikasi.

Skenario 1: Masuk ke Aplikasi

1. Buka aplikasi TRIPIN.
2. Masukkan informasi login sesuai data pengujian.
3. Tekan tombol login.
4. Periksa apakah aplikasi berhasil membuka halaman utama.

Skenario 2: Mencari Destinasi Wisata

1. Buka halaman beranda.
2. Pilih kategori wisata yang tersedia.
3. Pilih salah satu destinasi.
4. Periksa apakah informasi destinasi ditampilkan dengan benar.

Skenario 3: Melihat Informasi Destinasi

1. Buka daftar destinasi wisata.
2. Pilih salah satu destinasi.
3. Periksa informasi yang ditampilkan, seperti nama, lokasi, gambar, dan deskripsi jika tersedia.

Skenario tersebut merupakan contoh dan perlu disesuaikan dengan alur aplikasi yang benar-benar berfungsi.

**Tambahan skenario:**

Skenario 4: Membuat Rencana Perjalanan

1. Buka menu Rencana, lalu pilih tambah rencana.
2. Isi judul, tanggal mulai dan selesai, lalu pilih beberapa destinasi.
3. Simpan rencana, buka detailnya, dan lihat destinasi pada peta rencana.
4. Periksa apakah rencana muncul di daftar rencana.

Skenario 5: Bertanya kepada Tripy

1. Buka menu Chat.
2. Ketik pertanyaan, misalnya "rekomendasi wisata alam di Karo".
3. Periksa apakah Tripy menjawab dan menyarankan destinasi.
4. Minta Tripy mengusulkan rencana perjalanan, lalu periksa hasilnya.

Skenario 6: Melihat Peta dan Favorit

1. Buka menu Peta dan izinkan akses lokasi.
2. Pilih marker destinasi dan buka detailnya.
3. Simpan destinasi ke favorit, lalu periksa di daftar favorit.

9. Pengujian Aplikasi

Pengujian dilakukan untuk memastikan setiap fitur aplikasi berjalan sesuai dengan yang diharapkan.

Pengujian dapat mencakup:

* Memeriksa apakah aplikasi dapat dibuka.
* Menguji proses login dan registrasi jika tersedia.
* Memeriksa navigasi antarhalaman.
* Memastikan kategori wisata dapat dipilih.
* Memastikan informasi destinasi ditampilkan dengan benar.
* Memeriksa pesan kesalahan ketika pengguna memasukkan data yang tidak sesuai.

Hasil pengujian secara lengkap dicatat dalam matriks pengujian yang dibuat secara terpisah sesuai ketentuan tugas UTS.

**Tambahan:** pengujian otomatis tersedia di folder `test/` (misalnya auth, review, peta, pencarian dan rekomendasi, rencana, galeri, tema) dan `backend/test/`. Jalankan dengan:

flutter test

cd backend && npm test

10. Struktur Project

Struktur folder utama Flutter umumnya terdiri dari:

* lib/: berisi kode program utama aplikasi.
* assets/: berisi gambar, ikon, atau aset lainnya jika digunakan.
* android/: berisi konfigurasi khusus untuk platform Android.
* test/: berisi file pengujian otomatis jika tersedia.
* pubspec.yaml: berisi informasi project, dependensi, dan konfigurasi aset.

Project juga dapat memiliki folder backend tersendiri jika aplikasi menggunakan server.

Struktur tersebut merupakan gambaran umum. Susunan folder final mengikuti source code TRIPIN yang dikumpulkan.

**Tambahan (struktur project TRIPIN):**

```
TRIPIN/
├── lib/
│   ├── config/       URL backend
│   ├── data/         data destinasi, kategori, rencana
│   ├── models/       model data
│   ├── providers/    state management (Provider)
│   ├── routes/       rute bernama
│   ├── screens/      auth, home, destinasi, peta, chat, rencana, checklist, profil
│   ├── services/     chat, penyimpanan lokal, lokasi, rute, hash kata sandi
│   ├── theme/        warna, tema, Liquid Glass
│   ├── utils/        formatters, geo
│   └── widgets/      komponen UI
├── test/             pengujian Flutter
├── assets/           foto destinasi, kredit foto, font Inter
├── backend/          backend chatbot Tripy (Fastify + TypeScript)
├── scripts/          run_android.sh dan pengambil foto Commons
├── android/ ...      konfigurasi platform
├── PANDUAN_MENJALANKAN.md
├── PANDUAN_HOSTING_RENDER.md
└── PROJECT_OVERVIEW.md
```

11. Anggota Kelompok

1. Indah Mutia Trigana
2. M. Ariel Afriza
3. Nazwa Tri Mifthah

Pembagian tugas setiap anggota dijelaskan lebih lengkap pada dokumen ringkas proyek.

**Tambahan (pembagian tugas):** pengerjaan dilakukan bersama. Setiap anggota memegang satu area sebagai penanggung jawab utama, dan seluruh anggota ikut mengerjakan perancangan UI, pengujian, dan dokumentasi.

| Nama | NIM       | Area tanggung jawab | Fitur dan modul |
|---|-----------|---|---|
| Indah Mutia Trigana | 241401028 | Akun dan konten destinasi | Register dan login (`screens/auth`, `auth_provider`, `password_hasher`), beranda, kategori, daftar dan detail destinasi, galeri foto, ulasan dan rating, profil, tema terang/gelap, kredit foto |
| M. Ariel Afriza | 241401073 | Peta dan perencanaan perjalanan | Chat Tripy (`screens/chat`, `chat_provider`, `chat_service`), backend Fastify dan integrasi Gemini (`backend/`), pencarian dan rekomendasi destinasi, deploy ke Render, pengujian backend |
| Nazwa Tri Mifthah | 241401106 | Asisten AI dan backend | Peta dan marker cluster (`screens/peta`), lokasi GPS (`location_service`, `lokasi_provider`), rute ke Google Maps (`rute.dart`), favorit, riwayat destinasi, rencana perjalanan dan peta rencana (`screens/rencana`, `rencana_provider`), checklist, build release Android |

Pekerjaan bersama: desain tampilan Liquid Glass (`lib/theme`, `lib/widgets`), data destinasi dan foto, pengujian Flutter (`test/`), serta README dan dokumentasi.

12. Penutup

README ini dibuat sebagai panduan untuk memahami tujuan aplikasi TRIPIN, menyiapkan kebutuhan pengembangan, menjalankan aplikasi, dan mencoba fitur-fitur yang tersedia.

Dengan adanya panduan ini, pengguna atau dosen dapat memahami cara menjalankan project dan melakukan simulasi aplikasi dengan lebih mudah.

13. Batasan yang Diketahui

* Akun, favorit, rencana, dan ulasan disimpan lokal di perangkat; belum ada sinkronisasi cloud.
* Backend di Render paket gratis dapat lambat pada permintaan pertama.
* Fitur chatbot memerlukan internet dan kuota API Gemini gratis.
* Versi iOS belum diuji.

14. Kredit

Foto destinasi bersumber dari Wikimedia Commons (CC0 / CC BY / CC BY-SA); daftar fotografer ada di `assets/destinasi/kredit.json` dan di layar Profil, Kredit Foto. Peta © OpenStreetMap contributors.
