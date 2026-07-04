import pandas as pd
import re
import os
import pickle
from flask import Flask, request, jsonify
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.ensemble import RandomForestClassifier

# --- SETUP DAN TRAINING MODEL (Dijalankan sekali saat server start) ---

print("="*40)
print("     MEMUAT DAN MELATIH MODEL AI DUITRAPI...     ")
print("="*40)

# 1. LOAD DATASET
script_dir = os.path.dirname(os.path.abspath(__file__))
dataset_path = os.path.join(script_dir, 'dataset_duitrapi.csv')
df = pd.read_csv(dataset_path)

# 2. FUNGSI PEMBERSIHAN TEKS
def clean_text(text):
    text = text.lower()
    text = re.sub(r'[^a-z\s]', '', text)
    return text

df['Deskripsi_Clean'] = df['Deskripsi'].apply(clean_text)

# 3. FITUR & TARGET
X = df['Deskripsi_Clean']
y = df['Kategori']

# 4. UBAH TEKS MENJADI ANGKA (TF-IDF Vectorization)
vectorizer = TfidfVectorizer()
X_vectorized = vectorizer.fit_transform(X)

# 5. TRAINING MODEL RANDOM FOREST
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X_vectorized, y)

print("MODEL SIAP MENERIMA REQUEST!")
print("="*40)


# --- SETUP SERVER API ---
app = Flask(__name__)

@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.get_json()
        if not data or 'deskripsi' not in data:
            return jsonify({'error': 'Input tidak valid. Pastikan mengirim JSON dengan key "deskripsi".'}), 400

        # Ambil deskripsi dari request
        deskripsi_baru = data['deskripsi']

        # Lakukan prediksi menggunakan model yang sudah dilatih
        teks_bersih = clean_text(deskripsi_baru)
        teks_vector = vectorizer.transform([teks_bersih])
        hasil_prediksi = model.predict(teks_vector)
        
        # Kirim hasil dalam format JSON
        return jsonify({'kategori': hasil_prediksi[0]})

    except Exception as e:
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    # Jalankan server di localhost port 5000
    # Host '0.0.0.0' agar bisa diakses dari emulator/device di jaringan yang sama
    app.run(host='0.0.0.0', port=5000, debug=True)
