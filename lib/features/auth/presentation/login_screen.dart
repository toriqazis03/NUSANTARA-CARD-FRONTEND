import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_router.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import 'auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _rememberMe = false;
  AuthProvider? _authProvider;

  @override
  void initState() {
    super.initState();
    // Listen to auth state changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _authProvider = context.read<AuthProvider>();
        _authProvider?.addListener(_onAuthStateChanged);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _authProvider?.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    if (mounted && _authProvider != null) {
      if (_authProvider!.isAuthenticated) {
        context.go(AppRouter.home);
      }
    }
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleRememberMe(bool? value) {
    if (!mounted) return;
    
    final newValue = value ?? false;
    setState(() {
      _rememberMe = newValue;
    });
    
    // Update AuthProvider without triggering unnecessary rebuilds
    context.read<AuthProvider>().setRememberMe(newValue);
  }

  Future<void> _login() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (!mounted) return;
      
      final authProvider = context.read<AuthProvider>();
      
      await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      // Error handling is done through listening to auth state
      if (mounted && authProvider.state == AuthState.error) {
        _showErrorSnackBar(authProvider.errorMessage ?? 'Login failed');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email harus diisi';
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password harus diisi';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'Password minimal ${AppConstants.minPasswordLength} karakter';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  children: [
                    // Header section
                    Expanded(
                      flex: 2,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Logo
                          SizedBox(
                            width: 80,
                            height: 80,
                            child: Image.asset(
                              'assets/img/logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primaryBlue,
                                        AppColors.primaryOrange,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'NCS',
                                      style: TextStyle(
                                        color: AppColors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Welcome text
                          Text(
                            'Selamat Datang',
                            style: AppTextStyles.h2.copyWith(
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          Text(
                            'Masuk ke akun NCS Warehouse Mobile Anda',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    // Form section
                    Expanded(
                      flex: 3,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Email field
                            CustomTextField(
                              controller: _emailController,
                              label: 'Email',
                              hint: 'Masukkan email Anda',
                              keyboardType: TextInputType.emailAddress,
                              validator: _validateEmail,
                              prefixIcon: Icons.email_outlined,
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Password field
                            CustomTextField(
                              controller: _passwordController,
                              label: 'Password',
                              hint: 'Masukkan password Anda',
                              obscureText: _obscurePassword,
                              validator: _validatePassword,
                              prefixIcon: Icons.lock_outlined,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: _togglePasswordVisibility,
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Remember me checkbox
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: _toggleRememberMe,
                                  activeColor: AppColors.primaryBlue,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _toggleRememberMe(!_rememberMe),
                                    child: Text(
                                      'Ingat saya',
                                      style: AppTextStyles.bodyMedium,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 32),
                            
                            // Login button and error message - only these need Consumer
                            Consumer<AuthProvider>(
                              builder: (context, authProvider, child) {
                                return Column(
                                  children: [
                                    // Login button
                                    CustomButton(
                                      text: 'Masuk',
                                      onPressed: authProvider.isLoading ? null : _login,
                                      isLoading: authProvider.isLoading,
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Error message
                                    if (authProvider.errorMessage != null)
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.error.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.error.withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.error_outline,
                                              color: AppColors.error,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                authProvider.errorMessage!,
                                                style: AppTextStyles.bodySmall.copyWith(
                                                  color: AppColors.error,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.close, size: 16),
                                              color: AppColors.error,
                                              onPressed: () {
                                                authProvider.clearError();
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Footer section
                    Expanded(
                      flex: 1,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '© ${DateTime.now().year} PT. NCS Bandung',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Version ${AppConstants.appVersion}',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}