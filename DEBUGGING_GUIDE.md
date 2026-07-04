# 🔧 Debugging Guide - API Connection Timeout

## Problem: "API Offline" or "TimeoutException after 0:00:10.000000"

### ❌ Common Causes:

1. **API Backend is not running** ← Most common!
2. **Wrong IP address in Flutter app**
3. **Firewall blocking port 8000**
4. **Android emulator can't reach PC**

---

## Solution Checklist

### ✅ 1. Start the API Backend

**Option A: Using Batch Script (Recommended)**
```bash
cd d:\Project Coolyeah\Duit_Rapi
start_api.bat
```

**Option B: Manual**
```bash
cd d:\Project Coolyeah\Duit_Rapi
source .venv\Scripts\activate
python api_backend.py
```

**Expected Output:**
```
==================================================
🚀 Starting API Backend...
==================================================
✓ Model Loaded: True
✓ Vectorizer Loaded: True

📱 Update your Flutter app with this IP:
   http://192.168.1.5:8000

Edit input_page.dart line ~14:
   static const String API_URL = "http://192.168.1.5:8000";
==================================================
✓ Server running... Press CTRL+C to stop
```

### ✅ 2. Find Your PC's IP Address

```bash
ipconfig
```

Find the line: `IPv4 Address: 192.168.X.X`

**❌ DO NOT use:** `localhost`, `127.0.0.1`  
**✅ USE:** Your actual IP like `192.168.1.5`

### ✅ 3. Update Flutter App

Edit: [input_page.dart](input_page.dart#L14)

Replace this line:
```dart
static const String API_URL = "http://192.168.1.100:8000";
```

With YOUR IP from Step 2:
```dart
static const String API_URL = "http://192.168.1.5:8000";
```

### ✅ 4. Test Connection in Flutter

Click the **"Test API Connection"** button in the app.

**If it shows "✅ API Backend Connected!"** → Success!  
**If it shows "❌ API Offline"** → Continue below...

---

## Advanced Troubleshooting

### 🔍 Test API from Command Line

```bash
curl -X GET http://YOUR_IP:8000/health
```

Example:
```bash
curl -X GET http://192.168.1.5:8000/health
```

**Expected Response:**
```json
{
  "status": "running",
  "model_loaded": true,
  "vectorizer_loaded": true
}
```

### 🔍 Check Firewall

**Windows Firewall:**
1. Settings → Firewall & Network Protection
2. Allow an app through firewall
3. Add `python.exe` or allow port 8000

### 🔍 Test Prediction Manually

```bash
curl -X POST http://192.168.1.5:8000/predict \
  -H "Content-Type: application/json" \
  -d "{\"deskripsi\": \"nonton film\"}"
```

**Expected Response:**
```json
{
  "kategori": "Hiburan",
  "confidence": 0.89
}
```

### 🔍 Check Model Files

Verify these files exist:
```
d:\Project Coolyeah\Duit_Rapi\ai_model\
├── model_duitrapi.pkl          ✓ Must exist
├── vectorizer_duitrapi.pkl     ✓ Must exist
└── dataset_duitrapi.csv        ✓ Reference
```

If missing, run training:
```bash
cd d:\Project Coolyeah\Duit_Rapi
source .venv\Scripts\activate
python ai_model/train_duitrapi.py
```

---

## Network Diagram

```
┌─────────────────────────────────────────────┐
│  Windows PC (192.168.1.5)                   │
│  ┌─────────────────────────────────────┐   │
│  │ API Backend (api_backend.py)        │   │
│  │ Running on http://0.0.0.0:8000      │   │
│  └─────────────────────────────────────┘   │
└─────────────────────────────────────────────┘
           ↓↑ (Port 8000 open?)
┌─────────────────────────────────────────────┐
│  Android Emulator / Phone                    │
│  ┌─────────────────────────────────────┐   │
│  │ Flutter App (input_page.dart)       │   │
│  │ Connect to: http://192.168.1.5:8000 │   │
│  └─────────────────────────────────────┘   │
└─────────────────────────────────────────────┘
```

---

## Checklist Before Testing

- [ ] API Backend running (terminal shows "Server running")
- [ ] Correct IP address in `input_page.dart`
- [ ] PC and phone/emulator on same WiFi
- [ ] Port 8000 not blocked by firewall
- [ ] Model files exist (`model_duitrapi.pkl`, `vectorizer_duitrapi.pkl`)
- [ ] Test Connection button shows ✅

---

## If Still Not Working

Create an issue with these details:
1. Output of `ipconfig`
2. API terminal output (full screenshot)
3. Flutter error message (exact text)
4. Result of `curl http://YOUR_IP:8000/health`

---

**Good luck! 🚀**
