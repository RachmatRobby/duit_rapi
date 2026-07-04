import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

/// Hasil prediksi AI dari backend.
class PrediksiResult {
  final String kategori;
  final double confidence;

  const PrediksiResult({required this.kategori, required this.confidence});
}

/// Status koneksi backend.
enum ApiStatus { connected, offline, modelNotLoaded }

/// ApiService — Service layer terpusat untuk semua komunikasi ke backend.
///
/// Semua HTTP request ke FastAPI melewati class ini.
/// Tidak ada logika HTTP di halaman Flutter secara langsung.
class ApiService {
  ApiService._(); // Prevent instantiation — gunakan static methods

  static final String _base = AppConfig.baseUrl;

  // -------------------------------------------------------------------------
  // Health Check
  // -------------------------------------------------------------------------

  /// Mengecek apakah backend online dan model AI sudah dimuat.
  static Future<ApiStatus> checkHealth() async {
    try {
      final uri = Uri.parse('$_base${AppConfig.healthEndpoint}');
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(Duration(seconds: AppConfig.healthCheckTimeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final modelLoaded = data['model_loaded'] as bool? ?? false;
        final vectorizerLoaded = data['vectorizer_loaded'] as bool? ?? false;
        if (modelLoaded && vectorizerLoaded) {
          return ApiStatus.connected;
        } else {
          return ApiStatus.modelNotLoaded;
        }
      }
      return ApiStatus.offline;
    } catch (_) {
      return ApiStatus.offline;
    }
  }

  // -------------------------------------------------------------------------
  // Predict
  // -------------------------------------------------------------------------

  /// Mengirim deskripsi transaksi ke backend dan mendapat prediksi kategori.
  ///
  /// Returns [PrediksiResult] jika berhasil.
  /// Returns null jika backend offline atau terjadi error.
  static Future<PrediksiResult?> predict(String deskripsi) async {
    try {
      final uri = Uri.parse('$_base${AppConfig.predictEndpoint}');
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'deskripsi': deskripsi}),
          )
          .timeout(Duration(seconds: AppConfig.predictTimeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return PrediksiResult(
          kategori: data['kategori'] as String,
          confidence: (data['confidence'] as num).toDouble(),
        );
      } else if (response.statusCode == 422) {
        // Unprocessable entity — input tidak valid
        return null;
      } else if (response.statusCode == 503) {
        // Model belum siap
        return null;
      }
      return null;
    } on Exception {
      return null;
    }
  }

  // -------------------------------------------------------------------------
  // Get Categories
  // -------------------------------------------------------------------------

  /// Mengambil daftar kategori yang dikenali model.
  static Future<List<String>> getCategories() async {
    try {
      final uri = Uri.parse('$_base${AppConfig.categoriesEndpoint}');
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(Duration(seconds: AppConfig.healthCheckTimeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final cats = data['categories'] as List<dynamic>;
        return cats.map((e) => e.toString()).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // -------------------------------------------------------------------------
  // User-friendly error messages
  // -------------------------------------------------------------------------

  static String statusMessage(ApiStatus status) {
    switch (status) {
      case ApiStatus.connected:
        return '✅ Backend AI terhubung!';
      case ApiStatus.modelNotLoaded:
        return '⚠️ Backend online tapi model AI belum siap. Tunggu sebentar.';
      case ApiStatus.offline:
        return '❌ Backend AI tidak dapat dijangkau. Periksa koneksi internet.';
    }
  }
}
