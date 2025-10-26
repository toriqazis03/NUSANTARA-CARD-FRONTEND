import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/data/user_model.dart';
import 'dashboard_chart_card.dart';
import 'dashboard_quick_action.dart';
// import 'dashboard_recent_activity.dart'; // TODO: Temporarily commented out - Uncomment when Recent Activities section is restored
import 'dashboard_summary_card.dart';

class GudangDashboard extends StatelessWidget {
  final User user;

  const GudangDashboard({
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
          // Daily Tasks Section
          const Text(
            'Tugas Harian',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          DashboardChartCard(
            title: 'Tugas Pending',
            subtitle: 'Yang perlu diselesaikan hari ini',
            child: Container(
              height: 80,
              child: Row(
                children: [
                  Expanded(
                    child: _buildTaskItem(
                      'Perlu Dipindah',
                      '12',
                      Icons.move_up,
                      Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _buildTaskItem(
                      'Rekomendasi',
                      '5',
                      Icons.lightbulb,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildTaskItem(
                      'Scan Tasks',
                      '8',
                      Icons.qr_code_scanner,
                      Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Quick Stats Section
          const Text(
            'Statistik Hari Ini',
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
                  title: 'Scan Hari Ini',
                  value: '34',
                  subtitle: 'Items',
                  icon: Icons.qr_code_scanner,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardSummaryCard(
                  title: 'Penempatan',
                  value: '28',
                  subtitle: 'Selesai',
                  icon: Icons.check_circle,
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
                  title: 'Area Favorit',
                  value: 'A-12',
                  subtitle: 'Paling Sering',
                  icon: Icons.favorite,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardSummaryCard(
                  title: 'Efisiensi',
                  value: '95%',
                  subtitle: 'Target Hari Ini',
                  icon: Icons.speed,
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
          
          // Implementation Tools Section
          const Text(
            'Tools Implementasi',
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
                child: DashboardQuickAction(
                  title: 'Implementasi Rekomendasi',
                  icon: Icons.assignment_turned_in,
                  color: Colors.blue,
                  onTap: () {
                    // TODO: Navigate to recommendations
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardQuickAction(
                  title: 'Bantuan Lokasi',
                  icon: Icons.location_on,
                  color: Colors.green,
                  onTap: () {
                    // TODO: Navigate to location helper
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DashboardQuickAction(
                  title: 'Status Updates',
                  icon: Icons.update,
                  color: Colors.orange,
                  onTap: () {
                    // TODO: Navigate to status updates
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardQuickAction(
                  title: 'Scan Barang',
                  icon: Icons.qr_code_scanner,
                  color: Colors.purple,
                  onTap: () {
                    // TODO: Navigate to scanner
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Recent Implementation Progress
          const Text(
            'Progress Implementasi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          DashboardChartCard(
            title: 'Rekomendasi Pending',
            subtitle: 'Yang perlu diimplementasikan',
            child: Container(
              height: 120,
              child: ListView(
                children: [
                  _buildRecommendationItem(
                    'Pindahkan ke Area B-08',
                    'Kategori: Elektronik (15 items)',
                    'Prioritas Tinggi',
                    Colors.red,
                  ),
                  const SizedBox(height: 8),
                  _buildRecommendationItem(
                    'Reorganisasi Area A-12',
                    'Optimasi ruang storage',
                    'Prioritas Sedang',
                    Colors.orange,
                  ),
                  const SizedBox(height: 8),
                  _buildRecommendationItem(
                    'Update stok Area C-05',
                    'Verifikasi jumlah barang',
                    'Prioritas Rendah',
                    Colors.green,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // TODO: Temporarily commented out Recent Activities Section - Uncomment when needed
          // // Recent Activities Section
          // DashboardRecentActivity(
          //   activities: [
          //     {
          //       'title': 'Scan barang selesai',
          //       'subtitle': 'Area A-12: 8 items berhasil discan',
          //       'time': '15 menit yang lalu',
          //       'icon': Icons.qr_code_scanner,
          //       'color': Colors.green,
          //     },
          //     {
          //       'title': 'Rekomendasi diimplementasi',
          //       'subtitle': 'Pemindahan ke area B-08 selesai',
          //       'time': '1 jam yang lalu',
          //       'icon': Icons.check_circle,
          //       'color': Colors.blue,
          //     },
          //     {
          //       'title': 'Update lokasi barang',
          //       'subtitle': 'Laptop Dell moved to A-15',
          //       'time': '2 jam yang lalu',
          //       'icon': Icons.location_on,
          //       'color': Colors.orange,
          //     },
          //     {
          //       'title': 'Task assignment baru',
          //       'subtitle': 'Reorganisasi area C-05',
          //       'time': '3 jam yang lalu',
          //       'icon': Icons.assignment,
          //       'color': Colors.purple,
          //     },
          //   ],
          // ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTaskItem(String label, String count, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 16,
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String title, String subtitle, String priority, Color priorityColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            width: 4,
            color: priorityColor,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: priorityColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              priority,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: priorityColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
      case 'Lihat Barang':
        context.push('/barang');
        break;
      case 'Area Gudang':
        context.push('/area-gudang');
        break;
      case 'Penempatan':
        context.go('/penempatan-barang');
        break;
      case 'Rekomendasi':
        context.go('/optimization/recommendations');
        break;
      case 'Scanner':
        context.go('/scanner-options');
        break;
      case 'Dashboard':
        // Already on dashboard
        break;
      case 'Laporan Saya':
        // TODO: Navigate to personal reports
        break;
      default:
        // Handle unknown menu
        break;
    }
  }

  List<MenuItemData> _getMenuItemsForRole() {
    return [
      MenuItemData(
        title: 'Lihat Barang',
        icon: Icons.inventory_2,
        color: const Color(0xFF0284C7),
      ),
      MenuItemData(
        title: 'Area Gudang',
        icon: Icons.location_city,
        color: const Color(0xFFEA580C),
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
      // TODO: Temporarily commented out - Uncomment when needed
      // MenuItemData(
      //   title: 'Dashboard',
      //   icon: Icons.dashboard,
      //   color: const Color(0xFF059669),
      // ),
      // MenuItemData(
      //   title: 'Laporan Saya',
      //   icon: Icons.person_pin,
      //   color: const Color(0xFF6B7280),
      // ),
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