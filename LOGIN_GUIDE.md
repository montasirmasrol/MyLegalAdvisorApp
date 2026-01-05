# 🎯 MyLegalAdvisor - Login & Admin Setup Guide

## ✅ FIXED: Login and Registration Buttons Now Visible!

### What's Now Available:

#### 🔵 On Home Screen (Public Page):
- **Login Button** - Visible in top-right corner of app bar
- **Register Button** - Also visible in top-right corner
- **Large Login/Register Buttons** - Prominent buttons in the hero section (blue header area)

#### 🔴 Logout Functionality:
- **User Screen** - Logout button in app bar
- **Lawyer Screen** - Logout button in app bar  
- **Admin Screen** - Logout button in app bar
- **Home Screen** - Logout replaces Login/Register when logged in

---

## 👥 How Users Can Login/Register

### For Regular Users and Lawyers:

1. **Open the app** - You'll see the home screen with FAQ and Contact Us
2. **Click "Register"** button (in app bar or hero section)
3. **Fill in your details:**
   - Name
   - Email
   - Password
   - Phone
   - Select User Type: **User** or **Lawyer**
   - If Lawyer, add specialization (e.g., "Criminal", "Divorce", "Family Law")
   - Upload profile picture (optional)
4. **Click Register**
5. You're now logged in!

### To Login After Registration:

1. Click **"Login"** button
2. Enter your **email** and **password**
3. Click **"Login"**
4. You'll be redirected to your dashboard

---

## 👨‍💼 How to Create an Admin User

**IMPORTANT:** Admin users CANNOT register through the app. They must be created manually in Firebase.

### Method 1: Firebase Console (Recommended - 5 minutes)

#### Step 1: Create Authentication User
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to **Authentication** → **Users** tab
4. Click **"Add user"**
5. Enter:
   - Email: `admin@mylegaladvisor.com`
   - Password: `Admin@123` (or your secure password)
6. Click **"Add user"**
7. **COPY THE UID** (you'll need this in next step)

#### Step 2: Create Firestore Document
1. Go to **Firestore Database** → **Data** tab
2. If the `users` collection doesn't exist:
   - Click **"Start collection"**
   - Collection ID: `users`
   - Click Next
3. Otherwise, click on `users` collection
4. Click **"Add document"**
5. **Document ID:** Paste the UID you copied from Step 1
6. Add these fields:

```
id: [Paste the UID here]
email: admin@mylegaladvisor.com
name: Admin
userType: admin
phone: +1234567890
isActive: true
isSuspended: false
createdAt: [Click "Add field" → type "timestamp" → select current time]
```

7. Click **"Save"**

#### Step 3: Test Admin Login
1. Go to your app
2. Click **"Login"**
3. Email: `admin@mylegaladvisor.com`
4. Password: `Admin@123` (or what you set)
5. You should see the Admin Dashboard!

---

### Method 2: Using Code (Advanced)

Create a temporary file `create_admin.dart` in your project:

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> createAdmin() async {
  try {
    // Create authentication user
    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: 'admin@mylegaladvisor.com',
      password: 'Admin@123',
    );
    
    // Create Firestore document
    await FirebaseFirestore.instance
        .collection('users')
        .doc(credential.user!.uid)
        .set({
      'id': credential.user!.uid,
      'email': 'admin@mylegaladvisor.com',
      'name': 'Admin',
      'userType': 'admin',
      'phone': '+1234567890',
      'isActive': true,
      'isSuspended': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
    
    print('✅ Admin user created successfully!');
    print('UID: ${credential.user!.uid}');
  } catch (e) {
    print('❌ Error: $e');
  }
}
```

Run it once, then delete the file.

---

## 🔐 User Types and Access

### 👤 User (Regular)
- Browse lawyers
- Request appointments
- Chat with lawyers
- View notifications
- **Register via app** ✅

### ⚖️ Lawyer
- Accept/reject appointments
- Chat with clients
- Manage schedule
- **Register via app** ✅

### 👨‍💼 Admin
- View all users and lawyers
- Suspend/unsuspend accounts
- Delete users
- Send broadcast messages
- **Must be created manually** ⚠️

---

## 🎯 Quick Test Flow

### Test Everything Works:

1. **Create Admin** (using Method 1 above)
2. **Register as User:**
   - Click Register
   - Choose "User" type
   - Fill details
   - Register
3. **Register as Lawyer:**
   - Logout
   - Click Register
   - Choose "Lawyer" type
   - Add specialization: "Criminal"
   - Register
4. **Test Admin:**
   - Logout
   - Login as admin
   - View Users Management
   - You should see your test users!

---

## 🔧 Troubleshooting

### "Can't see Login/Register buttons"
**Solution:** The app is now updated! Run `r` (hot reload) or restart the app. You should see buttons in two places:
1. Top-right corner of app bar
2. Large buttons in the blue header section

### "Admin login not working"
**Solution:** 
1. Make sure you created the admin in **both** Authentication AND Firestore
2. The `userType` field must be exactly `"admin"` (lowercase)
3. The document ID in Firestore must match the UID from Authentication

### "After logout, can't login again"
**Solution:** Click the Login button in the top-right corner or the blue header section

---

## 📱 Current App Features

✅ User registration and login  
✅ Lawyer registration and login  
✅ Admin manual creation  
✅ Logout functionality  
✅ Browse lawyers (public)  
✅ FAQ section (public)  
✅ Contact form (public)  
✅ Real-time chat  
✅ Appointment booking  
✅ Notifications  
✅ Profile management  

---

## 🎉 You're All Set!

**Login buttons are now visible on the home screen!**

- Regular users and lawyers can register through the app
- Admin users must be created manually in Firebase Console
- Everyone can logout using the logout button in the app bar

For more details, see the full **README.md** file.

---

**Updated:** December 17, 2025  
**Status:** ✅ All login/logout functionality working!
