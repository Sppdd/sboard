# AGENTS.md - Developer Guide for sboard

## Project Overview

**sboard** is a Flutter iOS/Android application that enables children to interact with an AI "mirror" for video self-modeling experiences. It uses Firebase for backend services (Auth, Firestore, Storage, Crashlytics) and integrates Gemini Live API for real-time AI interactions.

## Build & Development Commands

### Flutter Commands (run from `sboard/` directory)

```bash
# Install dependencies
flutter pub get

# Run the app (debug mode)
flutter run

# Run on specific device
flutter run -d <device_id>

# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release

# Build iOS (requires macOS)
flutter build ios --release

# Analyze code for errors
flutter analyze

# Run static analysis with fix suggestions
flutter analyze --fix

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Run tests matching a name pattern
flutter test --name "ClipCard"

# Run tests with verbose output
flutter test -v
```

### Firebase & Deployment

```bash
# Build web version
flutter build web

# Deploy to Firebase Hosting (from web/ directory)
firebase deploy
```

---

## Code Style Guidelines

### General Principles

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) style guide
- Use `flutter_lints` (see `analysis_options.yaml`)
- Keep lines under 100 characters when practical
- Use **2 spaces** for indentation (no tabs)

### Imports

```dart
// Dart core imports first
import 'dart:async';
import 'dart:io';

// External packages (alphabetical)
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Relative imports for local code
import '../models/clip.dart';
import '../services/auth_service.dart';
import '../theme.dart';
```

- Use `package:` imports for external packages
- Use relative imports (`../`) for local files in the same project
- Prefer relative imports over package imports for internal code

### Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| Classes | PascalCase | `class ClipCard {}` |
| Enums | PascalCase | `enum SessionState {}` |
| Constants | camelCase | `const defaultDuration = Duration.zero` |
| Variables | camelCase | `final clip = Clip(...)` |
| Private members | _camelCase | `final _auth = FirebaseAuth.instance` |
| Files | snake_case | `clip_card.dart` |
| Widgets | PascalCase (ends with Widget) | `class ClipCard extends StatelessWidget` |
| StatelessWidget | Noun describing UI | `ClipCard`, `FilterPills` |
| StatefulWidget | Noun describing UI | `AiMirrorScreen` |

### Types & Type Safety

- Always use explicit types for public APIs
- Use `var` for local variables when type is obvious from right-hand side
- Prefer `final` over `var` when value doesn't change
- Use `late` sparingly - only when initialization must be deferred
- Enable strict null safety (Dart default)

```dart
// Good
final String title = 'Hello';
final clip = Clip(...);  // Type obvious from RHS
final List<Clip> clips = [];

// Avoid
var title = 'Hello';  // Not obvious it's a String
dynamic value;        // Avoid dynamic
```

### Widgets

- Use `const` constructors wherever possible
- Extract widgets larger than ~50 lines into separate files
- Order widget members: `const` props, `final` props, lifecycle, build
- Use trailing commas for readability

```dart
class ClipCard extends StatelessWidget {
  final Clip clip;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const ClipCard({
    super.key,
    required this.clip,
    required this.onTap,
    required this.onFavorite,
  });

  String _formatDuration(Duration d) {
    // Private methods before build()
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          // Widget code
        ],
      ),
    );
  }
}
```

### State Management

- Use simple state for local widget state (`setState`)
- Services are singletons (initialized once in `main.dart`)
- Avoid excessive state management - Flutter's built-in tools are sufficient

```dart
// Service singleton pattern
class AuthService {
  AuthService._();
  static final instance = AuthService._();
  
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? get currentUser => _auth.currentUser;
}
```

### Error Handling

- Use try/catch for async operations
- Show user-friendly error messages via SnackBar
- Log errors to Crashlytics for production debugging

```dart
try {
  await _clipService.createClip(clip);
} catch (e) {
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to save clip: $e')),
    );
  }
}
```

### Firestore Models

```dart
class Clip {
  final String id;
  // ... fields

  factory Clip.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Clip(
      id: doc.id,
      // ... map fields with null safety
    );
  }

  Map<String, dynamic> toFirestore() => {
    'sessionId': sessionId,
    // ...
  };

  Clip copyWith({bool? isFavorite, /* ... */}) {
    return Clip(
      id: id,
      // ... use ?? for optional params
    );
  }
}
```

### UI/Styling

- Use `SBoardTheme` for consistent theming (defined in `lib/theme.dart`)
- Use `GoogleFonts.splineSans()` for text styling (project convention)
- Prefer `const` for colors and dimensions
- Use `withValues(alpha: x)` instead of `withOpacity(x)` (newer API)

```dart
// Good
Container(
  color: SBoardTheme.primaryLight.withValues(alpha: 0.08),
)

// Avoid (deprecated)
Container(
  color: SBoardTheme.primaryLight.withOpacity(0.08),
)
```

### Async/Await

- Always await async functions in async contexts
- Use `mounted` check before calling setState after await

```dart
Future<void> _loadData() async {
  final data = await _service.fetchData();
  if (mounted) {
    setState(() => _data = data);
  }
}
```

### Comments

- **DO NOT add comments** unless explicitly required
- Code should be self-documenting
- Use descriptive variable/method names instead of comments

---

## Project Structure

```
sboard/
├── lib/
│   ├── main.dart              # App entry point
│   ├── app.dart                # MaterialApp configuration
│   ├── theme.dart              # Theme definitions
│   ├── firebase_options.dart   # Firebase config
│   ├── models/                 # Data models (Clip, Session, Mission, ChildProfile)
│   ├── screens/                # Full-page widgets (Screen suffix)
│   ├── services/               # Business logic (singleton services)
│   └── widgets/                # Reusable UI components
├── test/
│   └── widget_test.dart
├── analysis_options.yaml       # Lint configuration
└── pubspec.yaml                # Dependencies
```

---

## Testing Guidelines

- Tests go in `test/` directory
- Follow naming: `widget_name_test.dart`
- Use `flutter_test` package
- Test widget build and basic interactions
- Mock Firebase dependencies for unit tests

---

## Common Pitfalls

1. ** forgetting `super.key` in widget constructors** - required for `super` parameter
2. **using `withOpacity` instead of `withValues(alpha:)`** - newer Flutter prefers `withValues`
3. **not checking `mounted` after async calls** - causes "setState called after dispose" errors
4. **using `dynamic` type** - avoid, use explicit types
5. **not using `const` where possible** - hurts performance

---

## Running Analysis

Before committing or submitting PRs:

```bash
cd sboard
flutter analyze
```

Address all warnings and errors. The project uses strict linting from `flutter_lints`.
