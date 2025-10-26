# NCS Warehouse Mobile Development Guide

## Setup Development Environment

### Prerequisites
- Flutter SDK 3.x atau lebih tinggi
- Dart SDK
- iOS Simulator / Android Emulator
- VS Code atau Android Studio

### Installation Steps

1. **Clone Repository**
   ```bash
   git clone <repository-url>
   cd ncs_warehouse_mobile
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup API Configuration**
   Edit file `lib/core/constants/app_constants.dart`:
   ```dart
   static const String baseUrl = 'http://your-backend-url/api';
   ```

4. **Run Application**
   ```bash
   # For development
   flutter run
   
   # For release build
   flutter build apk
   flutter build ios
   ```

## Project Architecture

### Folder Structure
```
lib/
├── core/                   # Core functionalities
│   ├── constants/         # App constants
│   ├── errors/           # Error handling
│   ├── network/          # HTTP client setup
│   ├── storage/          # Local storage
│   ├── theme/            # App theming
│   └── utils/            # Utilities & routing
├── features/             # Feature modules
│   ├── auth/            # Authentication
│   └── splash/          # Splash screen
├── shared/              # Shared components
│   ├── widgets/        # Reusable widgets
│   └── utils/          # Shared utilities
└── main.dart           # App entry point
```

### State Management
Menggunakan **Provider** pattern:
- `AuthProvider` - Manages authentication state
- `ChangeNotifier` - For reactive UI updates
- `Consumer` widgets - For listening to state changes

### Network Layer
- **Dio** untuk HTTP client
- Automatic token management
- Request/Response interceptors
- Error handling

### Storage Layer
- **SharedPreferences** untuk data persistence
- Token storage
- User data caching
- App settings

## Development Workflow

### 1. Feature Development
```bash
# Create new feature structure
mkdir -p lib/features/new_feature/{data,presentation}

# Add models, services, screens
touch lib/features/new_feature/data/new_model.dart
touch lib/features/new_feature/data/new_service.dart
touch lib/features/new_feature/presentation/new_screen.dart
touch lib/features/new_feature/presentation/new_provider.dart
```

### 2. Adding New API Endpoints
```dart
// In service class
Future<Either<Failure, Model>> getData() async {
  try {
    final response = await _apiClient.get('/endpoint');
    if (response.statusCode == 200) {
      final model = Model.fromJson(response.data['data']);
      return Right(model);
    }
    return Left(ServerFailure(message: 'Failed to fetch data'));
  } on NetworkException catch (e) {
    return Left(NetworkFailure(message: e.message));
  }
}
```

### 3. Creating New Screens
```dart
class NewScreen extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('New Screen')),
      body: Consumer<NewProvider>(
        builder: (context, provider, child) {
          // Build UI based on provider state
        },
      ),
    );
  }
}
```

### 4. Adding Navigation
```dart
// In app_router.dart
GoRoute(
  path: '/new-screen',
  name: 'new-screen',
  builder: (context, state) => const NewScreen(),
),

// Navigate to screen
context.go('/new-screen');
```

## Code Standards

### 1. File Naming
- `snake_case` untuk file dan folder
- `PascalCase` untuk class names
- `camelCase` untuk variables dan methods

### 2. Import Organization
```dart
// Flutter imports
import 'package:flutter/material.dart';

// Package imports
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';

// Local imports
import '../core/theme/app_theme.dart';
import '../shared/widgets/custom_button.dart';
```

### 3. Widget Structure
```dart
class MyWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const MyWidget({
    super.key,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Widget implementation
    );
  }
}
```

## Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Widget Tests
```dart
testWidgets('Should display login form', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.text('Email'), findsOneWidget);
  expect(find.text('Password'), findsOneWidget);
});
```

## Build & Deployment

### Android
```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

### iOS
```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release
```

## Troubleshooting

### Common Issues

1. **Dependencies conflict**
   ```bash
   flutter pub deps
   flutter pub outdated
   flutter pub upgrade
   ```

2. **Build issues**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

3. **iOS build issues**
   ```bash
   cd ios && pod install
   cd .. && flutter run
   ```

## API Documentation

### Authentication Endpoints
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/login` | User login |
| POST | `/auth/logout` | User logout |
| POST | `/auth/refresh` | Refresh token |
| GET | `/auth/me` | Get current user |

### Request/Response Examples

#### Login Request
```json
{
  "email": "supervisor@ncs.com",
  "password": "password123"
}
```

#### Login Response
```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "user": {
      "id": 1,
      "nama": "Supervisor NCS",
      "email": "supervisor@ncs.com",
      "role": "supervisor"
    },
    "token": "1|abc123...",
    "token_type": "Bearer"
  }
}
```

## Performance Optimization

### 1. Image Optimization
```dart
// Use cached network images
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
)
```

### 2. List Performance
```dart
// Use ListView.builder for large lists
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
)
```

### 3. State Management
```dart
// Use Consumer only where needed
Consumer<AuthProvider>(
  builder: (context, auth, child) {
    // Only rebuild this part when auth changes
    return Text(auth.user?.name ?? 'Guest');
  },
)
```

## Security Best Practices

1. **Token Storage**: Tokens disimpan di SharedPreferences (encrypted)
2. **API Security**: Semua request menggunakan HTTPS
3. **Input Validation**: Validasi di client dan server side
4. **Error Handling**: Jangan expose sensitive information

## Contributing

1. Fork repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## Support

Untuk pertanyaan atau dukungan teknis:
- Email: dev@ncs.com
- Team: NCS Development Team