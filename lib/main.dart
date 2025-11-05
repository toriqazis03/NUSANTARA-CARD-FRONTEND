import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/storage/enhanced_local_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_router.dart';
import 'features/analytics/data/analytics_service.dart';
import 'features/analytics/presentation/analytics_provider.dart';
import 'features/area_gudang/providers/area_gudang_provider.dart';
import 'features/area_gudang/services/area_gudang_service.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/barang/providers/barang_provider.dart';
import 'features/barang/services/barang_service.dart';
import 'features/gudang/data/gudang_service.dart';
import 'features/gudang/presentation/providers/gudang_provider.dart';
import 'features/kategori_barang/providers/kategori_barang_provider.dart';
import 'features/kategori_barang/services/kategori_barang_service.dart';
import 'features/log_aktivitas/data/log_aktivitas_service.dart';
import 'features/log_aktivitas/presentation/log_aktivitas_provider.dart';
import 'features/optimization/presentation/providers/optimization_provider.dart';
import 'features/optimization/presentation/providers/rekomendasi_provider.dart';
import 'features/penempatan_barang/providers/penempatan_barang_provider.dart';
import 'features/penempatan_barang/services/penempatan_barang_service.dart';
import 'features/reports/data/reports_service.dart';
import 'features/reports/presentation/reports_provider.dart';
import 'features/users/data/user_service.dart';
import 'features/users/presentation/user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize enhanced local storage with SQLite
  final localStorage = EnhancedLocalStorage();
  await localStorage.init();
  
  // Initialize API client
  final apiClient = ApiClient(localStorage);
  
  // Initialize auth service
  final authService = AuthService(apiClient, localStorage);
  
  // Initialize user service
  final userService = UserService(apiClient);
  
  // Initialize gudang service
  final gudangService = GudangService(apiClient);
  
  // Initialize area gudang service
  final areaGudangService = AreaGudangService(apiClient);
  
  // Initialize kategori barang service
  final kategoriBarangService = KategoriBarangService(apiClient);
  
  // Initialize barang service
  final barangService = BarangService(apiClient);
  
  // Initialize penempatan barang service
  final penempatanBarangService = PenempatanBarangService(apiClient);
  
  // Initialize analytics service
  final analyticsService = AnalyticsService(apiClient);
  
  // Initialize log aktivitas service
  final logAktivitasService = LogAktivitasService(apiClient);
  
  // Initialize reports service
  final reportsService = ReportsService(apiClient);
  
  runApp(MyApp(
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
}

class MyApp extends StatelessWidget {
  final EnhancedLocalStorage localStorage;
  final AuthService authService;
  final UserService userService;
  final GudangService gudangService;
  final AreaGudangService areaGudangService;
  final KategoriBarangService kategoriBarangService;
  final BarangService barangService;
  final PenempatanBarangService penempatanBarangService;
  final AnalyticsService analyticsService;
  final LogAktivitasService logAktivitasService;
  final ReportsService reportsService;

  const MyApp({
    super.key,
    required this.localStorage,
    required this.authService,
    required this.userService,
    required this.gudangService,
    required this.areaGudangService,
    required this.kategoriBarangService,
    required this.barangService,
    required this.penempatanBarangService,
    required this.analyticsService,
    required this.logAktivitasService,
    required this.reportsService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: authService),
        Provider.value(value: userService),
        Provider.value(value: gudangService),
        Provider.value(value: areaGudangService),
        Provider.value(value: kategoriBarangService),
        Provider.value(value: barangService),
        Provider.value(value: penempatanBarangService),
        Provider.value(value: analyticsService),
        Provider.value(value: logAktivitasService),
        Provider.value(value: reportsService),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(userService),
        ),
        ChangeNotifierProvider(
          create: (_) => GudangProvider(gudangService),
        ),
        ChangeNotifierProvider(
          create: (_) => AreaGudangProvider(areaGudangService),
        ),
        ChangeNotifierProvider(
          create: (_) => KategoriBarangProvider(kategoriBarangService),
        ),
        ChangeNotifierProvider(
          create: (_) => BarangProvider(barangService),
        ),
        ChangeNotifierProvider(
          create: (_) => PenempatanBarangProvider(penempatanBarangService),
        ),
        ChangeNotifierProvider(
          create: (_) => OptimizationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RekomendasiProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AnalyticsProvider(analyticsService),
        ),
        ChangeNotifierProvider(
          create: (_) => LogAktivitasProvider(logAktivitasService),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportsProvider(reportsService),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: AppRouter.createRouter(authProvider),
          );
        },
      ),
    );
  }
}