import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/database_helper.dart';

class HomePage extends StatefulWidget {
  final int userId;

  const HomePage({super.key, required this.userId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Map<String, dynamic>>> _transaksiFuture;
  late Future<List<Map<String, dynamic>>> _kategoriTotalFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _transaksiFuture = DatabaseHelper.instance.queryAllTransaksi(widget.userId);
      _kategoriTotalFuture = DatabaseHelper.instance.getTotalPerKategori(widget.userId);
    });
  }

  double _getTotalPengeluaran(List<Map<String, dynamic>> transaksi) {
    return transaksi.fold<double>(0, (sum, item) => sum + (item['nominal'] as num).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard DuitRapi"),
        actions: [
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshData(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _transaksiFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 400, child: Center(child: CircularProgressIndicator()));
              }

              final transaksi = snapshot.data ?? [];
              final totalPengeluaran = _getTotalPengeluaran(transaksi);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CARD RINGKASAN SALDO
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.teal, Colors.teal.shade300],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.teal.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total Pengeluaran Bulan Ini", style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text(
                          "Rp ${totalPengeluaran.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}",
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            const Icon(Icons.trending_down, color: Colors.white70, size: 16),
                            const SizedBox(width: 5),
                            Text("${transaksi.length} transaksi tercatat", style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text("Statistik Pengeluaran", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),

                  // GRAFIK PENGELUARAN
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _kategoriTotalFuture,
                    builder: (context, chartSnapshot) {
                      final kategoriData = chartSnapshot.data ?? [];

                      if (kategoriData.isEmpty) {
                        return Container(
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(child: Text('Belum ada data transaksi')),
                        );
                      }

                      return AspectRatio(
                        aspectRatio: 1.7,
                        child: BarChart(
                          BarChartData(
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() < kategoriData.length) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8.0),
                                        child: Text(
                                          kategoriData[value.toInt()]['kategori'].toString().substring(0, 3),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                            ),
                            barGroups: List.generate(
                              kategoriData.length,
                              (index) => BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: (kategoriData[index]['total'] as num).toDouble(),
                                    color: Colors.teal,
                                    width: 18,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 30),
                  const Text("Transaksi Terakhir", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),

                  // LIST TRANSAKSI TERAKHIR
                  if (transaksi.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: Text('Tidak ada transaksi. Mulai input transaksi baru!')),
                    )
                  else
                    ...transaksi.take(5).map((tx) => _buildTransactionItem(
                      tx['deskripsi'] as String,
                      tx['kategori'] as String,
                      "- Rp ${(tx['nominal'] as num).toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}",
                      _getKategoryColor(tx['kategori'] as String),
                    )),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Color _getKategoryColor(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'makan':
        return Colors.orange;
      case 'transportasi':
        return Colors.blue;
      case 'tagihan':
        return Colors.red;
      case 'hiburan':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }

  Widget _buildTransactionItem(String title, String category, String amount, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Icon(Icons.shopping_bag, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(category),
        trailing: Text(amount, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      ),
    );
  }
}