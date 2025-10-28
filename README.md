# V Survey - Professional Survey Application

A comprehensive Flutter-based survey application with real-time data synchronization, location tracking, and user management.

## 📱 Features

- **User Authentication**: Secure login/logout with Firebase Authentication
- **Profile Management**: Complete user profile with photo upload
- **Survey Management**: View and complete assigned surveys
- **Real-time Updates**: Auto-refresh when database changes occur
- **Location Tracking**: Mandatory location capture for survey submissions
- **Persistent Login**: Stay logged in across app restarts
- **Image Upload**: Capture and upload photos for surveys
- **Offline Support**: Local data caching with SharedPreferences
- **Multi-platform**: Android, iOS, and Web support

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.0 or higher)
- Dart SDK (3.9.0 or higher)
- Firebase account with project setup
- Android Studio / Xcode (for mobile development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd survey_person-main
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Firebase:
   - Add `google-services.json` to `android/app/`
   - Add `GoogleService-Info.plist` to `ios/Runner/`
   - Update `lib/firebase_options.dart`

4. Run the app:
```bash
flutter run
```

## 🧪 Testing

Run all tests:
```bash
flutter test
```

Run specific test suites:
```bash
flutter test test/unit/        # Unit tests
flutter test test/widget/      # Widget tests
```

**Test Results:**
- ✅ Unit Tests: 12/12 passing
- ✅ Widget Tests: 17/17 passing
- ✅ Total: 29/29 passing (100%)

## 📦 Building for Release

### Using Build Script (Recommended)
```bash
./build_release.sh
```

### Manual Build Commands

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

## 🏗️ Project Structure

```
lib/
├── constants/       # App-wide constants (colors, etc.)
├── models/          # Data models
├── screens/         # UI screens
├── services/        # Business logic & API services
├── utils/           # Utility functions
├── widgets/         # Reusable widgets
└── main.dart        # App entry point
```

## 🔧 Configuration

### Firebase Setup
1. Create Firebase project
2. Enable Authentication (Email/Password)
3. Enable Firestore Database
4. Enable Storage
5. Configure security rules

### Environment Variables
Update `lib/app_config.dart` with your configuration.

## 📱 Supported Platforms

- ✅ Android (API 21+)
- ✅ iOS (iOS 12+)
- ✅ Web (Modern browsers)

## 🔐 Permissions

### Android
- Internet access
- Location (Fine & Coarse)
- Camera
- Storage (Read/Write)

### iOS
- Location When In Use
- Camera
- Photo Library

## 📄 Documentation

- [Distribution Checklist](DISTRIBUTION_CHECKLIST.md)
- [Firebase Setup Guide](FIREBASE_SETUP.md)
- [Firebase Structure](FIREBASE_STRUCTURE.md)

## 🐛 Known Issues

None at this time. Please report issues via GitHub Issues.

## 🔄 Version History

### Version 1.0.0 (Current)
- Initial release
- User authentication
- Survey management
- Real-time updates
- Location tracking
- Persistent login

## 👥 Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📞 Support

For support, email support@example.com or create an issue in the repository.

## 📝 License

This project is private and proprietary.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- All contributors and testers

---

**Built with ❤️ using Flutter**
