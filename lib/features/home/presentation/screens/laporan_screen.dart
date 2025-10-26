import 'package:flutter/material.dart';

class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Laporan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Report Types Grid
              const Text(
                'Jenis Laporan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _buildReportCard(
                      title: 'Laporan Harian',
                      subtitle: 'Aktivitas hari ini',
                      icon: Icons.today,
                      color: Colors.blue,
                      onTap: () => _showReportDetail(context, 'Laporan Harian'),
                    ),
                    _buildReportCard(
                      title: 'Laporan Mingguan',
                      subtitle: 'Ringkasan 7 hari',
                      icon: Icons.date_range,
                      color: Colors.green,
                      onTap: () => _showReportDetail(context, 'Laporan Mingguan'),
                    ),
                    _buildReportCard(
                      title: 'Inventori',
                      subtitle: 'Status stok barang',
                      icon: Icons.inventory,
                      color: Colors.orange,
                      onTap: () => _showReportDetail(context, 'Laporan Inventori'),
                    ),
                    _buildReportCard(
                      title: 'Performa Tim',
                      subtitle: 'Produktivitas staff',
                      icon: Icons.people,
                      color: Colors.purple,
                      onTap: () => _showReportDetail(context, 'Laporan Performa Tim'),
                    ),
                    _buildReportCard(
                      title: 'Kapasitas Gudang',
                      subtitle: 'Utilisasi ruang',
                      icon: Icons.storage,
                      color: Colors.teal,
                      onTap: () => _showReportDetail(context, 'Laporan Kapasitas'),
                    ),
                    _buildReportCard(
                      title: 'Optimasi',
                      subtitle: 'Hasil optimasi',
                      icon: Icons.tune,
                      color: Colors.indigo,
                      onTap: () => _showReportDetail(context, 'Laporan Optimasi'),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Recent Reports
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Laporan Terbaru',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            // TODO: Navigate to all reports
                          },
                          child: Text(
                            'Lihat Semua',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildRecentReportItem(
                      'Laporan Harian - 16 Oktober 2025',
                      'Generated 2 jam yang lalu',
                      Icons.description,
                      Colors.blue,
                    ),
                    _buildRecentReportItem(
                      'Optimasi Gudang A Selesai',
                      'Generated 4 jam yang lalu',
                      Icons.tune,
                      Colors.green,
                    ),
                    _buildRecentReportItem(
                      'Laporan Inventori Mingguan',
                      'Generated 1 hari yang lalu',
                      Icons.inventory,
                      Colors.orange,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentReportItem(String title, String subtitle, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // TODO: Download or view report
            },
            icon: Icon(
              Icons.download,
              color: Colors.grey[400],
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDetail(BuildContext context, String reportType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reportType),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fitur $reportType akan diimplementasikan dengan:'),
            const SizedBox(height: 8),
            const Text('• Filter tanggal'),
            const Text('• Export PDF/Excel'),
            const Text('• Grafik interaktif'),
            const Text('• Data real-time'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}