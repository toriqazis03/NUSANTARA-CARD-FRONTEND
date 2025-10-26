import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/data/user_model.dart';
import 'dashboard_summary_card.dart';

class LeaderPaketDashboard extends StatelessWidget {
  final User user;

  const LeaderPaketDashboard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Operational Summary Section
          const Text(
            'Ringkasan Operasional',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DashboardSummaryCard(
                  title: 'Paket Masuk',
                  value: '87',
                  subtitle: 'Hari Ini',
                  icon: Icons.input,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardSummaryCard(
                  title: 'Paket Keluar',
                  value: '45',
                  subtitle: 'Hari Ini',
                  icon: Icons.output,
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
                  title: 'Area Tersedia',
                  value: '24',
                  subtitle: 'Lokasi',
                  icon: Icons.place,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardSummaryCard(
                  title: 'Tim Aktif',
                  value: '8',
                  subtitle: 'Staff',
                  icon: Icons.people,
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
          
          // Management Tools Section - DIKOMENTAR SEMENTARA
          // const Text(
          //   'Management Tools',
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
          //         title: 'Kelola Area',
          //         icon: Icons.map,
          //         color: Colors.blue,
          //         onTap: () {
          //           // TODO: Navigate to area management
          //         },
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Kelola Kategori',
          //         icon: Icons.category,
          //         color: Colors.green,
          //         onTap: () {
          //           // TODO: Navigate to category management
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
          //         title: 'Approve Rekomendasi',
          //         icon: Icons.check_circle,
          //         color: Colors.orange,
          //         onTap: () {
          //           // TODO: Navigate to recommendations
          //         },
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Jalankan Optimasi',
          //         icon: Icons.tune,
          //         color: Colors.purple,
          //         onTap: () {
          //           // TODO: Start optimization
          //         },
          //       ),
          //     ),
          //   ],
          // ),
          
          const SizedBox(height: 24),
          
          // Team Coordination Section - DIKOMENTAR SEMENTARA
          // const Text(
          //   'Koordinasi Tim',
          //   style: TextStyle(
          //     fontSize: 18,
          //     fontWeight: FontWeight.bold,
          //     color: Colors.black87,
          //   ),
          // ),
          // const SizedBox(height: 12),
          // DashboardChartCard(
          //   title: 'Status Tim Gudang',
          //   subtitle: 'Aktivitas real-time tim',
          //   child: Container(
          //     height: 100,
          //     child: Row(
          //       children: [
          //         Expanded(
          //           child: _buildTeamStatusItem(
          //             'Aktif',
          //             '6',
          //             Colors.green,
          //           ),
          //         ),
          //         Expanded(
          //           child: _buildTeamStatusItem(
          //             'Istirahat',
          //             '2',
          //             Colors.orange,
          //           ),
          //         ),
          //         Expanded(
          //           child: _buildTeamStatusItem(
          //             'Offline',
          //             '0',
          //             Colors.red,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
          
          const SizedBox(height: 16),
          
          // Reports Preview Section - DIKOMENTAR SEMENTARA
          // const Text(
          //   'Preview Laporan',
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
          //         title: 'Laporan Harian',
          //         icon: Icons.today,
          //         color: Colors.blue,
          //         onTap: () {
          //           // TODO: Show daily report
          //         },
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Efisiensi Area',
          //         icon: Icons.speed,
          //         color: Colors.green,
          //         onTap: () {
          //           // TODO: Show area efficiency
          //         },
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: DashboardQuickAction(
          //         title: 'Performa Tim',
          //         icon: Icons.trending_up,
          //         color: Colors.orange,
          //         onTap: () {
          //           // TODO: Show team performance
          //         },
          //       ),
          //     ),
          //   ],
          // ),
          
          const SizedBox(height: 24),
          
          // Recent Activities Section - DIKOMENTAR SEMENTARA
          // DashboardRecentActivity(
          //   activities: [
          //     {
          //       'title': 'Rekomendasi penempatan approved',
          //       'subtitle': 'Area A-12 untuk kategori elektronik',
          //       'time': '30 menit yang lalu',
          //       'icon': Icons.check_circle,
          //       'color': Colors.green,
          //     },
          //     {
          //       'title': 'Tim shift pagi dimulai',
          //       'subtitle': '8 staff sudah check-in',
          //       'time': '2 jam yang lalu',
          //       'icon': Icons.people,
          //       'color': Colors.blue,
          //     },
          //     {
          //       'title': 'Area B-05 penuh',
          //       'subtitle': 'Butuh realokasi barang',
          //       'time': '3 jam yang lalu',
          //       'icon': Icons.warning,
          //       'color': Colors.orange,
          //     },
          //     {
          //       'title': 'Optimasi selesai',
          //       'subtitle': 'Efisiensi area meningkat 12%',
          //       'time': '5 jam yang lalu',
          //       'icon': Icons.tune,
          //       'color': Colors.purple,
          //     },
          //   ],
          // ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // DIKOMENTAR SEMENTARA - Method untuk Team Status
  // Widget _buildTeamStatusItem(String label, String count, Color color) {
  //   return Container(
  //     margin: const EdgeInsets.symmetric(horizontal: 4),
  //     padding: const EdgeInsets.all(12),
  //     decoration: BoxDecoration(
  //       color: color.withOpacity(0.1),
  //       borderRadius: BorderRadius.circular(8),
  //     ),
  //     child: Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         Text(
  //           count,
  //           style: TextStyle(
  //             fontSize: 20,
  //             fontWeight: FontWeight.bold,
  //             color: color,
  //           ),
  //         ),
  //         const SizedBox(height: 4),
  //         Text(
  //           label,
  //           style: TextStyle(
  //             fontSize: 12,
  //             fontWeight: FontWeight.w500,
  //             color: color,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildMenuGrid() {
    final menuItems = _getMenuItemsForRole();
    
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
      case 'Area Gudang':
        context.push('/area-gudang');
        break;
      case 'Kategori Barang':
        context.push('/kategori-barang');
        break;
      case 'Kelola Barang':
        context.push('/barang');
        break;
      case 'Penempatan':
        context.go('/penempatan-barang');
        break;
      case 'Optimasi':
        context.go('/optimization');
        break;
      case 'Rekomendasi':
        context.go('/optimization/recommendations');
        break;
      case 'Laporan':
        // TODO: Navigate to laporan
        break;
      case 'Log Aktivitas':
        // TODO: Navigate to log aktivitas
        break;
      case 'Scanner':
        context.go('/scanner-options');
        break;
      default:
        // Handle unknown menu
        break;
    }
  }

  List<MenuItemData> _getMenuItemsForRole() {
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
  }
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