# User Creation App

A Flutter application for managing user profiles with support for multiple addresses, profile photos, and localization. Built with Clean Architecture, BLoC pattern, and Firebase integration.

## Features

- ✅ Create, read, update, and delete users
- ✅ Multiple addresses per user
- ✅ Profile photo upload to Firebase Storage
- ✅ Local database persistence (Drift/SQLite)
- ✅ Dark/Light theme support with persistence
- ✅ Multi-language support (English/Spanish) with persistence
- ✅ Clean Architecture with separation of concerns
- ✅ Comprehensive test coverage (unit and widget tests)

## Architecture

The project follows **Clean Architecture** principles with three main layers:

- **Presentation Layer**: BLoC/Cubit state management, UI screens and widgets
- **Domain Layer**: Business logic, entities, use cases, and repository interfaces
- **Data Layer**: Repository implementations, data sources (local database, Firebase Storage), and models

### State Management

Each screen has its own independent Cubit:
- `HomeCubit` - Manages user list and deletion
- `CreateUserCubit` - Handles user creation flow
- `UserDetailCubit` - Manages user detail view and updates
- `UserFormCubit` - Manages form state for user creation
- `SettingsCubit` - Handles theme and locale settings

## Prerequisites

- Flutter SDK (>=3.9.2)
- Dart SDK (>=3.9.2)
- Firebase project with Storage enabled
- Android Studio / Xcode (for mobile development)
- Git

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd usercreation_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Configuration

The project uses Firebase Storage for profile photo uploads. Firebase is already configured, but if you need to set up a new project:

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Firebase Storage
3. Download configuration files:
   - Android: `google-services.json` → `android/app/`
   - iOS: `GoogleService-Info.plist` → `ios/Runner/`
   - macOS: `GoogleService-Info.plist` → `macos/Runner/`
4. Run FlutterFire CLI to regenerate `firebase_options.dart`:
   ```bash
   flutterfire configure
   ```

### 4. Generate Code Artifacts

The project uses code generation for:
- **Drift database** (local SQLite database)
- **Mockito mocks** (for testing)

Generate all artifacts:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Or use watch mode for continuous generation during development:

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

**Note**: Run this command whenever you:
- Modify database schema (`lib/data/data_sources/local/database.dart`)
- Add new `@GenerateMocks` annotations in test files
- Change any code that requires code generation

### 5. Run the Application

#### Android

```bash
flutter run
```

Or specify a device:

```bash
flutter devices  # List available devices
flutter run -d <device-id>
```

#### iOS

```bash
flutter run
```

**Note**: iOS requires a Mac and Xcode installed.

#### Web

```bash
flutter run -d chrome
```

## Running Tests

### Run All Tests

```bash
flutter test
```

### Run Specific Test Suites

```bash
# Unit tests for cubits
flutter test test/cubit/

# Unit tests for use cases
flutter test test/use_cases/

# Specific test file
flutter test test/cubit/home_cubit_test.dart
```

### Run Tests with Coverage

```bash
flutter test --coverage
```

View coverage report:

```bash
# Install lcov if not already installed
# macOS: brew install lcov
# Linux: sudo apt-get install lcov

genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html  # macOS
# or
xdg-open coverage/html/index.html  # Linux
```

### Test Structure

```
test/
├── cubit/              # Unit tests for BLoC/Cubit
│   ├── home_cubit_test.dart
│   ├── create_user_cubit_test.dart
│   ├── user_detail_cubit_test.dart
│   ├── user_form_cubit_test.dart
│   └── settings_cubit_test.dart
├── use_cases/          # Unit tests for use cases
│   ├── create_user_test.dart
│   ├── get_users_test.dart
│   ├── update_user_test.dart
│   ├── delete_user_test.dart
│   └── upload_profile_photo_test.dart
├── widgets/            # Widget tests
│   ├── home_screen_test.dart
│   ├── create_user_screen_test.dart
│   └── user_list_item_test.dart
└── widget_test_helpers.dart  # Test utilities
```

## Building Artifacts

### Generate Mock Classes

After adding `@GenerateMocks` annotations in test files:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Mock files are generated in the same directory as the test file (e.g., `test/cubit/home_cubit_test.mocks.dart`).

### Generate Database Code

The Drift database code is automatically generated when you run `build_runner`. The generated file is located at:
- `lib/data/data_sources/local/database.g.dart`

If you modify the database schema, regenerate:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Project Structure

```
lib/
├── core/                    # Core functionality
│   ├── data/               # Static data (countries, etc.)
│   ├── l10n/               # Localization
│   ├── router/             # Navigation/routing
│   └── theme/              # App themes
├── data/                   # Data layer
│   ├── data_sources/       # Local DB, Firebase Storage
│   ├── models/             # Data models
│   └── repository_impl/    # Repository implementations
├── domain/                 # Domain layer
│   ├── entity/             # Business entities
│   ├── repository/         # Repository interfaces
│   └── uses_cases/         # Business use cases
└── presentation/           # Presentation layer
    ├── cubit/              # State management
    └── view/               # UI screens and widgets
        ├── screens/
        └── widgets/
```

## Key Dependencies

### Production
- **flutter_bloc**: State management
- **go_router**: Navigation
- **drift**: Type-safe SQLite database
- **firebase_storage**: Profile photo storage
- **shared_preferences**: Settings persistence
- **image_picker**: Photo selection

### Development
- **bloc_test**: Testing BLoC/Cubit
- **mockito**: Mocking for tests
- **build_runner**: Code generation
- **drift_dev**: Drift code generation

## Development Workflow

1. **Make code changes**
2. **If you modified database or added mocks**, run:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```
3. **Run tests** to verify changes:
   ```bash
   flutter test
   ```
4. **Check for linting issues**:
   ```bash
   flutter analyze
   ```
5. **Run the app**:
   ```bash
   flutter run
   ```

## Troubleshooting

### Build Runner Issues

If you encounter conflicts during code generation:

```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Firebase Issues

- Ensure `google-services.json` (Android) and `GoogleService-Info.plist` (iOS/macOS) are in the correct locations
- Verify Firebase Storage is enabled in Firebase Console
- Check that `firebase_options.dart` is up to date

### Test Failures

- Ensure all mock classes are generated: `flutter pub run build_runner build`
- Clear test cache: `flutter test --reporter expanded`
- Check that SharedPreferences mocks are properly initialized in tests

## Contributing

1. Create a feature branch
2. Make your changes
3. Add/update tests
4. Run `flutter test` and `flutter analyze`
5. Generate artifacts if needed
6. Submit a pull request

## License

[Your License Here]
