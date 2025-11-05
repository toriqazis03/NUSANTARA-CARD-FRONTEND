// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import '../lib/core/network/api_client.dart';
import '../lib/core/storage/enhanced_local_storage.dart';
import '../lib/features/analytics/data/analytics_service.dart';
import '../lib/features/area_gudang/services/area_gudang_service.dart';
import '../lib/features/auth/data/auth_service.dart';
import '../lib/features/barang/services/barang_service.dart';
import '../lib/features/gudang/data/gudang_service.dart';
import '../lib/features/kategori_barang/services/kategori_barang_service.dart';
import '../lib/features/log_aktivitas/data/log_aktivitas_service.dart';
import '../lib/features/penempatan_barang/services/penempatan_barang_service.dart';
import '../lib/features/reports/data/reports_service.dart';
import '../lib/features/users/data/user_service.dart';
import '../lib/main.dart';

void main() {
  testWidgets('App starts and shows splash screen', (WidgetTester tester) async {
    // Initialize dependencies for testing
    final localStorage = EnhancedLocalStorage();
    await localStorage.init();
    final apiClient = ApiClient(localStorage);
    final authService = AuthService(apiClient, localStorage);

    // Build our app and trigger a frame.
    final userService = UserService(apiClient);
    final gudangService = GudangService(apiClient);
    final areaGudangService = AreaGudangService(apiClient);
    final kategoriBarangService = KategoriBarangService(apiClient);
    final barangService = BarangService(apiClient);
    final penempatanBarangService = PenempatanBarangService(apiClient);
    final analyticsService = AnalyticsService(apiClient);
    final logAktivitasService = LogAktivitasService(apiClient);
    final reportsService = ReportsService(apiClient);
    
    await tester.pumpWidget(MyApp(
      localStorage: localStorage,
      authService: authService,
      userService: userService,
      gudangService: gudangService,
      areaGudangService: areaGudangService,
      kategoriBarangService: kategoriBarangService,
      barangService: barangService,
      penempatanBarangService: penempatanBarangService,
      analyticsService: analyticsService,
      logAktivitasService: logAktivitasService,
      reportsService: reportsService,
    ));

    // Wait for initialization
    await tester.pumpAndSettle();

    // Verify that splash screen elements are present.
    expect(find.text('NCS Warehouse'), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
  });
}
