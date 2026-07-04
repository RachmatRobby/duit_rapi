/// AppConfig — Konfigurasi terpusat untuk seluruh aplikasi DuitRapi.
///
/// URL backend dapat diganti tanpa menyentuh kode bisnis.
/// Cara penggunaan saat build:
///
///   Development lokal (WiFi sama dengan laptop):
///     flutter run --dart-define=API_BASE_URL=http://192.168.1.2:8000
///
///   Production (Render):
///     flutter build apk --dart-define=API_BASE_URL=https://duitrapi-backend.onrender.com
///
/// Jika tidak ada --dart-define, nilai defaultnya adalah URL Render production.
class AppConfig {
  AppConfig._(); // Prevent instantiation

  /// Base URL backend FastAPI.
  /// Nilai ini diambil dari --dart-define=API_BASE_URL saat build.
  /// Default: URL Render production.
  ///
  /// PENTING: Setelah backend berhasil di-deploy ke Render, ganti nilai
  /// default di bawah ini dengan URL Render Anda yang sebenarnya.
  /// Contoh: https://duitrapi-backend.onrender.com
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  /// Timeout untuk health check (detik)
  static const int healthCheckTimeoutSeconds = 15;

  /// Timeout untuk prediksi AI (detik)
  static const int predictTimeoutSeconds = 30;

  /// Endpoint paths
  static const String healthEndpoint = '/health';
  static const String predictEndpoint = '/predict';
  static const String categoriesEndpoint = '/categories';
}
