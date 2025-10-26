# NCS Warehouse Mobile

Aplikasi mobile untuk manajemen gudang PT. NCS Bandung yang dibangun dengan Flutter.

## Features (Phase 1)

### ✅ Project Setup
- [x] Flutter project dengan struktur folder yang proper
- [x] Setup dependencies (Dio, Provider, SharedPreferences, dll.)
- [x] Environment configuration

### ✅ Core Infrastructure
- [x] HTTP client dengan Dio (base URL + interceptors)
- [x] API service base class
- [x] Local storage dengan SharedPreferences
- [x] App router/navigation dengan GoRouter
- [x] State management dengan Provider

### ✅ Authentication Module
- [x] User model dengan fromJson/toJson
- [x] AuthService untuk handle API calls
- [x] AuthProvider untuk state management
- [x] Login screen UI yang profesional
- [x] Login functionality terintegrasi dengan API
- [x] Token storage & management
- [x] Auth middleware/guards
- [x] Auto-logout ketika token expired

### ✅ UI/UX
- [x] Splash screen dengan logo NCS
- [x] Professional theme dengan warna sesuai logo
- [x] Background putih dengan accent biru dan oranye
- [x] Custom widgets (CustomTextField, CustomButton)

## Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Provider
- **HTTP Client**: Dio
- **Routing**: GoRouter
- **Local Storage**: SharedPreferences
- **Architecture**: Clean Architecture (Features, Core, Shared)

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  provider: ^6.1.1
  
  # HTTP & API
  dio: ^5.3.2
  retrofit: ^4.0.3
  json_annotation: ^4.8.1
  
  # Local Storage
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  
  # UI & Navigation
  go_router: ^12.1.1
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.0
  
  # Scanner & Camera
  qr_code_scanner: ^1.0.1
  camera: ^0.10.5+5
  
  # Utils
  equatable: ^2.0.5
  dartz: ^0.10.1
  intl: ^0.18.1
```

## Project Structure

```
lib/
├── core/
│   ├── constants/          # App constants & configurations
│   ├── errors/            # Error handling (failures, exceptions)
│   ├── network/           # HTTP client & API configurations
│   ├── storage/           # Local storage implementations
│   ├── theme/             # App theme & styling
│   └── utils/             # App router & utilities
├── features/
│   ├── auth/              # Authentication feature
│   │   ├── data/          # Models, services, repositories
│   │   └── presentation/  # UI screens & providers
│   └── splash/            # Splash screen feature
└── shared/
    ├── widgets/           # Reusable UI components
    └── utils/             # Shared utilities
```

## API Integration

### Base URL
```
http://localhost:8000/api
```

### Authentication Endpoints
- `POST /auth/login` - User login
- `POST /auth/logout` - User logout
- `POST /auth/refresh` - Token refresh
- `GET /auth/me` - Get current user

### API Response Format
```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "user": {
      "id": 1,
      "nama": "Supervisor NCS",
      "email": "supervisor@ncs.com",
      "nomor_telepon": "081234567890",
      "aktif": true,
      "role": "supervisor",
      "permissions": ["read", "write"],
      "created_at": "2025-10-16T10:43:56.000000Z",
      "updated_at": "2025-10-16T10:43:56.000000Z"
    },
    "token": "1|abc123def456...",
    "token_type": "Bearer"
  }
}
```

## Getting Started

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ncs_warehouse_mobile
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Configuration

### Environment Setup
Update base URL di `lib/core/constants/app_constants.dart`:
```dart
static const String baseUrl = 'http://your-api-url/api';
```

### Assets
Logo aplikasi disimpan di `assets/img/logo.png`

## Features Screenshots

### Splash Screen
- Logo NCS dengan animasi scale dan opacity
- Loading indicator dengan warna tema
- Informasi versi dan copyright

### Login Screen
- Design profesional dengan tema NCS
- Form validation
- Remember me functionality
- Error handling dengan UI feedback
- Loading state management

## Design System

### Colors
- **Primary Blue**: `#2E3B82` (dari logo NCS)
- **Primary Orange**: `#FF6B35` (dari logo NCS)
- **Background**: `#FFFFFF` (putih bersih)
- **Text**: Gradasi abu-abu untuk hierarki yang jelas

### Typography
- Font family: SF Pro Display
- Heading sizes: H1 (32px), H2 (28px), H3 (24px), H4 (20px)
- Body text: Large (16px), Medium (14px), Small (12px)

### Components
- **CustomTextField**: Input field dengan styling konsisten
- **CustomButton**: Button dengan multiple variants (primary, secondary, outline, text)
- **Form validation**: Real-time validation dengan error messages

## Next Steps (Phase 2)

- [ ] Dashboard/Home screen
- [ ] Product management
- [ ] Inventory tracking
- [ ] QR Code scanner
- [ ] Reports & analytics
- [ ] User management
- [ ] Settings & preferences

## Development Team

**NCS Development Team**
- Email: dev@ncs.com
- Company: PT. NCS Bandung

## License

© 2025 PT. NCS Bandung. All rights reserved.
