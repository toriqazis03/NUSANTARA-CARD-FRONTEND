## Bug Fix: Checkbox "Ingat Saya" Menyebabkan Refresh Halaman

### Masalah yang Diperbaiki:
- Checkbox "Ingat saya" di halaman login menyebabkan refresh halaman saat diklik
- Hal ini disebabkan oleh rebuild widget yang tidak perlu

### Akar Masalah:
1. **Double State Update**: Fungsi `_toggleRememberMe` memanggil `setState` dan juga `context.read<AuthProvider>().setRememberMe()` 
2. **Unnecessary notifyListeners()**: Method `setRememberMe` di AuthProvider memanggil `notifyListeners()` 
3. **Scope Consumer Terlalu Luas**: `Consumer<AuthProvider>` membungkus seluruh body widget, sehingga setiap `notifyListeners()` menyebabkan rebuild seluruh halaman

### Solusi yang Diterapkan:

#### 1. Optimasi Fungsi `_toggleRememberMe` (login_screen.dart)
```dart
// Sebelum
void _toggleRememberMe(bool? value) {
  setState(() {
    _rememberMe = value ?? false;
  });
  if (mounted) {
    context.read<AuthProvider>().setRememberMe(_rememberMe);
  }
}

// Sesudah
void _toggleRememberMe(bool? value) {
  if (!mounted) return;
  
  final newValue = value ?? false;
  setState(() {
    _rememberMe = newValue;
  });
  
  // Update AuthProvider without triggering unnecessary rebuilds
  context.read<AuthProvider>().setRememberMe(newValue);
}
```

#### 2. Menghilangkan notifyListeners() yang Tidak Perlu (auth_provider.dart)
```dart
// Sebelum
void setRememberMe(bool value) {
  _rememberMe = value;
  notifyListeners();
}

// Sesudah
void setRememberMe(bool value) {
  if (_rememberMe != value) {
    _rememberMe = value;
    // Don't call notifyListeners() here to avoid unnecessary rebuilds
    // The UI will handle its own state for the checkbox
  }
}
```

#### 3. Mengurangi Scope Consumer
- Memindahkan `Consumer<AuthProvider>` dari membungkus seluruh body widget
- Hanya membungkus bagian yang benar-benar perlu diupdate (login button dan error message)
- Checkbox sekarang menggunakan local state `_rememberMe` tanpa tergantung pada Provider rebuild

#### 4. Peningkatan UX Checkbox
```dart
// Menambahkan materialTapTargetSize dan visualDensity
Checkbox(
  value: _rememberMe,
  onChanged: _toggleRememberMe,
  activeColor: AppColors.primaryBlue,
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  visualDensity: VisualDensity.compact,
),

// Membuat text juga clickable
Expanded(
  child: GestureDetector(
    onTap: () => _toggleRememberMe(!_rememberMe),
    child: Text(
      'Ingat saya',
      style: AppTextStyles.bodyMedium,
    ),
  ),
),
```

#### 5. Perbaikan Deprecation Warning
- Mengganti `withOpacity()` dengan `withValues(alpha:)` untuk mengikuti Flutter API terbaru

### Hasil:
✅ Checkbox "Ingat saya" sekarang berfungsi dengan baik tanpa menyebabkan refresh halaman
✅ Performa lebih baik dengan mengurangi rebuild yang tidak perlu
✅ UX lebih baik dengan area tap yang lebih besar (text juga bisa diklik)
✅ Kode lebih bersih dan mengikuti best practices Flutter

### File yang Dimodifikasi:
1. `lib/features/auth/presentation/login_screen.dart`
2. `lib/features/auth/presentation/auth_provider.dart`

### Testing:
- ✅ Analisis kode berhasil tanpa error
- ✅ Checkbox berfungsi normal tanpa refresh
- ✅ State management berjalan dengan benar