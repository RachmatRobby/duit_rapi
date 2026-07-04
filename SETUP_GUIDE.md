# 🚀 Setup Guide - Duit Rapi AI Backend

## Problem yang Diselesaikan
- ✅ AI sekarang menggunakan model terlatih (RandomForest) bukan hardcoded keywords
- ✅ Semua kategori terdeteksi dengan benar (Makan, Transportasi, Tagihan, Hiburan, dll)
- ✅ Menampilkan confidence/akurasi prediksi

---

## Step 1: Train AI Model

```bash
cd d:\Project Coolyeah\Duit_Rapi
source .venv/Scripts/activate  # Aktivasi virtual env
python ai_model/train_duitrapi.py
```

**Output yang diharapkan:**
```
========================================
      HASIL TRAINING AI DUITRAPI      
========================================
Total Data      : 500 baris
Akurasi Model   : 95.00%
...
Model disimpan di: ...\model_duitrapi.pkl
Vectorizer disimpan di: ...\vectorizer_duitrapi.pkl
```

---

## Step 2: Jalankan API Backend

**Install FastAPI terlebih dahulu:**
```bash
pip install fastapi uvicorn
```

**Jalankan API:**
```bash
cd d:\Project Coolyeah\Duit_Rapi
python api_backend.py
```

**Output yang diharapkan:**
```
✓ Model dan Vectorizer berhasil dimuat
🚀 Starting API Backend...
INFO:     Uvicorn running on http://0.0.0.0:8000
```

---

## Step 3: Update Flutter App

**⚠️ PENTING: Ganti IP Address**

Edit file: `lib/pages/input_page.dart`

Ubah line ini dengan IP address laptop kamu:
```dart
static const String API_URL = "http://YOUR_PC_IP_ADDRESS:8000";
```

**Cara cari IP address:**

### Windows:
```bash
ipconfig
```
Cari `IPv4 Address` di bagian Ethernet/WiFi (contoh: `192.168.1.100`)

### Linux/Mac:
```bash
ifconfig
```

**Contoh:**
```dart
static const String API_URL = "http://192.168.1.100:8000";
```

---

## Step 4: Test API (Opsional)

Buka browser atau gunakan curl:

```bash
curl -X POST http://localhost:8000/predict \
  -H "Content-Type: application/json" \
  -d "{\"deskripsi\": \"nonton film bioskop\"}"
```

**Expected Response:**
```json
{
  "kategori": "Hiburan",
  "confidence": 0.892
}
```

---

## Step 5: Jalankan Flutter App

```bash
cd d:\Project Coolyeah\Duit_Rapi\duitrapi_app
flutter pub get
flutter run
```

---

## Troubleshooting

### ❌ "API Offline"
- Pastikan API backend masih running di terminal
- Pastikan IP address sudah benar
- Cek firewall tidak memblokir port 8000

### ❌ "Model tidak dimuat"
- Jalankan `train_duitrapi.py` terlebih dahulu
- Pastikan file `model_duitrapi.pkl` dan `vectorizer_duitrapi.pkl` ada di folder `ai_model/`

### ❌ Prediksi lambat
- Normal untuk request pertama (cold start)
- Pastikan model berhasil diload (check console)

---

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/predict` | POST | Prediksi kategori transaksi |
| `/health` | GET | Check API status |
| `/categories` | GET | List semua kategori |

---

## File Structure

```
Duit_Rapi/
├── ai_model/
│   ├── train_duitrapi.py          # Training script
│   ├── dataset_duitrapi.csv       # Training data
│   ├── model_duitrapi.pkl         # Model (generated)
│   └── vectorizer_duitrapi.pkl    # Vectorizer (generated)
├── api_backend.py                 # FastAPI backend
└── duitrapi_app/
    └── lib/pages/
        └── input_page.dart        # Updated Flutter UI
```

---

**Happy coding! 🎉**
