# 🚀 DuitRapi — Panduan Deployment ke Render
## Untuk: GitHub RachmatRobby

---

## Struktur Repository yang Harus Anda Push

```
DuitRapi/                        ← ROOT REPOSITORY
│
├── api_backend.py               ✅ Backend FastAPI (sudah diperbaiki)
├── requirements.txt             ✅ Dependencies Python (baru dibuat)
├── Procfile                     ✅ Konfigurasi start command Render
├── render.yaml                  ✅ Konfigurasi Render (Infrastructure as Code)
├── runtime.txt                  ✅ Versi Python (3.11.9)
├── .gitignore                   ✅ File yang diabaikan Git
├── start_api.bat                (tetap ada, untuk development lokal)
│
├── ai_model/
│   ├── model_duitrapi.pkl       ✅ WAJIB ada (model Random Forest ~3.7MB)
│   ├── vectorizer_duitrapi.pkl  ✅ WAJIB ada (TF-IDF vectorizer)
│   ├── dataset_duitrapi.csv     (opsional)
│   ├── train_duitrapi.py        (opsional)
│   └── api.py                   (versi lama Flask — tidak digunakan)
│
└── duitrapi_app/                ← Flutter App
    ├── lib/
    │   ├── config/
    │   │   └── app_config.dart  ✅ URL config terpusat (baru dibuat)
    │   ├── services/
    │   │   └── api_service.dart ✅ HTTP service layer (baru dibuat)
    │   ├── pages/
    │   │   ├── input_page.dart  ✅ Sudah diperbaiki (hapus hardcoded IP)
    │   │   └── ...
    │   └── database/
    │       └── database_helper.dart ✅ Password SHA-256 hashing
    └── android/
        ├── app/src/main/
        │   ├── AndroidManifest.xml     ✅ INTERNET permission ditambahkan
        │   └── res/xml/
        │       └── network_security_config.xml ✅ HTTPS policy
        └── app/build.gradle.kts       ✅ applicationId diganti
```

---

## LANGKAH 1 — Inisialisasi Git di Lokal

Buka terminal di folder `D:\Rob\Duit_Rapi` dan jalankan:

```bash
cd D:\Rob\Duit_Rapi

# Inisialisasi Git (jika belum pernah)
git init

# Tambahkan semua file
git add .

# Commit pertama
git commit -m "feat: initial production-ready setup for Render deployment"
```

---

## LANGKAH 2 — Buat Repository di GitHub

1. Buka https://github.com/new
2. Login sebagai **RachmatRobby**
3. Isi:
   - **Repository name**: `duit-rapi`
   - **Visibility**: Public (agar Render bisa akses gratis)
   - **Jangan** centang "Add README" atau "Add .gitignore"
4. Klik **Create repository**

---

## LANGKAH 3 — Push ke GitHub

Setelah repository dibuat, jalankan di terminal:

```bash
# Hubungkan lokal ke GitHub
git remote add origin https://github.com/RachmatRobby/duit-rapi.git

# Push ke GitHub
git branch -M main
git push -u origin main
```

Verifikasi: buka https://github.com/RachmatRobby/duit-rapi — pastikan semua file terlihat.

---

## LANGKAH 4 — Deploy ke Render

### 4a. Buat akun Render (jika belum)
- https://render.com → Sign up with GitHub (agar auto-connect)

### 4b. Buat Web Service baru di Render

1. Login ke https://dashboard.render.com
2. Klik **"New +"** → **"Web Service"**
3. Pilih **"Build and deploy from a Git repository"**
4. Connect GitHub → Cari repo **`RachmatRobby/duit-rapi`** → klik **Connect**

### 4c. Konfigurasi Web Service

Isi form dengan konfigurasi berikut:

| Field | Value |
|-------|-------|
| **Name** | `duitrapi-backend` |
| **Region** | Singapore (terdekat dari Indonesia) |
| **Branch** | `main` |
| **Runtime** | Python 3 |
| **Build Command** | `pip install -r requirements.txt` |
| **Start Command** | `uvicorn api_backend:app --host 0.0.0.0 --port $PORT` |
| **Plan** | Free |

> **Catatan**: Render Free Plan akan "sleep" setelah 15 menit tidak ada request.
> Request pertama setelah sleep akan memakan waktu ~30-50 detik (cold start).
> Ini normal untuk Free Plan. Untuk production nyata, upgrade ke Starter ($7/bulan).

5. Klik **"Create Web Service"**

---

## LANGKAH 5 — Tunggu Build Selesai

Render akan:
1. Clone repository dari GitHub
2. Install dependencies (`pip install -r requirements.txt`)
3. Start server (`uvicorn api_backend:app ...`)
4. Load model `.pkl`

Proses ini ~3-5 menit untuk build pertama.

Cek log di dashboard Render. Jika berhasil, Anda akan melihat:
```
✓ Model berhasil dimuat dari: .../ai_model/model_duitrapi.pkl
✓ Vectorizer berhasil dimuat dari: .../ai_model/vectorizer_duitrapi.pkl
INFO:     Application startup complete.
INFO:     Uvicorn running on http://0.0.0.0:XXXXX
```

---

## LANGKAH 6 — Dapatkan URL Render dan Update Flutter

Setelah deploy berhasil, Render akan memberikan URL seperti:
```
https://duitrapi-backend.onrender.com
```

### Update URL di Flutter

Buka file: `duitrapi_app/lib/config/app_config.dart`

Ganti nilai `defaultValue`:
```dart
// SEBELUM:
defaultValue: 'https://duitrapi-backend.onrender.com',

// SESUDAH (ganti dengan URL Render Anda yang sebenarnya):
defaultValue: 'https://duitrapi-backend-XXXX.onrender.com',
```

Contoh URL asli: `https://duitrapi-backend-abc1.onrender.com`

### Verifikasi URL

Buka browser dan akses:
```
https://duitrapi-backend-XXXX.onrender.com/health
```

Jika berhasil, response akan:
```json
{
  "status": "running",
  "model_loaded": true,
  "vectorizer_loaded": true
}
```

---

## LANGKAH 7 — Build APK Android

Setelah URL Render dikonfirmasi benar di `app_config.dart`, build APK:

```bash
cd D:\Rob\Duit_Rapi\duitrapi_app

# Build APK production
flutter build apk --release

# APK akan tersedia di:
# build\app\outputs\flutter-apk\app-release.apk
```

Install APK ke HP Android manapun — aplikasi akan terhubung ke Render.

---

## LANGKAH 8 — Verifikasi End-to-End

Di HP Android, buka aplikasi dan:
1. Tap **"Test API Connection"** → harus muncul "✅ Backend AI terhubung!"
2. Ketik deskripsi transaksi (contoh: "Nasi Padang") → kategori harus muncul otomatis
3. Input nominal → simpan → transaksi tersimpan di database lokal HP

---

## Cara Redeploy (setelah update kode)

```bash
# Edit file yang diperlukan
# Lalu:
git add .
git commit -m "fix: deskripsi perubahan"
git push origin main
```

Render akan otomatis detect push baru dan redeploy (karena `autoDeploy: true`).

---

## Cara Melihat Log di Render

1. Buka https://dashboard.render.com
2. Klik service `duitrapi-backend`
3. Klik tab **"Logs"**
4. Log real-time akan terlihat di sana

---

## Troubleshooting

### Backend tidak start / model gagal load
- Pastikan file `ai_model/model_duitrapi.pkl` dan `ai_model/vectorizer_duitrapi.pkl` ikut ter-push ke GitHub
- Cek: `git status` → pastikan file `.pkl` tidak di dalam `.gitignore`

### Flutter "API Offline" walaupun backend running
1. Pastikan URL di `app_config.dart` sudah benar (copy-paste dari Render dashboard)
2. Pastikan build APK dilakukan **setelah** URL diubah
3. Test URL di browser HP → harus bisa akses `/health`

### Cold Start (loading lama pertama kali)
- Normal di Free Plan. Request pertama setelah tidur ~30-50 detik.
- Timeout di `ApiService` sudah diset 30 detik untuk mengakomodasi ini.

---

## Environment Variables (Opsional)

Untuk sekarang, tidak ada environment variable yang diperlukan.
Model dimuat dari file `.pkl` yang sudah ada di repository.

Jika di masa depan butuh secret key (misal: API authentication):
1. Render Dashboard → Service → Environment
2. Tambah key-value
3. Akses di Python: `os.environ.get('MY_SECRET_KEY')`
