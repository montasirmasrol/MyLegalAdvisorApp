# 🚀 Quick Commands Reference

## Running the App

```bash
# Web (Chrome) - Recommended for testing
flutter run -d chrome

# Windows Desktop
flutter run -d windows

# Android (requires emulator/device)
flutter run -d android

# Check available devices
flutter devices
```

## Development

```bash
# Install dependencies
flutter pub get

# Clean build
flutter clean

# Check for updates
flutter pub outdated

# Upgrade packages
flutter pub upgrade

# Analyze code
flutter analyze

# Format code
flutter format .
```

## Building for Production

```bash
# Web
flutter build web
# Output: build/web/

# Android APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# Android App Bundle
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab

# Windows
flutter build windows --release
# Output: build/windows/runner/Release/
```

## Firebase Quick Links

- **Console**: https://console.firebase.google.com/
- **Authentication**: Project → Build → Authentication
- **Firestore**: Project → Build → Firestore Database
- **Storage**: Project → Build → Storage
- **Settings**: Project Settings (gear icon)

## Files to Update with Firebase Config

1. `web/index.html` - Line ~31 (Firebase config object)
2. `lib/main.dart` - Line ~15 (FirebaseOptions)

## Test Accounts

### Admin (Create manually in Firebase):
- Email: admin@mylegaladvisor.com
- Password: [Your choice]
- UserType: admin (in Firestore document)

### Test User (Register via app):
- Any email
- UserType: user

### Test Lawyer (Register via app):
- Any email
- UserType: lawyer
- Specialization: criminal/divorce/family/etc.

## Common Issues & Fixes

### "No supported devices"
```bash
flutter run -d chrome
```

### Firebase not configured
Update both `web/index.html` and `lib/main.dart` with your Firebase config

### Symlink error on Android
Enable Developer Mode in Windows Settings

### App won't start
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

## Hot Reload Keys (while app is running)

- `r` - Hot reload
- `R` - Hot restart  
- `h` - Help
- `c` - Clear console
- `q` - Quit

## Project Structure

```
lib/
├── main.dart              # Entry point
├── models/                # Data models
├── screens/               # UI screens
│   ├── auth/             # Login/Register
│   ├── home/             # Public pages
│   ├── user/             # User screens
│   ├── lawyer/           # Lawyer screens
│   ├── admin/            # Admin screens
│   └── chat/             # Messaging
├── services/             # Firebase & business logic
└── utils/                # Themes & utilities
```

## Ports

- **App**: http://localhost (auto-assigned)
- **DevTools**: http://localhost:9101
- **VM Service**: ws://localhost:56871

## Helpful VS Code Commands

- `Ctrl+Shift+P` → "Flutter: Hot Reload"
- `Ctrl+Shift+P` → "Flutter: Hot Restart"
- `Ctrl+Shift+P` → "Flutter: Open DevTools"

---

**Quick Start:** `flutter run -d chrome` → Configure Firebase → Done! 🎉
