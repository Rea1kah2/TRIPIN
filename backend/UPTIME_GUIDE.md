# Panduan Mengatasi Cold Start Render (Free Tier)

Secara default, Render Free Tier akan "tertidur" (*spin down*) jika tidak ada request masuk selama 15 menit. Request pertama setelah tidur membutuhkan waktu ~25-45 detik untuk *spin up* (cold start).

Agar backend Tripy selalu **cepat dan responsif kapan saja**, server Render perlu diping secara otomatis setiap 5 menit.

---

## Cara Setting Ping Gratis (UptimeRobot)

1. Buka [https://uptimerobot.com](https://uptimerobot.com) dan buat akun gratis (bisa Sign In dengan Google).
2. Klik tombol **"+ Add New Monitor"**.
3. Isi data berikut:
   - **Monitor Type:** `HTTP(s)`
   - **Friendly Name:** `TRIPIN Backend Health`
   - **URL (or IP):** `https://tripin-backend.onrender.com/health`
   - **Monitoring Interval:** `5 minutes`
4. Klik **"Create Monitor"**.

---

## Opsional: Pencarian Web Real-time Penuh (Tavily — Gratis 1.000 cari/bulan)

Secara bawaan, Tripy sudah mendukung **cuaca real-time (Open-Meteo)** dan **ensiklopedia (Wikipedia ID/EN)** tanpa API key.
Jika ingin Tripy juga bisa mencari **berita terbaru, jam buka, atau harga terkini di seluruh web**:

1. Daftar gratis di [https://tavily.com](https://tavily.com) dan salin API key (`tvly-...`).
2. Di Render Dashboard → service `tripin-backend` → tab **Environment**, tambahkan:
   - `TAVILY_API_KEY` = `tvly-...`
3. Klik **Save Changes** — fitur pencarian web real-time otomatis aktif tanpa rebuild APK/IPA!
