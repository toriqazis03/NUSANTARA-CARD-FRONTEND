import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_router.dart';
import '../../../analytics/presentation/analytics_provider.dart';
import '../../../auth/data/user_model.dart';
import 'dashboard_chart_card.dart';
// import 'dashboard_quick_action.dart';
import 'dashboard_recent_activity.dart';
import 'dashboard_summary_card.dart';

class SupervisorDashboard extends StatefulWidget {
  final User user;

  const SupervisorDashboard({
    super.key,
    required this.user,
  });

  @override
  State<SupervisorDashboard> createState() => _SupervisorDashboardState();
}

class _SupervisorDashboardState extends State<SupervisorDashboard> {
  @override
  void initState() {
    super.initState();
    // Load analytics data after build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().loadDashboardAnalytics();
    });
  }

  @override
  Widget build(BuildContext context) {
    
    return Consumer<AnalyticsProvider>(
      builder: (context, analyticsProvider, _) {
        final analytics = analyticsProvider.dashboardData;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ringkasan Sistem',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  if (analyticsProvider.isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DashboardSummaryCard(
                      title: 'Total Gudang',
                      value: analytics?.totalGudang.toString() ?? '5',
                      subtitle: 'Aktif',
                      icon: Icons.warehouse,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DashboardSummaryCard(
                      title: 'Total Barang',
                      value: analytics?.totalBarang.toString() ?? '150',
                      subtitle: 'Items',
                      icon: Icons.inventory_2,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DashboardSummaryCard(
                      title: 'Kapasitas',
                      value: analytics != null 
                          ? '${analytics.kapasitasTerpakai.toStringAsFixed(1)}%'
                          : '75.5%',
                      subtitle: 'Terpakai',
                      icon: Icons.storage,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DashboardSummaryCard(
                      title: 'Optimasi',
                      value: analytics != null 
                          ? '${analytics.tingkatKeberhasilan.toStringAsFixed(0)}%'
                          : '80%',
                      subtitle: 'Berhasil',
                      icon: Icons.tune,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
          
          const SizedBox(height: 24),
          
          // Menu Grid Section
          const Text(
            'Menu Utama',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          _buildMenuGrid(),
          
          const SizedBox(height: 24),
          
          // Quick Actions Section - DIKOMENTAR SEMENTARA
          // const Text(
          //   'Aksi Cepat',
          //   style: TextStyle(
          //     fontSize: 18,
          //     fontWeight: FontWeight.bold,
          //     color: Colors.black87,
          //   ),
          // ),
          // const SizedBox(height: 12),
          // Row(
          //   children: [
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Kelola Users',
          //         icon: Icons.people,
          //         color: Colors.blue,
          //         onTap: () {
          //           context.go(AppRouter.userManagement);
          //         },
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Jalankan Optimasi',
          //         icon: Icons.play_circle,
          //         color: Colors.green,
          //         onTap: () {
          //           // TODO: Start optimization
          //         },
          //       ),
          //     ),
          //   ],
          // ),
          // const SizedBox(height: 12),
          // Row(
          //   children: [
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Lihat Analytics',
          //         icon: Icons.analytics,
          //         color: Colors.orange,
          //         onTap: () {
          //           // TODO: Navigate to analytics
          //         },
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Konfigurasi',
          //         icon: Icons.settings,
          //         color: Colors.purple,
          //         onTap: () {
          //           // TODO: Navigate to system config
          //         },
          //       ),
          //     ),
          //   ],
          // ),
          
          const SizedBox(height: 24),
          
          // Charts & Analytics Section
          const Text(
            'Analytics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          DashboardChartCard(
            title: 'Kapasitas Gudang',
            subtitle: 'Persentase penggunaan gudang',
            child: Container(
              height: 130,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[50],
              ),
              child: analytics != null
                  ? _buildCapacityChart(analytics.kapasitasTerpakai)
                  : _buildCapacityChart(75.5),
            ),
          ),
          
          const SizedBox(height: 16),
          
          DashboardChartCard(
            title: 'Performa Optimasi',
            subtitle: 'Efisiensi dalam 30 hari terakhir',
            child: Container(
              height: 130,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[50],
              ),
              child: analytics != null
                  ? _buildPerformanceChart(analytics.tingkatKeberhasilan)
                  : _buildPerformanceChart(80.0),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Recent Activities Section
          const Text(
            'Aktivitas Terbaru',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          DashboardRecentActivity(
            activities: [
              {
                'title': 'Optimasi gudang A berhasil',
                'subtitle': 'Efisiensi meningkat 15%',
                'time': '2 jam yang lalu',
                'icon': Icons.check_circle,
                'color': Colors.green,
              },
              {
                'title': 'User baru ditambahkan',
                'subtitle': 'Ahmad Rizki - Staff Gudang',
                'time': '4 jam yang lalu',
                'icon': Icons.person_add,
                'color': Colors.blue,
              },
              {
                'title': 'Alert kapasitas gudang B',
                'subtitle': 'Kapasitas mencapai 95%',
                'time': '6 jam yang lalu',
                'icon': Icons.warning,
                'color': Colors.orange,
              },
              {
                'title': 'Laporan harian selesai',
                'subtitle': 'Laporan 15 Oktober 2025',
                'time': '1 hari yang lalu',
                'icon': Icons.description,
                'color': Colors.purple,
              },
            ],
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
      },
    );
  }

  Widget _buildMenuGrid() {
    final menuItems = _getMenuItemsForRole(widget.user.role);
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: menuItems.length,
      itemBuilder: (context, index) {
        final menuItem = menuItems[index];
        return _buildMenuCard(menuItem);
      },
    );
  }

  Widget _buildMenuCard(MenuItemData menuItem) {
    return Builder(
      builder: (context) => InkWell(
        onTap: () => _handleMenuTap(context, menuItem.title),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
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
              Icon(
                menuItem.icon,
                size: 28,
                color: menuItem.color,
              ),
              const SizedBox(height: 8),
              Text(
                menuItem.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleMenuTap(BuildContext context, String menuTitle) {
    switch (menuTitle) {
      case 'Kelola Users':
        context.go(AppRouter.userManagement);
        break;
      case 'Kelola Gudang':
        context.go(AppRouter.gudangManagement);
        break;
      case 'Area Gudang':
        context.push('/area-gudang');
        break;
      case 'Kategori Barang':
        context.push('/kategori-barang');
        break;
      case 'Kelola Barang':
      case 'Lihat Barang':
        context.push('/barang');
        break;
      case 'Penempatan':
        context.go('/penempatan-barang');
        break;
      case 'Optimasi':
        context.go(AppRouter.optimizationDashboard);
        break;
      case 'Rekomendasi':
        context.go(AppRouter.rekomendasiList);
        break;
      case 'Laporan':
      case 'Laporan Saya':
        // TODO: Navigate to laporan
        break;
      case 'Log Aktivitas':
        context.go('/log-aktivitas');
        break;
      case 'Scanner':
        // Navigate to scanner options screen
        context.go('/scanner-options');
        break;
      case 'Konfigurasi':
        // TODO: Navigate to settings
        break;
      case 'Dashboard':
        // Already on dashboard
        break;
      default:
        // Handle unknown menu
        break;
    }
  }

  List<MenuItemData> _getMenuItemsForRole(String role) {
    switch (role.toLowerCase()) {
      case 'supervisor':
        return [
          MenuItemData(
            title: 'Kelola Users',
            icon: Icons.people,
            color: const Color(0xFF2E3B82),
          ),
          MenuItemData(
            title: 'Kelola Gudang',
            icon: Icons.warehouse,
            color: const Color(0xFF059669),
          ),
          MenuItemData(
            title: 'Area Gudang',
            icon: Icons.map,
            color: const Color(0xFF7C3AED),
          ),
          MenuItemData(
            title: 'Kategori Barang',
            icon: Icons.category,
            color: const Color(0xFFEA580C),
          ),
          MenuItemData(
            title: 'Kelola Barang',
            icon: Icons.inventory_2,
            color: const Color(0xFF0284C7),
          ),
          MenuItemData(
            title: 'Penempatan',
            icon: Icons.place,
            color: const Color(0xFFDC2626),
          ),
          MenuItemData(
            title: 'Optimasi',
            icon: Icons.tune,
            color: const Color(0xFF7C2D12),
          ),
          MenuItemData(
            title: 'Rekomendasi',
            icon: Icons.recommend,
            color: const Color(0xFF4338CA),
          ),
          // MenuItemData(
          //   title: 'Laporan',
          //   icon: Icons.analytics,
          //   color: const Color(0xFF059669),
          // ),
          MenuItemData(
            title: 'Log Aktivitas',
            icon: Icons.history,
            color: const Color(0xFF6B7280),
          ),
          // MenuItemData(
          //   title: 'Scanner',
          //   icon: Icons.qr_code_scanner,
          //   color: const Color(0xFF7C3AED),
          // ),
          // MenuItemData(
          //   title: 'Konfigurasi',
          //   icon: Icons.settings,
          //   color: const Color(0xFF374151),
          // ),
        ];
        
      case 'leader-paket':
        return [
          MenuItemData(
            title: 'Area Gudang',
            icon: Icons.map,
            color: const Color(0xFF7C3AED),
          ),
          MenuItemData(
            title: 'Kategori Barang',
            icon: Icons.category,
            color: const Color(0xFFEA580C),
          ),
          MenuItemData(
            title: 'Kelola Barang',
            icon: Icons.inventory_2,
            color: const Color(0xFF0284C7),
          ),
          MenuItemData(
            title: 'Penempatan',
            icon: Icons.place,
            color: const Color(0xFFDC2626),
          ),
          MenuItemData(
            title: 'Optimasi',
            icon: Icons.tune,
            color: const Color(0xFF7C2D12),
          ),
          MenuItemData(
            title: 'Rekomendasi',
            icon: Icons.recommend,
            color: const Color(0xFF4338CA),
          ),
          MenuItemData(
            title: 'Laporan',
            icon: Icons.analytics,
            color: const Color(0xFF059669),
          ),
          MenuItemData(
            title: 'Log Aktivitas',
            icon: Icons.history,
            color: const Color(0xFF6B7280),
          ),
          MenuItemData(
            title: 'Scanner',
            icon: Icons.qr_code_scanner,
            color: const Color(0xFF7C3AED),
          ),
        ];
        
      case 'gudang':
        return [
          MenuItemData(
            title: 'Lihat Barang',
            icon: Icons.inventory_2,
            color: const Color(0xFF0284C7),
          ),
          MenuItemData(
            title: 'Penempatan',
            icon: Icons.place,
            color: const Color(0xFFDC2626),
          ),
          MenuItemData(
            title: 'Rekomendasi',
            icon: Icons.recommend,
            color: const Color(0xFF4338CA),
          ),
          MenuItemData(
            title: 'Scanner',
            icon: Icons.qr_code_scanner,
            color: const Color(0xFF7C3AED),
          ),
          MenuItemData(
            title: 'Dashboard',
            icon: Icons.dashboard,
            color: const Color(0xFF059669),
          ),
          MenuItemData(
            title: 'Laporan Saya',
            icon: Icons.person_pin,
            color: const Color(0xFF6B7280),
          ),
        ];
        
      default:
        return [];
    }
  }

  Widget _buildCapacityChart(double percentage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kapasitas Terpakai',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 70,
          child: Row(
            children: [
              // Simple bar chart representation
              Expanded(
                child: Container(
                  height: 50,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (index) {
                      final barHeight = (percentage / 100) * 40 * (0.7 + (index * 0.05));
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'G${index + 1}',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceChart(double performance) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tingkat Keberhasilan',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              '${performance.toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          height: 68,
          child: Row(
            children: [
              // Simple line chart representation
              Expanded(
                child: Container(
                  height: 48,
                  child: CustomPaint(
                    painter: SimpleLineChartPainter(performance),
                    size: const Size(double.infinity, 48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SimpleLineChartPainter extends CustomPainter {
  final double performance;

  SimpleLineChartPainter(this.performance);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    final points = [
      Offset(0, size.height * 0.8),
      Offset(size.width * 0.2, size.height * 0.6),
      Offset(size.width * 0.4, size.height * 0.7),
      Offset(size.width * 0.6, size.height * 0.4),
      Offset(size.width * 0.8, size.height * 0.3),
      Offset(size.width, size.height * (1 - performance / 100) * 0.8),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paint);

    // Draw points
    final pointPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MenuItemData {
  final String title;
  final IconData icon;
  final Color color;

  MenuItemData({
    required this.title,
    required this.icon,
    required this.color,
  });
}