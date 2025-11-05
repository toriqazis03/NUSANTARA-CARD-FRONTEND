import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/area_gudang/screens/screens.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/barang/screens/screens.dart';
import '../../features/gudang/presentation/screens/create_edit_gudang_screen.dart';
import '../../features/gudang/presentation/screens/gudang_detail_screen.dart';
import '../../features/gudang/presentation/screens/gudang_management_screen.dart';
import '../../features/home/presentation/screens/main_home_screen.dart';
import '../../features/home/presentation/screens/scanner_options_screen.dart';
import '../../features/kategori_barang/screens/screens.dart';
import '../../features/log_aktivitas/presentation/log_aktivitas_screen.dart';
import '../../features/optimization/presentation/screens/optimization_dashboard_screen.dart';
import '../../features/optimization/presentation/screens/optimization_form_screen.dart';
import '../../features/optimization/presentation/screens/optimization_logs_screen.dart';
import '../../features/optimization/presentation/screens/rekomendasi_detail_screen.dart';
import '../../features/optimization/presentation/screens/rekomendasi_list_screen.dart';
import '../../features/penempatan_barang/screens/penempatan_barang_screen.dart';
import '../../features/profile/screens/change_password_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/users/presentation/screens/user_management_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String userManagement = '/users';
  static const String gudangManagement = '/gudang';
  static const String areaGudangManagement = '/area-gudang';
  static const String kategoriBarangManagement = '/kategori-barang';
  static const String barangManagement = '/barang';
  static const String penempatanBarang = '/penempatan-barang';
  static const String scannerOptions = '/scanner-options';
  static const String optimizationDashboard = '/optimization';
  static const String optimizationForm = '/optimization/form';
  static const String optimizationLogs = '/optimization/logs';
  static const String rekomendasiList = '/optimization/recommendations';
  static const String rekomendasiDetail = '/optimization/recommendations/:id';
  static const String editProfile = '/profile/edit';
  static const String changePassword = '/profile/change-password';
  static const String logAktivitas = '/log-aktivitas';

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: splash,
      debugLogDiagnostics: true,
      refreshListenable: authProvider, // Listen to auth state changes
      redirect: (context, state) {
        final isLoggedIn = authProvider.isAuthenticated;
        final isLoggingIn = state.matchedLocation == login;
        final isSplash = state.matchedLocation == splash;

        print('Router redirect: isLoggedIn=$isLoggedIn, location=${state.matchedLocation}');

        // If not logged in and not on login page or splash, redirect to login
        if (!isLoggedIn && !isLoggingIn && !isSplash) {
          print('Redirecting to login');
          return login;
        }

        // If logged in and on login page, redirect to home
        if (isLoggedIn && isLoggingIn) {
          print('Redirecting to home');
          return home;
        }

        // No redirect needed
        return null;
      },
      routes: [
        GoRoute(
          path: splash,
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: login,
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: home,
          name: 'home',
          builder: (context, state) => const MainHomeScreen(),
        ),
        GoRoute(
          path: settings,
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: userManagement,
          name: 'user-management',
          builder: (context, state) => const UserManagementScreen(),
        ),
        GoRoute(
          path: gudangManagement,
          name: 'gudang-management',
          builder: (context, state) => const GudangManagementScreen(),
          routes: [
            GoRoute(
              path: 'detail/:id',
              name: 'gudang-detail',
              builder: (context, state) => GudangDetailScreen(
                gudangId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: 'create',
              name: 'gudang-create',
              builder: (context, state) => const CreateEditGudangScreen(),
            ),
            GoRoute(
              path: 'edit/:id',
              name: 'gudang-edit',
              builder: (context, state) => CreateEditGudangScreen(
                gudangId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: areaGudangManagement,
          name: 'area-gudang-management',
          builder: (context, state) => const AreaGudangManagementScreen(),
          routes: [
            GoRoute(
              path: 'detail/:id',
              name: 'area-gudang-detail',
              builder: (context, state) => AreaGudangDetailScreen(
                areaId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: 'create',
              name: 'area-gudang-create',
              builder: (context, state) => const AreaGudangFormScreen(),
            ),
            GoRoute(
              path: 'edit/:id',
              name: 'area-gudang-edit',
              builder: (context, state) => AreaGudangFormScreen(
                areaId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: kategoriBarangManagement,
          name: 'kategori-barang-management',
          builder: (context, state) => const KategoriBarangManagementScreen(),
          routes: [
            GoRoute(
              path: 'create',
              name: 'kategori-barang-create',
              builder: (context, state) => const KategoriBarangFormScreen(),
            ),
            GoRoute(
              path: ':id',
              name: 'kategori-barang-detail',
              builder: (context, state) => KategoriBarangDetailScreen(
                kategoriBarangId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: ':id/edit',
              name: 'kategori-barang-edit',
              builder: (context, state) => KategoriBarangFormScreen(
                kategoriBarangId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: barangManagement,
          name: 'barang-management',
          builder: (context, state) => const BarangManagementScreen(),
          routes: [
            GoRoute(
              path: 'create',
              name: 'barang-create',
              builder: (context, state) => const BarangFormScreen(),
            ),
            GoRoute(
              path: 'scan',
              name: 'barang-scan',
              builder: (context, state) => const QrScannerScreen(),
            ),
            GoRoute(
              path: ':id',
              name: 'barang-detail',
              builder: (context, state) => BarangDetailScreen(
                barangId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: ':id/edit',
              name: 'barang-edit',
              builder: (context, state) => BarangFormScreen(
                barangId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: penempatanBarang,
          name: 'penempatan-barang',
          builder: (context, state) => const PenempatanBarangScreen(),
        ),
        GoRoute(
          path: scannerOptions,
          name: 'scanner-options',
          builder: (context, state) => const ScannerOptionsScreen(),
        ),
        GoRoute(
          path: optimizationDashboard,
          name: 'optimization-dashboard',
          builder: (context, state) => const OptimizationDashboardScreen(),
        ),
        GoRoute(
          path: optimizationForm,
          name: 'optimization-form',
          builder: (context, state) => const OptimizationFormScreen(),
        ),
        GoRoute(
          path: optimizationLogs,
          name: 'optimization-logs',
          builder: (context, state) => const OptimizationLogsScreen(),
        ),
        GoRoute(
          path: rekomendasiList,
          name: 'rekomendasi-list',
          builder: (context, state) => const RekomendasiListScreen(),
        ),
        GoRoute(
          path: '/optimization/recommendations/:id',
          name: 'rekomendasi-detail',
          builder: (context, state) => RekomendasiDetailScreen(
            rekomendasiId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: editProfile,
          name: 'edit-profile',
          builder: (context, state) {
            final user = authProvider.user;
            if (user == null) {
              return const Scaffold(
                body: Center(child: Text('User not found')),
              );
            }
            return EditProfileScreen(user: user);
          },
        ),
        GoRoute(
          path: changePassword,
          name: 'change-password',
          builder: (context, state) => const ChangePasswordScreen(),
        ),
        GoRoute(
          path: logAktivitas,
          name: 'log-aktivitas',
          builder: (context, state) => const LogAktivitasScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const Text('Page Not Found'),
        ),
        body: const Center(
          child: Text(
            'The page you are looking for does not exist.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}

// Placeholder screens - these will be implemented later
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: const Center(
        child: Text(
          'Settings Screen',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}