from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from pydantic import BaseModel
import joblib
import os
import re
import numpy as np

# ---------------------------------------------------------------------------
# Model & Vectorizer Loading
# ---------------------------------------------------------------------------

script_dir = os.path.dirname(os.path.abspath(__file__))
model_path = os.path.join(script_dir, "ai_model", "model_duitrapi.pkl")
vectorizer_path = os.path.join(script_dir, "ai_model", "vectorizer_duitrapi.pkl")

model = None
vectorizer = None


def load_ml_assets() -> tuple:
    """Load model and vectorizer from disk. Returns (model, vectorizer)."""
    try:
        m = joblib.load(model_path)
        v = joblib.load(vectorizer_path)
        print("✓ Model berhasil dimuat dari:", model_path)
        print("✓ Vectorizer berhasil dimuat dari:", vectorizer_path)
        return m, v
    except FileNotFoundError as e:
        print(f"❌ File model tidak ditemukan: {e}")
        return None, None
    except Exception as e:
        print(f"❌ Gagal memuat model: {e}")
        return None, None


# ---------------------------------------------------------------------------
# Lifespan (startup / shutdown)
# ---------------------------------------------------------------------------

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Load ML assets on startup."""
    global model, vectorizer
    print("=" * 50)
    print("🚀 DuitRapi AI Backend — Starting up...")
    print("=" * 50)
    model, vectorizer = load_ml_assets()
    print(f"   Model loaded    : {model is not None}")
    print(f"   Vectorizer loaded: {vectorizer is not None}")
    print("=" * 50)
    yield
    print("🛑 DuitRapi AI Backend — Shutting down.")


# ---------------------------------------------------------------------------
# FastAPI Application
# ---------------------------------------------------------------------------

app = FastAPI(
    title="DuitRapi AI Backend",
    description="Backend AI untuk klasifikasi kategori transaksi keuangan",
    version="1.0.0",
    lifespan=lifespan,
)

# ---------------------------------------------------------------------------
# CORS
# Mengizinkan semua origin agar Flutter (Android / iOS / Web) dapat mengakses.
# Jika ingin membatasi, ganti allow_origins dengan daftar domain spesifik.
# Contoh: ["https://duitrapi.vercel.app", "com.duitrapi.app://"]
# ---------------------------------------------------------------------------

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,   # Harus False jika allow_origins=["*"]
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type", "Accept"],
)

# ---------------------------------------------------------------------------
# Schemas
# ---------------------------------------------------------------------------


class PrediksiRequest(BaseModel):
    deskripsi: str


class PrediksiResponse(BaseModel):
    kategori: str
    confidence: float


# ---------------------------------------------------------------------------
# Utilities
# ---------------------------------------------------------------------------


def clean_text(text: str) -> str:
    """Normalisasi teks: lowercase, hapus karakter non-alfabet."""
    text = str(text).lower()
    text = re.sub(r"[^a-z\s]", "", text)
    return text.strip()


# ---------------------------------------------------------------------------
# Endpoints
# ---------------------------------------------------------------------------


@app.get("/")
async def root():
    """Root endpoint — konfirmasi server berjalan."""
    return {
        "app": "DuitRapi AI Backend",
        "version": "1.0.0",
        "status": "running",
    }


@app.get("/health")
async def health_check():
    """Health check endpoint — digunakan Flutter untuk cek koneksi."""
    return {
        "status": "running",
        "model_loaded": model is not None,
        "vectorizer_loaded": vectorizer is not None,
    }


@app.post("/predict", response_model=PrediksiResponse)
async def predict(request: PrediksiRequest):
    """Endpoint prediksi kategori transaksi menggunakan Random Forest."""

    # Validasi model tersedia
    if model is None or vectorizer is None:
        raise HTTPException(
            status_code=503,
            detail="Model AI belum tersedia. Coba beberapa saat lagi.",
        )

    # Validasi input
    teks_bersih = clean_text(request.deskripsi)
    if not teks_bersih:
        raise HTTPException(
            status_code=422,
            detail="Deskripsi tidak boleh kosong atau hanya berisi karakter khusus.",
        )

    try:
        # Vektorisasi
        teks_vector = vectorizer.transform([teks_bersih])

        # Prediksi kategori
        prediksi = str(model.predict(teks_vector)[0])

        # Hitung confidence dari probabilitas
        probabilitas = model.predict_proba(teks_vector)[0]
        confidence = float(round(float(np.max(probabilitas)), 3))

        return PrediksiResponse(kategori=prediksi, confidence=confidence)

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Terjadi kesalahan saat memproses prediksi: {str(e)}",
        )


@app.get("/categories")
async def get_categories():
    """Daftar kategori yang dikenali oleh model."""
    if model is None:
        raise HTTPException(status_code=503, detail="Model belum tersedia.")
    categories = [str(c) for c in model.classes_]
    return {"categories": categories}


# ---------------------------------------------------------------------------
# Entry Point
# Render menggunakan PORT environment variable.
# Locally: python api_backend.py
# ---------------------------------------------------------------------------

if __name__ == "__main__":
    import uvicorn

    port = int(os.environ.get("PORT", 8000))
    uvicorn.run("api_backend:app", host="0.0.0.0", port=port, reload=False)
