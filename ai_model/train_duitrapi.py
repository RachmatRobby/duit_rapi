import pandas as pd
import re
import os
import joblib
from sklearn.model_selection import train_test_split
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report

# 1. LOAD DATASET
script_dir = os.path.dirname(os.path.abspath(__file__))
dataset_path = os.path.join(script_dir, 'dataset_duitrapi.csv')

if not os.path.exists(dataset_path):
    print(f"Error: File {dataset_path} tidak ditemukan!")
else:
    df = pd.read_csv(dataset_path)

    # 2. FUNGSI PEMBERSIHAN TEKS
    def clean_text(text):
        text = str(text).lower() 
        text = re.sub(r'[^a-z\s]', '', text) 
        return text

    df['Deskripsi_Clean'] = df['Deskripsi'].apply(clean_text)

    # 3. FITUR & TARGET
    X = df['Deskripsi_Clean']
    y = df['Kategori']

    # 4. UBAH TEKS MENJADI ANGKA (TF-IDF)
    vectorizer = TfidfVectorizer()
    X_vectorized = vectorizer.fit_transform(X)

    # 5. BAGI DATA
    X_train, X_test, y_train, y_test = train_test_split(
        X_vectorized, y, test_size=0.2, random_state=42
    )

    # 6. TRAINING MODEL RANDOM FOREST
    model = RandomForestClassifier(n_estimators=100, random_state=42)
    model.fit(X_train, y_train)

    # 7. EVALUASI
    y_pred = model.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)

    print("="*40)
    print("      HASIL TRAINING AI DUITRAPI      ")
    print("="*40)
    print(f"Total Data      : {len(df)} baris")
    print(f"Akurasi Model   : {accuracy * 100:.2f}%")
    print("-" * 40)
    print("Laporan Detail per Kategori:")
    print(classification_report(y_test, y_pred))

    # 8. SIMULASI PREDIKSI MANUAL
    print("\n--- COBA PREDIKSI TRANSAKSI BARU ---")
    def prediksi_kategori(teks_baru):
        teks_bersih = clean_text(teks_baru)
        teks_vector = vectorizer.transform([teks_bersih])
        hasil = model.predict(teks_vector)
        return hasil[0]

    test_input = "Beli tiket bis ke malang"
    print(f"Input User: '{test_input}'")
    print(f"Hasil Tebakan AI: {prediksi_kategori(test_input)}")

    # 9. EXPORT MODEL (Format .pkl lebih aman untuk versi Python kamu)
    print("\n--- MENYIMPAN MODEL DAN VECTORIZER ---")
    
    model_path = os.path.join(script_dir, 'model_duitrapi.pkl')
    vec_path = os.path.join(script_dir, 'vectorizer_duitrapi.pkl')
    
    joblib.dump(model, model_path)
    joblib.dump(vectorizer, vec_path)
    
    print(f"Model disimpan di: {model_path}")
    print(f"Vectorizer disimpan di: {vec_path}")
    print("\nTraining selesai! File .pkl siap digunakan untuk Backend/FastAPI.")