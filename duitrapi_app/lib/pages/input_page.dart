import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../database/database_helper.dart';

class InputTransaksiPage extends StatefulWidget {
  final int userId;

  const InputTransaksiPage({super.key, required this.userId});

  @override
  State<InputTransaksiPage> createState() => _InputTransaksiPageState();
}

class _InputTransaksiPageState extends State<InputTransaksiPage> {
  final TextEditingController _deskripsiController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();

  String _kategoriTerdeteksi = '-';
  double _confidence = 0.0;
  bool _isCheckingApi = false;
  bool _isProcessingAI = false;

  // -------------------------------------------------------------------------
  // Test API Connection
  // -------------------------------------------------------------------------

  Future<void> _checkAPIHealth() async {
    if (_isCheckingApi) return;
    setState(() => _isCheckingApi = true);

    final status = await ApiService.checkHealth();
    if (!mounted) return;

    setState(() => _isCheckingApi = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ApiService.statusMessage(status)),
        backgroundColor:
            status == ApiStatus.connected ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // AI Prediction
  // -------------------------------------------------------------------------

  Future<void> _prosesAI(String teks) async {
    if (teks.trim().isEmpty) {
      setState(() {
        _kategoriTerdeteksi = '-';
        _confidence = 0.0;
      });
      return;
    }

    setState(() {
      _isProcessingAI = true;
      _kategoriTerdeteksi = 'Menganalisis...';
      _confidence = 0.0;
    });

    final result = await ApiService.predict(teks.trim());

    if (!mounted) return;

    setState(() {
      _isProcessingAI = false;
      if (result != null) {
        _kategoriTerdeteksi = result.kategori;
        _confidence = result.confidence;
      } else {
        _kategoriTerdeteksi = 'AI Offline';
        _confidence = 0.0;
      }
    });
  }

  // -------------------------------------------------------------------------
  // Save Transaction
  // -------------------------------------------------------------------------

  Future<void> _simpanTransaksi() async {
    final deskripsi = _deskripsiController.text.trim();
    final hargaText = _hargaController.text.trim();

    if (deskripsi.isEmpty || hargaText.isEmpty) {
      _showSnackbar('❌ Deskripsi dan harga tidak boleh kosong', Colors.red);
      return;
    }

    if (_isProcessingAI) {
      _showSnackbar('⏳ Tunggu sampai AI selesai menganalisis', Colors.orange);
      return;
    }

    if (_kategoriTerdeteksi == '-' || _kategoriTerdeteksi == 'AI Offline') {
      _showSnackbar(
        '❌ Kategori belum terdeteksi. Pastikan koneksi internet aktif dan coba lagi.',
        Colors.red,
      );
      return;
    }

    try {
      final harga = double.parse(hargaText);
      final tanggal = DateTime.now().toIso8601String();

      await DatabaseHelper.instance.insertTransaksi(widget.userId, {
        'deskripsi': deskripsi,
        'nominal': harga,
        'kategori': _kategoriTerdeteksi,
        'tanggal': tanggal,
      });

      _deskripsiController.clear();
      _hargaController.clear();
      setState(() {
        _kategoriTerdeteksi = '-';
        _confidence = 0.0;
      });

      if (mounted) {
        _showSnackbar('✅ Transaksi berhasil disimpan!', Colors.green);
      }
    } on FormatException {
      _showSnackbar('❌ Nominal harga tidak valid', Colors.red);
    } catch (e) {
      _showSnackbar('❌ Gagal menyimpan transaksi', Colors.red);
    }
  }

  void _showSnackbar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Test Connection Button ---
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton.icon(
                onPressed: _isCheckingApi ? null : _checkAPIHealth,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: _isCheckingApi
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_queue, size: 18),
                label: Text(
                  _isCheckingApi ? 'Mengecek...' : 'Test API Connection',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- Deskripsi ---
            const Text(
              'Apa yang kamu beli?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _deskripsiController,
              decoration: InputDecoration(
                hintText: 'Contoh: Nasi Padang atau Bensin Motor',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.edit_note),
              ),
              onChanged: _prosesAI,
            ),

            const SizedBox(height: 20),

            // --- Nominal ---
            const Text(
              'Nominal Harga',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Rp 0',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.payments_outlined),
              ),
            ),

            const SizedBox(height: 30),

            // --- AI Prediction Card ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.teal.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isProcessingAI)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.teal,
                          ),
                        )
                      else
                        const Icon(
                          Icons.auto_awesome,
                          color: Colors.teal,
                          size: 20,
                        ),
                      const SizedBox(width: 8),
                      const Text(
                        'Prediksi Kategori AI',
                        style: TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _kategoriTerdeteksi,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Akurasi: ${(_confidence * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.teal.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- Save Button ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _simpanTransaksi,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'SIMPAN TRANSAKSI',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _deskripsiController.dispose();
    _hargaController.dispose();
    super.dispose();
  }
}