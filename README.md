# MyLegalAdvisor - Flutter App

A comprehensive legal advisor application built with Flutter and Firebase, connecting users with lawyers for consultations, appointments, and legal advice.

## Features

### User Types
- **Admin**: Manage users and lawyers, send broadcast messages, suspend/unsuspend accounts, delete users
- **User**: Browse lawyers, request appointments, message lawyers, view notifications
- **Lawyer**: Manage appointments, message users, update profile, accept/reject appointment requests

### Key Features
- 🔐 Firebase Authentication (Email/Password)
- 💬 Real-time messaging with file sharing (Images, PDFs, Videos)
- 📅 Appointment system (Online via Google Meet / Offline)
- 📧 Email notifications for appointments
- 🔔 In-app notifications
- 👤 User profiles with image upload
- 📋 FAQ section
- 📝 Contact Us form
- 🎨 Modern Material Design 3 UI

## Prerequisites

Before you begin, ensure you have:
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Firebase account
- Android Studio / Xcode for building mobile apps

## Firebase Setup

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `MyLegalAdvisor`
4. Follow the setup wizard
5. Enable Google Analytics (optional)

### 2. Add Android App to Firebase

1. In Firebase Console, click the Android icon
2. Register app with package name: `com.example.my_legal_advisor`
   - You can change this in `android/app/build.gradle` (applicationId)
3. Download `google-services.json`
4. Place it in `android/app/` directory

### 3. Add iOS App to Firebase (if developing for iOS)

1. In Firebase Console, click the iOS icon
2. Register app with bundle ID
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory

### 4. Enable Firebase Services

#### Authentication
1. Go to **Authentication** > **Sign-in method**
2. Enable **Email/Password** provider
3. Save

#### Firestore Database
1. Go to **Firestore Database**
2. Click "Create database"
3. Start in **test mode** (for development)
4. Choose a location (closest to your users)
5. Click "Enable"

**Important**: Update Firestore security rules for production:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Lawyers collection
    match /lawyers/{lawyerId} {
      allow read: if true; // Public read for lawyer listings
      allow write: if request.auth != null && request.auth.uid == lawyerId;
    }
    
    // Messages collection
    match /messages/{messageId} {
      allow read, write: if request.auth != null && 
        (resource.data.senderId == request.auth.uid || 
         resource.data.receiverId == request.auth.uid);
    }
    
    // Appointments collection
    match /appointments/{appointmentId} {
      allow read, write: if request.auth != null && 
        (resource.data.userId == request.auth.uid || 
         resource.data.lawyerId == request.auth.uid);
    }
    
    // Notifications collection
    match /notifications/{notificationId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Contact messages (admin only)
    match /contact_messages/{messageId} {
      allow read: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.userType == 'admin';
      allow create: if true; // Anyone can create contact messages
    }
  }
}
```

#### Firebase Storage
1. Go to **Storage**
2. Click "Get started"
3. Start in **test mode** (for development)
4. Choose a location
5. Click "Done"

**Update Storage security rules for production**:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /profile_images/{userId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    match /messages/{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 5. Install Firebase CLI (Optional - for Firebase Functions)

If you want to set up email sending via Firebase Functions:

```bash
npm install -g firebase-tools
firebase login
firebase init functions
```

## Project Setup

### 1. Clone/Download the Project

```bash
cd MyLegalAdvisorApp
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

#### Android Configuration

1. Ensure `google-services.json` is in `android/app/`
2. Open `android/build.gradle` and add:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```
3. Open `android/app/build.gradle` and add at the bottom:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

#### iOS Configuration (if developing for iOS)

1. Ensure `GoogleService-Info.plist` is in `ios/Runner/`
2. Open `ios/Podfile` and ensure platform is iOS 12.0 or higher
3. Run:
   ```bash
   cd ios
   pod install
   cd ..
   ```

### 4. Create Admin User

Admin users must be created manually in Firestore. You can do this via Firebase Console or create a script:

1. Go to Firebase Console > Firestore Database
2. Create a document in `users` collection with:
   ```json
   {
     "id": "admin_user_id",
     "email": "admin@example.com",
     "name": "Admin User",
     "phone": "+1234567890",
     "userType": "admin",
     "isSuspended": false,
     "createdAt": "2024-01-01T00:00:00Z"
   }
   ```
3. Create the same user in Firebase Authentication with the same email

**Or use this Flutter code snippet** (run once):

```dart
// Create this as a one-time script
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> createAdminUser() async {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  
  // Create auth user
  final userCredential = await auth.createUserWithEmailAndPassword(
    email: 'admin@mylegaladvisor.com',
    password: 'AdminPassword123!',
  );
  
  // Create user document
  await firestore.collection('users').doc(userCredential.user!.uid).set({
    'id': userCredential.user!.uid,
    'email': 'admin@mylegaladvisor.com',
    'name': 'Admin',
    'phone': '+1234567890',
    'userType': 'admin',
    'isSuspended': false,
    'createdAt': DateTime.now().toIso8601String(),
  });
}
```

## Email Configuration

The app includes email service for appointment notifications. You need to configure email sending:

### Option 1: Firebase Cloud Functions (Recommended)

1. Set up Firebase Functions:
   ```bash
   firebase init functions
   ```

2. Install nodemailer in functions:
   ```bash
   cd functions
   npm install nodemailer
   ```

3. Create email function in `functions/index.js`:
   ```javascript
   const functions = require('firebase-functions');
   const admin = require('firebase-admin');
   const nodemailer = require('nodemailer');
   
   admin.initializeApp();
   
   const transporter = nodemailer.createTransport({
     service: 'gmail',
     auth: {
       user: 'your-email@gmail.com',
       pass: 'your-app-password'
     }
   });
   
   exports.sendAppointmentEmail = functions.firestore
     .document('appointments/{appointmentId}')
     .onUpdate(async (change, context) => {
       // Email sending logic here
     });
   ```

### Option 2: Use Third-party Service

Update `lib/services/email_service.dart` to use:
- SendGrid
- Mailgun
- AWS SES
- Or any other email service

## Google Meet Integration

For online appointments, the app generates Google Meet links. In production, you should:

1. Use Google Calendar API to create actual meetings
2. Or use Google Meet API to generate proper meeting links
3. Update `appointment_service.dart` to use the API

## Running the App

### Android

```bash
flutter run
```

Or use Android Studio:
1. Open the project
2. Select a device/emulator
3. Click Run

### iOS

```bash
flutter run
```

Or use Xcode:
1. Open `ios/Runner.xcworkspace`
2. Select a device/simulator
3. Click Run

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── user_model.dart
│   ├── lawyer_model.dart
│   ├── message_model.dart
│   ├── appointment_model.dart
│   └── notification_model.dart
├── services/                 # Business logic
│   ├── auth_service.dart
│   ├── message_service.dart
│   ├── appointment_service.dart
│   ├── notification_service.dart
│   ├── admin_service.dart
│   ├── lawyer_service.dart
│   └── email_service.dart
├── screens/                  # UI screens
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   ├── home_screen.dart
│   │   ├── lawyer_detail_screen.dart
│   │   ├── faq_screen.dart
│   │   └── contact_us_screen.dart
│   ├── user/
│   │   ├── user_home_screen.dart
│   │   ├── request_appointment_screen.dart
│   │   └── appointments_screen.dart
│   ├── lawyer/
│   │   ├── lawyer_home_screen.dart
│   │   └── lawyer_appointments_screen.dart
│   ├── admin/
│   │   ├── admin_home_screen.dart
│   │   ├── users_management_screen.dart
│   │   └── admin_messaging_screen.dart
│   ├── chat/
│   │   ├── chat_list_screen.dart
│   │   └── chat_screen.dart
│   ├── profile/
│   │   ├── profile_screen.dart
│   │   └── edit_profile_screen.dart
│   └── notifications/
│       └── notifications_screen.dart
└── utils/
    └── app_theme.dart        # App theme configuration
```

## Important Notes

1. **Security Rules**: Always update Firestore and Storage security rules before production deployment
2. **Admin Creation**: Admin users must be created manually (not through registration)
3. **Email Service**: Configure email service for appointment notifications
4. **Google Meet**: Implement proper Google Meet API integration for production
5. **Testing**: Test all features thoroughly before production deployment

## Dependencies

Key dependencies used:
- `firebase_core`: Firebase initialization
- `firebase_auth`: Authentication
- `cloud_firestore`: Database
- `firebase_storage`: File storage
- `provider`: State management
- `image_picker`: Image selection
- `file_picker`: File selection
- `cached_network_image`: Image caching
- `video_player`: Video playback
- `syncfusion_flutter_pdfviewer`: PDF viewing
- `mailer`: Email sending
- `flutter_local_notifications`: Local notifications

## Troubleshooting

### Firebase not initialized
- Ensure `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in the correct location
- Run `flutter clean` and `flutter pub get`

### Build errors
- Check Flutter version: `flutter --version` (should be 3.0.0+)
- Update dependencies: `flutter pub upgrade`

### Authentication issues
- Verify Email/Password is enabled in Firebase Console
- Check Firestore security rules

### File upload issues
- Verify Storage rules allow uploads
- Check file size limits

## License

This project is created for educational purposes.

## Support

For issues or questions, please check:
- Flutter documentation: https://flutter.dev/docs
- Firebase documentation: https://firebase.google.com/docs

---

**Note**: This is a complete implementation. Make sure to:
1. Set up Firebase project and add configuration files
2. Update security rules for production
3. Configure email service
4. Test all features before deployment
5. Create admin user manually

Good luck with your app! 🚀

