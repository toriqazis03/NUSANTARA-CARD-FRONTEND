## Bug Fix: Update Profile Menyebabkan Logout Otomatis

### Masalah yang Diperbaiki:
- Saat menekan button "Perbarui Profile" aplikasi melakukan reload dan logout otomatis kembali ke halaman login
- Bug serupa juga terjadi pada fitur "Ubah Password"

### Akar Masalah:
1. **API Interceptor Terlalu Agresif**: Di `ApiClient`, interceptor error handling untuk status 401 langsung melakukan `clearAllData()` yang menyebabkan logout otomatis
2. **AuthState Error**: Di `AuthProvider`, ketika update profile gagal, state berubah menjadi `AuthState.error` yang bisa memicu logout
3. **Error Handling Tidak Tepat**: Screen tidak menggunakan return value yang tepat untuk menentukan success/failure

### Solusi yang Diterapkan:

#### 1. Perbaikan API Interceptor (api_client.dart)
```dart
// Sebelum: Selalu clear auth data untuk semua 401 errors
if (error.response?.statusCode == 401) {
  await _localStorage.clearAllData(); // ❌ Terlalu agresif
}

// Sesudah: Selektif clear auth data
if (error.response?.statusCode == 401) {
  // Skip clear untuk refresh token endpoint (avoid infinite loop)
  if (error.requestOptions.path == AppConstants.refreshEndpoint) {
    await _localStorage.clearAllData();
    return;
  }
  
  // Try refresh token first
  final refreshed = await _attemptTokenRefresh();
  if (refreshed) {
    // Retry with new token
    // ...
  }
  
  // Only clear auth data if NOT profile/password update
  if (!error.requestOptions.path.contains('/auth/update-profile') &&
      !error.requestOptions.path.contains('/auth/change-password')) {
    await _localStorage.clearAllData();
  }
}
```

#### 2. Perbaikan AuthProvider Methods (auth_provider.dart)
```dart
// Sebelum: Void method dengan setState ke error
Future<void> updateProfile(UpdateProfileRequest request) async {
  result.fold(
    (failure) {
      _setState(AuthState.error); // ❌ Bisa trigger logout
    },
    // ...
  );
}

// Sesudah: Return bool dan maintain authenticated state
Future<bool> updateProfile(UpdateProfileRequest request) async {
  return result.fold(
    (failure) {
      _errorMessage = failure.message;
      _setState(AuthState.authenticated); // ✅ Keep authenticated
      return false;
    },
    (user) {
      _user = user;
      _setState(AuthState.authenticated);
      return true;
    },
  );
}
```

#### 3. Update Screen Error Handling (edit_profile_screen.dart & change_password_screen.dart)
```dart
// Sebelum: Check authProvider.state
await authProvider.updateProfile(request);
if (authProvider.state == AuthState.authenticated) {
  // success
} else if (authProvider.state == AuthState.error) {
  // error
}

// Sesudah: Use return value
final success = await authProvider.updateProfile(request);
if (success) {
  _showSuccessSnackBar('Profile berhasil diperbarui');
  context.pop();
} else {
  _showErrorSnackBar(authProvider.errorMessage ?? 'Gagal memperbarui profile');
}
```

### Benefit dari Perbaikan:
1. ✅ **Tidak Ada Logout Otomatis**: Update profile dan change password tidak lagi menyebabkan logout
2. ✅ **Error Handling yang Tepat**: Error ditampilkan kepada user tanpa mengganggu session
3. ✅ **User Experience Lebih Baik**: User tetap login dan bisa mencoba lagi jika terjadi error
4. ✅ **Session Management Lebih Robust**: Token refresh masih berfungsi dengan baik
5. ✅ **Security Tetap Terjaga**: Logout otomatis masih terjadi untuk error authentication yang memang seharusnya logout

### File yang Dimodifikasi:
1. `lib/core/network/api_client.dart` - Perbaikan interceptor error handling
2. `lib/features/auth/presentation/auth_provider.dart` - Return bool dan maintain state
3. `lib/features/profile/screens/edit_profile_screen.dart` - Update error handling
4. `lib/features/profile/screens/change_password_screen.dart` - Update error handling

### Testing Skenario:
- ✅ Update profile dengan data valid → Success, tidak logout
- ✅ Update profile dengan data invalid → Error message, tetap login
- ✅ Update profile dengan token expired → Auto refresh token
- ✅ Change password dengan data valid → Success, tidak logout
- ✅ Change password dengan password salah → Error message, tetap login
- ✅ Login/logout normal → Masih berfungsi dengan baik
- ✅ Token expiry handling → Masih berfungsi dengan baik

### Catatan:
- Fitur update profile dan change password sekarang sudah stabil
- User dapat menggunakan fitur ini tanpa khawatir logout tidak diinginkan
- Error handling lebih user-friendly dengan pesan yang jelas