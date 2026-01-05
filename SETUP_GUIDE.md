# MyLegalAdvisor - Quick Setup Guide

## 🎯 Quick Start (5 Minutes)

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Setup Firebase

#### A. Create Firebase Project
1. Visit: https://console.firebase.google.com/
2. Click "Add Project" → Name it "MyLegalAdvisor"
3. Disable Google Analytics (optional)
4. Click "Create Project"

#### B. Enable Firebase Authentication
1. Go to **Build** → **Authentication**
2. Click "Get Started"
3. Enable **Email/Password** sign-in method

#### C. Setup Firestore Database
1. Go to **Build** → **Firestore Database**
2. Click "Create database"
3. Start in **Test mode**
4. Select closest location
5. Click "Enable"

#### D. Setup Firebase Storage
1. Go to **Build** → **Storage**
2. Click "Get started"
3. Start in **Test mode**
4. Click "Done"

#### E. Configure Web App
1. In Firebase Console, click the gear icon (⚙️) → **Project settings**
2. Scroll to "Your apps" section
3. Click **Web icon** (</>)
4. Register app: nickname = "MyLegalAdvisor Web"
5. **IMPORTANT:** Copy the firebaseConfig object

6. **Update web/index.html** (line ~31):
```javascript
const firebaseConfig = {
  apiKey: "PASTE_YOUR_API_KEY",
  authDomain: "YOUR_PROJECT_ID.firebaseapp.com",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_PROJECT_ID.appspot.com",
  messagingSenderId: "YOUR_SENDER_ID",
  appId: "YOUR_APP_ID"
};
```

7. **Update lib/main.dart** (line ~15):
```dart
options: const FirebaseOptions(
  apiKey: "PASTE_YOUR_API_KEY",
  authDomain: "YOUR_PROJECT_ID.firebaseapp.com",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_PROJECT_ID.appspot.com",
  messagingSenderId: "YOUR_SENDER_ID",
  appId: "YOUR_APP_ID",
),
```

### 3. Create Admin User

1. Go to Firebase Console → **Authentication** → **Users**
2. Click "Add user"
3. Email: `admin@mylegaladvisor.com`
4. Password: `Admin@123` (or your choice)
5. Click "Add user"
6. **Copy the UID** from the users list

7. Go to **Firestore Database** → **Data**
8. Click "Start collection" → Collection ID: `users`
9. Document ID: **Paste the UID you copied**
10. Add fields:
```
id: [UID you copied]
email: admin@mylegaladvisor.com
name: Admin
userType: admin
isActive: true
isSuspended: false
createdAt: [current timestamp]
```
11. Click "Save"

### 4. Run the App

#### Option 1: Run on Web (Recommended)
```bash
flutter run -d chrome
```

#### Option 2: Run on Windows
```bash
flutter run -d windows
```

#### Option 3: Run on Android
1. Connect Android device or start emulator
2. Enable Developer Mode on Windows:
   - Settings → Update & Security → For Developers
   - Turn ON "Developer Mode"
   - Restart computer
3. Run:
```bash
flutter run -d android
```

### 5. Test the App

#### Login as Admin:
- Email: `admin@mylegaladvisor.com`
- Password: [password you set]

#### Register as User:
1. Click "Register"
2. Select "User" type
3. Fill in details
4. Upload profile picture (optional)
5. Click "Register"

#### Register as Lawyer:
1. Click "Register"
2. Select "Lawyer" type
3. Fill in details including specialization
4. Upload profile picture (optional)
5. Click "Register"

---

## 🔧 Troubleshooting

### "No supported devices connected"
**Solution:** Run `flutter run -d chrome` or `flutter run -d windows`

### Firebase errors on web
**Solution:** Check that Firebase config is correctly copied to both `web/index.html` and `lib/main.dart`

### "Symlink support" error on Android
**Solution:** 
1. Open Windows Settings
2. Go to Update & Security → For Developers
3. Enable "Developer Mode"
4. Restart computer

### App crashes immediately
**Solution:** Make sure Firebase project is created and configuration is added correctly

---

## 📱 Testing Different User Flows

### As Admin:
1. Login → See all users
2. Click user → Suspend/Unsuspend
3. Navigate to messaging
4. Send broadcast message to lawyers

### As User:
1. Login → Browse lawyers
2. Click lawyer → Request appointment
3. Message lawyer
4. View notifications

### As Lawyer:
1. Login → See appointment requests
2. Accept/Reject appointments
3. Reply to user messages
4. View notifications

---

## 🚀 Next Steps

1. **Production Setup:**
   - Change Firestore rules from test mode to production
   - Setup Firebase Storage rules
   - Configure proper email service
   - Setup Google Meet API for online consultations

2. **Android Deployment:**
   - Create Android app in Firebase Console
   - Download `google-services.json`
   - Place in `android/app/`
   - Build APK: `flutter build apk --release`

3. **Web Deployment:**
   - Build: `flutter build web`
   - Deploy to Firebase Hosting or any static host
   - Update Firebase config with production domain

---

## 📝 Important Notes

- **Admin user MUST be created manually** in Firebase Console (no register option)
- Users and Lawyers register through the app
- Test mode Firebase rules are **NOT secure** - update before production
- Email service is placeholder - integrate SendGrid/Nodemailer for production
- Local notifications only work on mobile (Android/iOS)

---

## 📞 Support Resources

- Flutter Docs: https://docs.flutter.dev/
- Firebase Docs: https://firebase.google.com/docs
- Firebase Console: https://console.firebase.google.com/

---

**App is ready to use! 🎉**
