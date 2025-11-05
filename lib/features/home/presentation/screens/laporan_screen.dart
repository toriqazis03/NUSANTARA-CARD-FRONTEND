import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../reports/data/reports_model.dart';
import '../../../reports/presentation/reports_provider.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ReportsProvider>();
      provider.loadLatestReports();
    });
  }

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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ReportsProvider>().refreshLatestData();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<ReportsProvider>(
          builder: (context, provider, child) {
            return Padding(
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
                          onTap: () => _showDailyReportDetail(context, provider),
                        ),
                        _buildReportCard(
                          title: 'Laporan Mingguan',
                          subtitle: 'Ringkasan 7 hari',
                          icon: Icons.date_range,
                          color: Colors.green,
                          onTap: () => _showWeeklyReportDetail(context, provider),
                        ),
                        _buildReportCard(
                          title: 'Inventori',
                          subtitle: 'Status stok barang',
                          icon: Icons.inventory,
                          color: Colors.orange,
                          onTap: () => _showInventoryReportDetail(context, provider),
                        ),
                        _buildReportCard(
                          title: 'Performa Tim',
                          subtitle: 'Produktivitas staff',
                          icon: Icons.people,
                          color: Colors.purple,
                          onTap: () => _showTeamPerformanceDetail(context, provider),
                        ),
                        _buildReportCard(
                          title: 'Kapasitas Gudang',
                          subtitle: 'Utilisasi ruang',
                          icon: Icons.storage,
                          color: Colors.teal,
                          onTap: () => _showWarehouseCapacityDetail(context, provider),
                        ),
                        _buildReportCard(
                          title: 'Optimasi',
                          subtitle: 'Hasil optimasi',
                          icon: Icons.tune,
                          color: Colors.indigo,
                          onTap: () => _showOptimizationReportDetail(context, provider),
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
                              'Aktivitas Terbaru',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            if (provider.isLoadingLatest)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (provider.latestReports != null && provider.latestReports!.latestActivities.isNotEmpty)
                          ...provider.latestReports!.latestActivities.take(3).map(
                            (activity) => _buildRecentActivityItem(
                              activity.description,
                              _formatTimeAgo(activity.timestamp),
                              _getIconForAction(activity.action),
                              _getColorForAction(activity.action),
                            ),
                          ),
                        if (provider.latestReports == null || provider.latestReports!.latestActivities.isEmpty)
                          _buildRecentReportItem(
                            'Laporan Harian - ${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}',
                            'Generated 2 jam yang lalu',
                            Icons.description,
                            Colors.blue,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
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

  Widget _buildRecentActivityItem(String title, String subtitle, IconData icon, Color color) {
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
        ],
      ),
    );
  }

  // Report detail methods
  void _showDailyReportDetail(BuildContext context, ReportsProvider provider) {
    _showLoadingDialog(context, 'Memuat laporan harian...');
    provider.loadDailyReport().then((_) {
      Navigator.pop(context);
      if (provider.dailyReport != null) {
        _showDailyReportDialog(context, provider.dailyReport!);
      }
    });
  }

  void _showWeeklyReportDetail(BuildContext context, ReportsProvider provider) {
    _showLoadingDialog(context, 'Memuat laporan mingguan...');
    provider.loadWeeklyReport().then((_) {
      Navigator.pop(context);
      if (provider.weeklyReport != null) {
        _showWeeklyReportDialog(context, provider.weeklyReport!);
      }
    });
  }

  void _showInventoryReportDetail(BuildContext context, ReportsProvider provider) {
    _showLoadingDialog(context, 'Memuat laporan inventori...');
    provider.loadInventoryReport().then((_) {
      Navigator.pop(context);
      if (provider.inventoryReport != null) {
        _showInventoryReportDialog(context, provider.inventoryReport!);
      }
    });
  }

  void _showTeamPerformanceDetail(BuildContext context, ReportsProvider provider) {
    _showLoadingDialog(context, 'Memuat laporan performa tim...');
    provider.loadTeamPerformanceReport().then((_) {
      Navigator.pop(context);
      if (provider.teamPerformanceReport != null) {
        _showTeamPerformanceDialog(context, provider.teamPerformanceReport!);
      }
    });
  }

  void _showWarehouseCapacityDetail(BuildContext context, ReportsProvider provider) {
    _showLoadingDialog(context, 'Memuat laporan kapasitas gudang...');
    provider.loadWarehouseCapacityReport().then((_) {
      Navigator.pop(context);
      if (provider.warehouseCapacityReport != null) {
        _showWarehouseCapacityDialog(context, provider.warehouseCapacityReport!);
      }
    });
  }

  void _showOptimizationReportDetail(BuildContext context, ReportsProvider provider) {
    _showLoadingDialog(context, 'Memuat laporan optimasi...');
    provider.loadOptimizationReport().then((_) {
      Navigator.pop(context);
      if (provider.optimizationReport != null) {
        _showOptimizationReportDialog(context, provider.optimizationReport!);
      }
    });
  }

  // Helper methods
  String _formatTimeAgo(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} menit yang lalu';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} jam yang lalu';
      } else {
        return '${difference.inDays} hari yang lalu';
      }
    } catch (e) {
      return 'Baru saja';
    }
  }

  IconData _getIconForAction(String action) {
    switch (action.toLowerCase()) {
      case 'barang masuk':
        return Icons.input;
      case 'barang keluar':
        return Icons.output;
      case 'optimasi':
        return Icons.tune;
      case 'penempatan':
        return Icons.place;
      case 'stock check':
        return Icons.inventory_2;
      default:
        return Icons.description;
    }
  }

  Color _getColorForAction(String action) {
    switch (action.toLowerCase()) {
      case 'barang masuk':
        return Colors.green;
      case 'barang keluar':
        return Colors.orange;
      case 'optimasi':
        return Colors.purple;
      case 'penempatan':
        return Colors.blue;
      case 'stock check':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[month - 1];
  }

  // Loading dialog
  void _showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  // Report dialogs
  void _showDailyReportDialog(BuildContext context, DailyReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Laporan Harian - ${report.date}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Statistik Hari Ini:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('• Total Transaksi: ${report.statistics.totalTransaksi}'),
              Text('• Barang Masuk: ${report.statistics.barangMasuk}'),
              Text('• Barang Keluar: ${report.statistics.barangKeluar}'),
              Text('• Optimasi Selesai: ${report.statistics.optimasiSelesai}'),
              Text('• Efisiensi: ${report.statistics.efisiensiGudang.toStringAsFixed(1)}%'),
              const SizedBox(height: 16),
              if (report.activities.isNotEmpty) ...[
                Text('Aktivitas Terbaru:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 150,
                  child: ListView.builder(
                    itemCount: report.activities.length,
                    itemBuilder: (context, index) {
                      final activity = report.activities[index];
                      return ListTile(
                        dense: true,
                        leading: Icon(_getIconForAction(activity.aksi), size: 16),
                        title: Text(activity.deskripsi, style: TextStyle(fontSize: 12)),
                        subtitle: Text('${activity.waktu} - ${activity.user}', style: TextStyle(fontSize: 10)),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showWeeklyReportDialog(BuildContext context, WeeklyReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Laporan Mingguan'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Periode: ${report.weekStart} - ${report.weekEnd}'),
              const SizedBox(height: 16),
              Text('Statistik Mingguan:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('• Total Transaksi: ${report.statistics.totalTransaksi}'),
              Text('• Barang Masuk: ${report.statistics.totalBarangMasuk}'),
              Text('• Barang Keluar: ${report.statistics.totalBarangKeluar}'),
              Text('• Optimasi: ${report.statistics.optimasiDilakukan}'),
              Text('• Rata-rata Efisiensi: ${report.statistics.rataRataEfisiensi.toStringAsFixed(1)}%'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showInventoryReportDialog(BuildContext context, InventoryReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Laporan Inventori'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Overview:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('• Total Items: ${report.overview.totalItems}'),
              Text('• Total Kategori: ${report.overview.totalCategories}'),
              Text('• Low Stock Items: ${report.overview.lowStockItems}'),
              Text('• Total Value: Rp ${(report.overview.totalValue / 1000000).toStringAsFixed(1)}M'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showTeamPerformanceDialog(BuildContext context, TeamPerformanceReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Laporan Performa Tim'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Periode: ${report.period}'),
              const SizedBox(height: 16),
              Text('Top Performers:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...report.topPerformers.map((performer) => 
                Text('• ${performer.name}: ${performer.achievement} (${performer.score.toStringAsFixed(1)}%)')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showWarehouseCapacityDialog(BuildContext context, WarehouseCapacityReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Laporan Kapasitas Gudang'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Overall Utilization: ${report.overallUtilization.toStringAsFixed(1)}%'),
              const SizedBox(height: 16),
              Text('Gudang:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...report.warehouses.map((warehouse) => 
                Text('• ${warehouse.name}: ${warehouse.utilizationPercentage.toStringAsFixed(1)}% (${warehouse.status})')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showOptimizationReportDialog(BuildContext context, OptimizationReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Laporan Optimasi'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Performa Metrics:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('• Average Improvement: ${report.performanceMetrics.averageImprovement.toStringAsFixed(1)}%'),
              Text('• Total Optimizations: ${report.performanceMetrics.totalOptimizations}'),
              Text('• Time Reduction: ${report.performanceMetrics.timeReduction.toStringAsFixed(1)}%'),
              Text('• Cost Savings: Rp ${(report.performanceMetrics.costSavings / 1000000).toStringAsFixed(1)}M'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}