class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJsonT) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }
}

// Daily Report Models
class DailyReport {
  final String date;
  final DailyStatistics statistics;
  final List<DailyActivity> activities;
  final List<DailyAlert> alerts;

  DailyReport({
    required this.date,
    required this.statistics,
    required this.activities,
    required this.alerts,
  });

  factory DailyReport.fromJson(Map<String, dynamic> json) {
    return DailyReport(
      date: json['date'] ?? '',
      statistics: DailyStatistics.fromJson(json['statistics'] ?? {}),
      activities: (json['activities'] as List?)
          ?.map((e) => DailyActivity.fromJson(e))
          .toList() ?? [],
      alerts: (json['alerts'] as List?)
          ?.map((e) => DailyAlert.fromJson(e))
          .toList() ?? [],
    );
  }

  static DailyReport dummy() {
    return DailyReport(
      date: DateTime.now().toString().split(' ')[0],
      statistics: DailyStatistics.dummy(),
      activities: List.generate(5, (index) => DailyActivity.dummy(index)),
      alerts: List.generate(3, (index) => DailyAlert.dummy(index)),
    );
  }
}

class DailyStatistics {
  final int totalTransaksi;
  final int barangMasuk;
  final int barangKeluar;
  final int optimasiSelesai;
  final double efisiensiGudang;

  DailyStatistics({
    required this.totalTransaksi,
    required this.barangMasuk,
    required this.barangKeluar,
    required this.optimasiSelesai,
    required this.efisiensiGudang,
  });

  factory DailyStatistics.fromJson(Map<String, dynamic> json) {
    return DailyStatistics(
      totalTransaksi: json['total_transaksi'] ?? 0,
      barangMasuk: json['barang_masuk'] ?? 0,
      barangKeluar: json['barang_keluar'] ?? 0,
      optimasiSelesai: json['optimasi_selesai'] ?? 0,
      efisiensiGudang: (json['efisiensi_gudang'] ?? 0).toDouble(),
    );
  }

  static DailyStatistics dummy() {
    return DailyStatistics(
      totalTransaksi: 45,
      barangMasuk: 28,
      barangKeluar: 17,
      optimasiSelesai: 3,
      efisiensiGudang: 87.5,
    );
  }
}

class DailyActivity {
  final int id;
  final String waktu;
  final String aksi;
  final String deskripsi;
  final String user;

  DailyActivity({
    required this.id,
    required this.waktu,
    required this.aksi,
    required this.deskripsi,
    required this.user,
  });

  factory DailyActivity.fromJson(Map<String, dynamic> json) {
    return DailyActivity(
      id: json['id'] ?? 0,
      waktu: json['waktu'] ?? '',
      aksi: json['aksi'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      user: json['user'] ?? '',
    );
  }

  static DailyActivity dummy(int index) {
    final activities = [
      {'waktu': '09:15', 'aksi': 'Penempatan Barang', 'deskripsi': 'Penempatan 50 unit Laptop Dell', 'user': 'Ahmad Fauzi'},
      {'waktu': '10:30', 'aksi': 'Optimasi', 'deskripsi': 'Optimasi tata letak Gudang A selesai', 'user': 'System'},
      {'waktu': '11:45', 'aksi': 'Barang Masuk', 'deskripsi': 'Penerimaan 25 unit Mouse Wireless', 'user': 'Siti Rahayu'},
      {'waktu': '13:20', 'aksi': 'Barang Keluar', 'deskripsi': 'Pengiriman 15 unit Keyboard Mechanical', 'user': 'Budi Santoso'},
      {'waktu': '15:10', 'aksi': 'Pengecekan', 'deskripsi': 'Stock opname area B-12', 'user': 'Dewi Sari'},
    ];
    final activity = activities[index % activities.length];
    return DailyActivity(
      id: index + 1,
      waktu: activity['waktu']!,
      aksi: activity['aksi']!,
      deskripsi: activity['deskripsi']!,
      user: activity['user']!,
    );
  }
}

class DailyAlert {
  final int id;
  final String type;
  final String message;
  final String severity;

  DailyAlert({
    required this.id,
    required this.type,
    required this.message,
    required this.severity,
  });

  factory DailyAlert.fromJson(Map<String, dynamic> json) {
    return DailyAlert(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      message: json['message'] ?? '',
      severity: json['severity'] ?? '',
    );
  }

  static DailyAlert dummy(int index) {
    final alerts = [
      {'type': 'Stock', 'message': 'Stok Mouse Wireless di bawah minimum (5 unit)', 'severity': 'warning'},
      {'type': 'Kapasitas', 'message': 'Gudang C mencapai 95% kapasitas', 'severity': 'critical'},
      {'type': 'Sistem', 'message': 'Optimasi terjadwal akan dimulai malam ini', 'severity': 'info'},
    ];
    final alert = alerts[index % alerts.length];
    return DailyAlert(
      id: index + 1,
      type: alert['type']!,
      message: alert['message']!,
      severity: alert['severity']!,
    );
  }
}

// Weekly Report Models
class WeeklyReport {
  final String weekStart;
  final String weekEnd;
  final WeeklyStatistics statistics;
  final List<WeeklyTrend> trends;
  final List<WeeklyGoal> goals;

  WeeklyReport({
    required this.weekStart,
    required this.weekEnd,
    required this.statistics,
    required this.trends,
    required this.goals,
  });

  factory WeeklyReport.fromJson(Map<String, dynamic> json) {
    return WeeklyReport(
      weekStart: json['week_start'] ?? '',
      weekEnd: json['week_end'] ?? '',
      statistics: WeeklyStatistics.fromJson(json['statistics'] ?? {}),
      trends: (json['trends'] as List?)
          ?.map((e) => WeeklyTrend.fromJson(e))
          .toList() ?? [],
      goals: (json['goals'] as List?)
          ?.map((e) => WeeklyGoal.fromJson(e))
          .toList() ?? [],
    );
  }

  static WeeklyReport dummy() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    
    return WeeklyReport(
      weekStart: weekStart.toString().split(' ')[0],
      weekEnd: weekEnd.toString().split(' ')[0],
      statistics: WeeklyStatistics.dummy(),
      trends: List.generate(7, (index) => WeeklyTrend.dummy(index)),
      goals: List.generate(3, (index) => WeeklyGoal.dummy(index)),
    );
  }
}

class WeeklyStatistics {
  final int totalTransaksi;
  final int totalBarangMasuk;
  final int totalBarangKeluar;
  final int optimasiDilakukan;
  final double rataRataEfisiensi;

  WeeklyStatistics({
    required this.totalTransaksi,
    required this.totalBarangMasuk,
    required this.totalBarangKeluar,
    required this.optimasiDilakukan,
    required this.rataRataEfisiensi,
  });

  factory WeeklyStatistics.fromJson(Map<String, dynamic> json) {
    return WeeklyStatistics(
      totalTransaksi: json['total_transaksi'] ?? 0,
      totalBarangMasuk: json['total_barang_masuk'] ?? 0,
      totalBarangKeluar: json['total_barang_keluar'] ?? 0,
      optimasiDilakukan: json['optimasi_dilakukan'] ?? 0,
      rataRataEfisiensi: (json['rata_rata_efisiensi'] ?? 0).toDouble(),
    );
  }

  static WeeklyStatistics dummy() {
    return WeeklyStatistics(
      totalTransaksi: 315,
      totalBarangMasuk: 196,
      totalBarangKeluar: 119,
      optimasiDilakukan: 21,
      rataRataEfisiensi: 85.3,
    );
  }
}

class WeeklyTrend {
  final String date;
  final int transaksi;
  final double efisiensi;

  WeeklyTrend({
    required this.date,
    required this.transaksi,
    required this.efisiensi,
  });

  factory WeeklyTrend.fromJson(Map<String, dynamic> json) {
    return WeeklyTrend(
      date: json['date'] ?? '',
      transaksi: json['transaksi'] ?? 0,
      efisiensi: (json['efisiensi'] ?? 0).toDouble(),
    );
  }

  static WeeklyTrend dummy(int index) {
    final now = DateTime.now();
    final date = now.subtract(Duration(days: 6 - index));
    final efficiencies = [82.5, 85.1, 88.3, 84.7, 90.1, 87.8, 85.9];
    final transactions = [35, 42, 48, 39, 52, 46, 43];
    
    return WeeklyTrend(
      date: date.toString().split(' ')[0],
      transaksi: transactions[index],
      efisiensi: efficiencies[index],
    );
  }
}

class WeeklyGoal {
  final String name;
  final double current;
  final double target;
  final String unit;

  WeeklyGoal({
    required this.name,
    required this.current,
    required this.target,
    required this.unit,
  });

  factory WeeklyGoal.fromJson(Map<String, dynamic> json) {
    return WeeklyGoal(
      name: json['name'] ?? '',
      current: (json['current'] ?? 0).toDouble(),
      target: (json['target'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
    );
  }

  static WeeklyGoal dummy(int index) {
    final goals = [
      {'name': 'Efisiensi Rata-rata', 'current': 85.3, 'target': 90.0, 'unit': '%'},
      {'name': 'Transaksi Mingguan', 'current': 315.0, 'target': 350.0, 'unit': 'transaksi'},
      {'name': 'Optimasi Selesai', 'current': 21.0, 'target': 25.0, 'unit': 'optimasi'},
    ];
    final goal = goals[index % goals.length];
    return WeeklyGoal(
      name: goal['name']! as String,
      current: goal['current']! as double,
      target: goal['target']! as double,
      unit: goal['unit']! as String,
    );
  }
}

// Inventory Report Models
class InventoryReport {
  final InventoryOverview overview;
  final List<InventoryWarehouse> warehouses;
  final List<InventoryCategory> categories;
  final List<InventoryAlert> alerts;

  InventoryReport({
    required this.overview,
    required this.warehouses,
    required this.categories,
    required this.alerts,
  });

  factory InventoryReport.fromJson(Map<String, dynamic> json) {
    return InventoryReport(
      overview: InventoryOverview.fromJson(json['overview'] ?? {}),
      warehouses: (json['warehouses'] as List?)
          ?.map((e) => InventoryWarehouse.fromJson(e))
          .toList() ?? [],
      categories: (json['categories'] as List?)
          ?.map((e) => InventoryCategory.fromJson(e))
          .toList() ?? [],
      alerts: (json['alerts'] as List?)
          ?.map((e) => InventoryAlert.fromJson(e))
          .toList() ?? [],
    );
  }

  static InventoryReport dummy() {
    return InventoryReport(
      overview: InventoryOverview.dummy(),
      warehouses: List.generate(3, (index) => InventoryWarehouse.dummy(index)),
      categories: List.generate(5, (index) => InventoryCategory.dummy(index)),
      alerts: List.generate(4, (index) => InventoryAlert.dummy(index)),
    );
  }
}

class InventoryOverview {
  final int totalItems;
  final int totalCategories;
  final int lowStockItems;
  final double totalValue;

  InventoryOverview({
    required this.totalItems,
    required this.totalCategories,
    required this.lowStockItems,
    required this.totalValue,
  });

  factory InventoryOverview.fromJson(Map<String, dynamic> json) {
    return InventoryOverview(
      totalItems: json['total_items'] ?? 0,
      totalCategories: json['total_categories'] ?? 0,
      lowStockItems: json['low_stock_items'] ?? 0,
      totalValue: (json['total_value'] ?? 0).toDouble(),
    );
  }

  static InventoryOverview dummy() {
    return InventoryOverview(
      totalItems: 1245,
      totalCategories: 12,
      lowStockItems: 8,
      totalValue: 2450000000,
    );
  }
}

class InventoryWarehouse {
  final int id;
  final String name;
  final int totalItems;
  final double utilization;
  final String status;

  InventoryWarehouse({
    required this.id,
    required this.name,
    required this.totalItems,
    required this.utilization,
    required this.status,
  });

  factory InventoryWarehouse.fromJson(Map<String, dynamic> json) {
    return InventoryWarehouse(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      totalItems: json['total_items'] ?? 0,
      utilization: (json['utilization'] ?? 0).toDouble(),
      status: json['status'] ?? '',
    );
  }

  static InventoryWarehouse dummy(int index) {
    final warehouses = [
      {'name': 'Gudang A', 'total_items': 456, 'utilization': 78.5, 'status': 'Normal'},
      {'name': 'Gudang B', 'total_items': 389, 'utilization': 92.1, 'status': 'High'},
      {'name': 'Gudang C', 'total_items': 400, 'utilization': 85.7, 'status': 'Normal'},
    ];
    final warehouse = warehouses[index % warehouses.length];
    return InventoryWarehouse(
      id: index + 1,
      name: warehouse['name']! as String,
      totalItems: warehouse['total_items']! as int,
      utilization: warehouse['utilization']! as double,
      status: warehouse['status']! as String,
    );
  }
}

class InventoryCategory {
  final int id;
  final String name;
  final int totalItems;
  final int stockValue;

  InventoryCategory({
    required this.id,
    required this.name,
    required this.totalItems,
    required this.stockValue,
  });

  factory InventoryCategory.fromJson(Map<String, dynamic> json) {
    return InventoryCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      totalItems: json['total_items'] ?? 0,
      stockValue: json['stock_value'] ?? 0,
    );
  }

  static InventoryCategory dummy(int index) {
    final categories = [
      {'name': 'Elektronik', 'total_items': 345, 'stock_value': 850000000},
      {'name': 'Komputer', 'total_items': 234, 'stock_value': 650000000},
      {'name': 'Aksesoris', 'total_items': 456, 'stock_value': 340000000},
      {'name': 'Peralatan', 'total_items': 123, 'stock_value': 280000000},
      {'name': 'Furniture', 'total_items': 87, 'stock_value': 325000000},
    ];
    final category = categories[index % categories.length];
    return InventoryCategory(
      id: index + 1,
      name: category['name']! as String,
      totalItems: category['total_items']! as int,
      stockValue: category['stock_value']! as int,
    );
  }
}

class InventoryAlert {
  final int id;
  final String itemName;
  final int currentStock;
  final int minimumStock;
  final String alertType;

  InventoryAlert({
    required this.id,
    required this.itemName,
    required this.currentStock,
    required this.minimumStock,
    required this.alertType,
  });

  factory InventoryAlert.fromJson(Map<String, dynamic> json) {
    return InventoryAlert(
      id: json['id'] ?? 0,
      itemName: json['item_name'] ?? '',
      currentStock: json['current_stock'] ?? 0,
      minimumStock: json['minimum_stock'] ?? 0,
      alertType: json['alert_type'] ?? '',
    );
  }

  static InventoryAlert dummy(int index) {
    final alerts = [
      {'item_name': 'Mouse Wireless Logitech', 'current_stock': 5, 'minimum_stock': 10, 'alert_type': 'low_stock'},
      {'item_name': 'Keyboard Mechanical', 'current_stock': 2, 'minimum_stock': 8, 'alert_type': 'critical_stock'},
      {'item_name': 'Monitor LED 24"', 'current_stock': 7, 'minimum_stock': 12, 'alert_type': 'low_stock'},
      {'item_name': 'Laptop Dell Inspiron', 'current_stock': 1, 'minimum_stock': 5, 'alert_type': 'critical_stock'},
    ];
    final alert = alerts[index % alerts.length];
    return InventoryAlert(
      id: index + 1,
      itemName: alert['item_name']! as String,
      currentStock: alert['current_stock']! as int,
      minimumStock: alert['minimum_stock']! as int,
      alertType: alert['alert_type']! as String,
    );
  }
}

// Team Performance Report Models
class TeamPerformanceReport {
  final String period;
  final List<TeamMember> teamMembers;
  final List<TopPerformer> topPerformers;
  final List<ActivityTrend> activityTrends;

  TeamPerformanceReport({
    required this.period,
    required this.teamMembers,
    required this.topPerformers,
    required this.activityTrends,
  });

  factory TeamPerformanceReport.fromJson(Map<String, dynamic> json) {
    return TeamPerformanceReport(
      period: json['period'] ?? '',
      teamMembers: (json['team_members'] as List?)
          ?.map((e) => TeamMember.fromJson(e))
          .toList() ?? [],
      topPerformers: (json['top_performers'] as List?)
          ?.map((e) => TopPerformer.fromJson(e))
          .toList() ?? [],
      activityTrends: (json['activity_trends'] as List?)
          ?.map((e) => ActivityTrend.fromJson(e))
          .toList() ?? [],
    );
  }

  static TeamPerformanceReport dummy() {
    return TeamPerformanceReport(
      period: 'month',
      teamMembers: List.generate(6, (index) => TeamMember.dummy(index)),
      topPerformers: List.generate(3, (index) => TopPerformer.dummy(index)),
      activityTrends: List.generate(30, (index) => ActivityTrend.dummy(index)),
    );
  }
}

class TeamMember {
  final int id;
  final String name;
  final String role;
  final int tasksCompleted;
  final double efficiency;
  final int hoursWorked;

  TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.tasksCompleted,
    required this.efficiency,
    required this.hoursWorked,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      tasksCompleted: json['tasks_completed'] ?? 0,
      efficiency: (json['efficiency'] ?? 0).toDouble(),
      hoursWorked: json['hours_worked'] ?? 0,
    );
  }

  static TeamMember dummy(int index) {
    final members = [
      {'name': 'Ahmad Fauzi', 'role': 'Supervisor', 'tasks_completed': 45, 'efficiency': 92.5, 'hours_worked': 165},
      {'name': 'Siti Rahayu', 'role': 'Staff Gudang', 'tasks_completed': 38, 'efficiency': 88.3, 'hours_worked': 160},
      {'name': 'Budi Santoso', 'role': 'Staff Gudang', 'tasks_completed': 42, 'efficiency': 85.7, 'hours_worked': 162},
      {'name': 'Dewi Sari', 'role': 'Quality Control', 'tasks_completed': 35, 'efficiency': 90.1, 'hours_worked': 158},
      {'name': 'Andi Pratama', 'role': 'Staff Gudang', 'tasks_completed': 40, 'efficiency': 87.8, 'hours_worked': 161},
      {'name': 'Rina Wati', 'role': 'Admin', 'tasks_completed': 28, 'efficiency': 94.2, 'hours_worked': 159},
    ];
    final member = members[index % members.length];
    return TeamMember(
      id: index + 1,
      name: member['name']! as String,
      role: member['role']! as String,
      tasksCompleted: member['tasks_completed']! as int,
      efficiency: member['efficiency']! as double,
      hoursWorked: member['hours_worked']! as int,
    );
  }
}

class TopPerformer {
  final int id;
  final String name;
  final String achievement;
  final double score;

  TopPerformer({
    required this.id,
    required this.name,
    required this.achievement,
    required this.score,
  });

  factory TopPerformer.fromJson(Map<String, dynamic> json) {
    return TopPerformer(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      achievement: json['achievement'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
    );
  }

  static TopPerformer dummy(int index) {
    final performers = [
      {'name': 'Ahmad Fauzi', 'achievement': 'Efisiensi Tertinggi', 'score': 92.5},
      {'name': 'Rina Wati', 'achievement': 'Akurasi Terbaik', 'score': 94.2},
      {'name': 'Dewi Sari', 'achievement': 'Quality Control Terbaik', 'score': 90.1},
    ];
    final performer = performers[index % performers.length];
    return TopPerformer(
      id: index + 1,
      name: performer['name']! as String,
      achievement: performer['achievement']! as String,
      score: performer['score']! as double,
    );
  }
}

class ActivityTrend {
  final String date;
  final int totalActivities;
  final double averageEfficiency;

  ActivityTrend({
    required this.date,
    required this.totalActivities,
    required this.averageEfficiency,
  });

  factory ActivityTrend.fromJson(Map<String, dynamic> json) {
    return ActivityTrend(
      date: json['date'] ?? '',
      totalActivities: json['total_activities'] ?? 0,
      averageEfficiency: (json['average_efficiency'] ?? 0).toDouble(),
    );
  }

  static ActivityTrend dummy(int index) {
    final now = DateTime.now();
    final date = now.subtract(Duration(days: 29 - index));
    final activities = [15, 18, 22, 19, 25, 23, 20, 17, 21, 24];
    final efficiencies = [85.2, 87.1, 89.3, 86.7, 91.1, 88.8, 87.9, 84.5, 90.2, 89.6];
    
    return ActivityTrend(
      date: date.toString().split(' ')[0],
      totalActivities: activities[index % activities.length],
      averageEfficiency: efficiencies[index % efficiencies.length],
    );
  }
}

// Warehouse Capacity Report Models
class WarehouseCapacityReport {
  final List<WarehouseCapacity> warehouses;
  final double overallUtilization;
  final List<CapacityAlert> capacityAlerts;

  WarehouseCapacityReport({
    required this.warehouses,
    required this.overallUtilization,
    required this.capacityAlerts,
  });

  factory WarehouseCapacityReport.fromJson(Map<String, dynamic> json) {
    return WarehouseCapacityReport(
      warehouses: (json['warehouses'] as List?)
          ?.map((e) => WarehouseCapacity.fromJson(e))
          .toList() ?? [],
      overallUtilization: (json['overall_utilization'] ?? 0).toDouble(),
      capacityAlerts: (json['capacity_alerts'] as List?)
          ?.map((e) => CapacityAlert.fromJson(e))
          .toList() ?? [],
    );
  }

  static WarehouseCapacityReport dummy() {
    return WarehouseCapacityReport(
      warehouses: List.generate(4, (index) => WarehouseCapacity.dummy(index)),
      overallUtilization: 82.4,
      capacityAlerts: List.generate(3, (index) => CapacityAlert.dummy(index)),
    );
  }
}

class WarehouseCapacity {
  final int id;
  final String name;
  final double totalCapacity;
  final double usedCapacity;
  final double utilizationPercentage;
  final String status;

  WarehouseCapacity({
    required this.id,
    required this.name,
    required this.totalCapacity,
    required this.usedCapacity,
    required this.utilizationPercentage,
    required this.status,
  });

  factory WarehouseCapacity.fromJson(Map<String, dynamic> json) {
    return WarehouseCapacity(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      totalCapacity: (json['total_capacity'] ?? 0).toDouble(),
      usedCapacity: (json['used_capacity'] ?? 0).toDouble(),
      utilizationPercentage: (json['utilization_percentage'] ?? 0).toDouble(),
      status: json['status'] ?? '',
    );
  }

  static WarehouseCapacity dummy(int index) {
    final warehouses = [
      {'name': 'Gudang A', 'total_capacity': 1000.0, 'used_capacity': 785.0, 'utilization_percentage': 78.5, 'status': 'Normal'},
      {'name': 'Gudang B', 'total_capacity': 1200.0, 'used_capacity': 1105.0, 'utilization_percentage': 92.1, 'status': 'High'},
      {'name': 'Gudang C', 'total_capacity': 800.0, 'used_capacity': 686.0, 'utilization_percentage': 85.7, 'status': 'Normal'},
      {'name': 'Gudang D', 'total_capacity': 1500.0, 'used_capacity': 975.0, 'utilization_percentage': 65.0, 'status': 'Low'},
    ];
    final warehouse = warehouses[index % warehouses.length];
    return WarehouseCapacity(
      id: index + 1,
      name: warehouse['name']! as String,
      totalCapacity: warehouse['total_capacity']! as double,
      usedCapacity: warehouse['used_capacity']! as double,
      utilizationPercentage: warehouse['utilization_percentage']! as double,
      status: warehouse['status']! as String,
    );
  }
}

class CapacityAlert {
  final int id;
  final String warehouseName;
  final String alertType;
  final String message;
  final String severity;

  CapacityAlert({
    required this.id,
    required this.warehouseName,
    required this.alertType,
    required this.message,
    required this.severity,
  });

  factory CapacityAlert.fromJson(Map<String, dynamic> json) {
    return CapacityAlert(
      id: json['id'] ?? 0,
      warehouseName: json['warehouse_name'] ?? '',
      alertType: json['alert_type'] ?? '',
      message: json['message'] ?? '',
      severity: json['severity'] ?? '',
    );
  }

  static CapacityAlert dummy(int index) {
    final alerts = [
      {'warehouse_name': 'Gudang B', 'alert_type': 'High Utilization', 'message': 'Kapasitas mencapai 92.1%', 'severity': 'warning'},
      {'warehouse_name': 'Gudang C', 'alert_type': 'Near Full', 'message': 'Menuju kapasitas penuh dalam 7 hari', 'severity': 'info'},
      {'warehouse_name': 'Gudang A', 'alert_type': 'Optimization Needed', 'message': 'Diperlukan optimasi tata letak', 'severity': 'low'},
    ];
    final alert = alerts[index % alerts.length];
    return CapacityAlert(
      id: index + 1,
      warehouseName: alert['warehouse_name']! as String,
      alertType: alert['alert_type']! as String,
      message: alert['message']! as String,
      severity: alert['severity']! as String,
    );
  }
}

// Optimization Report Models
class OptimizationReport {
  final List<OptimizationRecord> optimizations;
  final PerformanceMetrics performanceMetrics;
  final AlgorithmEffectiveness algorithmEffectiveness;

  OptimizationReport({
    required this.optimizations,
    required this.performanceMetrics,
    required this.algorithmEffectiveness,
  });

  factory OptimizationReport.fromJson(Map<String, dynamic> json) {
    return OptimizationReport(
      optimizations: (json['optimizations'] as List?)
          ?.map((e) => OptimizationRecord.fromJson(e))
          .toList() ?? [],
      performanceMetrics: PerformanceMetrics.fromJson(json['performance_metrics'] ?? {}),
      algorithmEffectiveness: AlgorithmEffectiveness.fromJson(json['algorithm_effectiveness'] ?? {}),
    );
  }

  static OptimizationReport dummy() {
    return OptimizationReport(
      optimizations: List.generate(5, (index) => OptimizationRecord.dummy(index)),
      performanceMetrics: PerformanceMetrics.dummy(),
      algorithmEffectiveness: AlgorithmEffectiveness.dummy(),
    );
  }
}

class OptimizationRecord {
  final int id;
  final String warehouseName;
  final String startTime;
  final String endTime;
  final double improvementPercentage;
  final String status;

  OptimizationRecord({
    required this.id,
    required this.warehouseName,
    required this.startTime,
    required this.endTime,
    required this.improvementPercentage,
    required this.status,
  });

  factory OptimizationRecord.fromJson(Map<String, dynamic> json) {
    return OptimizationRecord(
      id: json['id'] ?? 0,
      warehouseName: json['warehouse_name'] ?? '',
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      improvementPercentage: (json['improvement_percentage'] ?? 0).toDouble(),
      status: json['status'] ?? '',
    );
  }

  static OptimizationRecord dummy(int index) {
    final optimizations = [
      {'warehouse_name': 'Gudang A', 'start_time': '2024-11-01 09:00:00', 'end_time': '2024-11-01 11:30:00', 'improvement_percentage': 12.5, 'status': 'Completed'},
      {'warehouse_name': 'Gudang B', 'start_time': '2024-11-02 14:00:00', 'end_time': '2024-11-02 16:45:00', 'improvement_percentage': 8.3, 'status': 'Completed'},
      {'warehouse_name': 'Gudang C', 'start_time': '2024-11-03 10:30:00', 'end_time': '2024-11-03 13:15:00', 'improvement_percentage': 15.7, 'status': 'Completed'},
      {'warehouse_name': 'Gudang D', 'start_time': '2024-11-04 08:00:00', 'end_time': '2024-11-04 10:20:00', 'improvement_percentage': 9.2, 'status': 'Completed'},
      {'warehouse_name': 'Gudang A', 'start_time': '2024-11-05 15:00:00', 'end_time': '', 'improvement_percentage': 0.0, 'status': 'In Progress'},
    ];
    final optimization = optimizations[index % optimizations.length];
    return OptimizationRecord(
      id: index + 1,
      warehouseName: optimization['warehouse_name']! as String,
      startTime: optimization['start_time']! as String,
      endTime: optimization['end_time']! as String,
      improvementPercentage: optimization['improvement_percentage']! as double,
      status: optimization['status']! as String,
    );
  }
}

class PerformanceMetrics {
  final double averageImprovement;
  final int totalOptimizations;
  final double timeReduction;
  final double costSavings;

  PerformanceMetrics({
    required this.averageImprovement,
    required this.totalOptimizations,
    required this.timeReduction,
    required this.costSavings,
  });

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      averageImprovement: (json['average_improvement'] ?? 0).toDouble(),
      totalOptimizations: json['total_optimizations'] ?? 0,
      timeReduction: (json['time_reduction'] ?? 0).toDouble(),
      costSavings: (json['cost_savings'] ?? 0).toDouble(),
    );
  }

  static PerformanceMetrics dummy() {
    return PerformanceMetrics(
      averageImprovement: 11.4,
      totalOptimizations: 24,
      timeReduction: 32.7,
      costSavings: 125000000,
    );
  }
}

class AlgorithmEffectiveness {
  final double accuracyRate;
  final double convergenceRate;
  final double executionTime;
  final String algorithmVersion;

  AlgorithmEffectiveness({
    required this.accuracyRate,
    required this.convergenceRate,
    required this.executionTime,
    required this.algorithmVersion,
  });

  factory AlgorithmEffectiveness.fromJson(Map<String, dynamic> json) {
    return AlgorithmEffectiveness(
      accuracyRate: (json['accuracy_rate'] ?? 0).toDouble(),
      convergenceRate: (json['convergence_rate'] ?? 0).toDouble(),
      executionTime: (json['execution_time'] ?? 0).toDouble(),
      algorithmVersion: json['algorithm_version'] ?? '',
    );
  }

  static AlgorithmEffectiveness dummy() {
    return AlgorithmEffectiveness(
      accuracyRate: 94.3,
      convergenceRate: 87.9,
      executionTime: 145.7,
      algorithmVersion: 'SA-v2.1.3',
    );
  }
}

// Latest Reports Models
class LatestReports {
  final List<LatestActivity> latestActivities;
  final List<LatestOptimization> latestOptimizations;
  final List<RecentPlacement> recentPlacements;
  final List<SystemAlert> alerts;

  LatestReports({
    required this.latestActivities,
    required this.latestOptimizations,
    required this.recentPlacements,
    required this.alerts,
  });

  factory LatestReports.fromJson(Map<String, dynamic> json) {
    return LatestReports(
      latestActivities: (json['latest_activities'] as List?)
          ?.map((e) => LatestActivity.fromJson(e))
          .toList() ?? [],
      latestOptimizations: (json['latest_optimizations'] as List?)
          ?.map((e) => LatestOptimization.fromJson(e))
          .toList() ?? [],
      recentPlacements: (json['recent_placements'] as List?)
          ?.map((e) => RecentPlacement.fromJson(e))
          .toList() ?? [],
      alerts: (json['alerts'] as List?)
          ?.map((e) => SystemAlert.fromJson(e))
          .toList() ?? [],
    );
  }

  static LatestReports dummy() {
    return LatestReports(
      latestActivities: List.generate(5, (index) => LatestActivity.dummy(index)),
      latestOptimizations: List.generate(3, (index) => LatestOptimization.dummy(index)),
      recentPlacements: List.generate(4, (index) => RecentPlacement.dummy(index)),
      alerts: List.generate(3, (index) => SystemAlert.dummy(index)),
    );
  }
}

class LatestActivity {
  final int id;
  final String action;
  final String description;
  final String timestamp;
  final String user;

  LatestActivity({
    required this.id,
    required this.action,
    required this.description,
    required this.timestamp,
    required this.user,
  });

  factory LatestActivity.fromJson(Map<String, dynamic> json) {
    return LatestActivity(
      id: json['id'] ?? 0,
      action: json['action'] ?? '',
      description: json['description'] ?? '',
      timestamp: json['timestamp'] ?? '',
      user: json['user'] ?? '',
    );
  }

  static LatestActivity dummy(int index) {
    final activities = [
      {'action': 'Barang Masuk', 'description': 'Penambahan 25 unit Laptop Dell', 'user': 'Ahmad Fauzi'},
      {'action': 'Optimasi', 'description': 'Optimasi Gudang A selesai dengan peningkatan 12.5%', 'user': 'System'},
      {'action': 'Barang Keluar', 'description': 'Pengiriman 15 unit Mouse Wireless', 'user': 'Siti Rahayu'},
      {'action': 'Stock Check', 'description': 'Pengecekan stock area B-12', 'user': 'Budi Santoso'},
      {'action': 'Penempatan', 'description': 'Penempatan ulang 40 unit Keyboard', 'user': 'Dewi Sari'},
    ];
    final activity = activities[index % activities.length];
    final now = DateTime.now();
    final timestamp = now.subtract(Duration(hours: index + 1));
    
    return LatestActivity(
      id: index + 1,
      action: activity['action']! as String,
      description: activity['description']! as String,
      timestamp: timestamp.toString(),
      user: activity['user']! as String,
    );
  }
}

class LatestOptimization {
  final int id;
  final String warehouseName;
  final String status;
  final double improvement;
  final String completedAt;

  LatestOptimization({
    required this.id,
    required this.warehouseName,
    required this.status,
    required this.improvement,
    required this.completedAt,
  });

  factory LatestOptimization.fromJson(Map<String, dynamic> json) {
    return LatestOptimization(
      id: json['id'] ?? 0,
      warehouseName: json['warehouse_name'] ?? '',
      status: json['status'] ?? '',
      improvement: (json['improvement'] ?? 0).toDouble(),
      completedAt: json['completed_at'] ?? '',
    );
  }

  static LatestOptimization dummy(int index) {
    final optimizations = [
      {'warehouse_name': 'Gudang A', 'status': 'Completed', 'improvement': 12.5},
      {'warehouse_name': 'Gudang B', 'status': 'Completed', 'improvement': 8.3},
      {'warehouse_name': 'Gudang C', 'status': 'In Progress', 'improvement': 0.0},
    ];
    final optimization = optimizations[index % optimizations.length];
    final now = DateTime.now();
    final completedAt = now.subtract(Duration(days: index + 1));
    
    return LatestOptimization(
      id: index + 1,
      warehouseName: optimization['warehouse_name']! as String,
      status: optimization['status']! as String,
      improvement: optimization['improvement']! as double,
      completedAt: completedAt.toString(),
    );
  }
}

class RecentPlacement {
  final int id;
  final String itemName;
  final int quantity;
  final String location;
  final String placedAt;

  RecentPlacement({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.location,
    required this.placedAt,
  });

  factory RecentPlacement.fromJson(Map<String, dynamic> json) {
    return RecentPlacement(
      id: json['id'] ?? 0,
      itemName: json['item_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      location: json['location'] ?? '',
      placedAt: json['placed_at'] ?? '',
    );
  }

  static RecentPlacement dummy(int index) {
    final placements = [
      {'item_name': 'Laptop Dell Inspiron', 'quantity': 25, 'location': 'A-12-03'},
      {'item_name': 'Mouse Wireless Logitech', 'quantity': 50, 'location': 'B-08-15'},
      {'item_name': 'Keyboard Mechanical', 'quantity': 30, 'location': 'A-15-07'},
      {'item_name': 'Monitor LED 24"', 'quantity': 15, 'location': 'C-05-12'},
    ];
    final placement = placements[index % placements.length];
    final now = DateTime.now();
    final placedAt = now.subtract(Duration(hours: (index + 1) * 2));
    
    return RecentPlacement(
      id: index + 1,
      itemName: placement['item_name']! as String,
      quantity: placement['quantity']! as int,
      location: placement['location']! as String,
      placedAt: placedAt.toString(),
    );
  }
}

class SystemAlert {
  final int id;
  final String type;
  final String message;
  final String severity;
  final String createdAt;

  SystemAlert({
    required this.id,
    required this.type,
    required this.message,
    required this.severity,
    required this.createdAt,
  });

  factory SystemAlert.fromJson(Map<String, dynamic> json) {
    return SystemAlert(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      message: json['message'] ?? '',
      severity: json['severity'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  static SystemAlert dummy(int index) {
    final alerts = [
      {'type': 'Stock', 'message': 'Stok Mouse Wireless di bawah minimum', 'severity': 'warning'},
      {'type': 'Capacity', 'message': 'Gudang B mencapai 95% kapasitas', 'severity': 'critical'},
      {'type': 'System', 'message': 'Optimasi terjadwal akan dimulai malam ini', 'severity': 'info'},
    ];
    final alert = alerts[index % alerts.length];
    final now = DateTime.now();
    final createdAt = now.subtract(Duration(hours: (index + 1) * 3));
    
    return SystemAlert(
      id: index + 1,
      type: alert['type']! as String,
      message: alert['message']! as String,
      severity: alert['severity']! as String,
      createdAt: createdAt.toString(),
    );
  }
}