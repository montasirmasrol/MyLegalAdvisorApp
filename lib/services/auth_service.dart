import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../models/lawyer_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  UserModel? _currentUser;
  LawyerModel? _currentLawyer;
  User? _firebaseUser;

  UserModel? get currentUser => _currentUser;
  LawyerModel? get currentLawyer => _currentLawyer;
  User? get firebaseUser => _firebaseUser;
  bool get isAdmin => _currentUser?.userType == 'admin';
  bool get isLawyer => _currentUser?.userType == 'lawyer';
  bool get isRegularUser => _currentUser?.userType == 'user';

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _firebaseUser = user;
    if (user != null) {
      await loadUserData(user.uid);
    } else {
      _currentUser = null;
      _currentLawyer = null;
    }
    notifyListeners();
  }

  Future<void> loadUserData(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        _currentUser = UserModel.fromMap(userDoc.data()!);
        
        if (_currentUser!.userType == 'lawyer') {
          final lawyerDoc = await _firestore.collection('lawyers').doc(uid).get();
          if (lawyerDoc.exists) {
            _currentLawyer = LawyerModel.fromMap(lawyerDoc.data()!);
          }
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  Future<String?> registerUser({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String userType,
    String? specialization,
    File? profileImage,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String? imageUrl;
      if (profileImage != null) {
        imageUrl = await uploadProfileImage(profileImage, userCredential.user!.uid);
      }

      final userModel = UserModel(
        id: userCredential.user!.uid,
        email: email,
        name: name,
        phone: phone,
        profileImageUrl: imageUrl,
        userType: userType,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(userCredential.user!.uid).set(userModel.toMap());

      if (userType == 'lawyer' && specialization != null) {
        final lawyerModel = LawyerModel(
          id: userCredential.user!.uid,
          email: email,
          name: name,
          phone: phone,
          profileImageUrl: imageUrl,
          specialization: specialization,
          createdAt: DateTime.now(),
        );
        await _firestore.collection('lawyers').doc(userCredential.user!.uid).set(lawyerModel.toMap());
      }

      await loadUserData(userCredential.user!.uid);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await loadUserData(userCredential.user!.uid);
      
      // Check if user is suspended
      if (_currentUser?.isSuspended == true) {
        await logout();
        return 'Your account has been suspended. Please contact admin.';
      }

      // Update last login
      await _firestore.collection('users').doc(userCredential.user!.uid).update({
        'lastLogin': DateTime.now().toIso8601String(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    _currentLawyer = null;
    _firebaseUser = null;
    notifyListeners();
  }

  /// Create an admin account (use this once to create your admin)
  /// Call this from anywhere in your app temporarily to create admin
  Future<String?> createAdminAccount({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      // Create Firebase Auth account
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create admin user in Firestore
      final adminUser = UserModel(
        id: userCredential.user!.uid,
        email: email,
        name: name,
        phone: phone,
        userType: 'admin',
        isSuspended: false,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(userCredential.user!.uid).set(adminUser.toMap());

      print('✅ Admin account created successfully!');
      print('Email: $email');
      print('Password: $password');
      
      await loadUserData(userCredential.user!.uid);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Error creating admin: $e';
    }
  }

  Future<String?> uploadProfileImage(File image, String userId) async {
    try {
      final ref = _storage.ref().child('profile_images/$userId.jpg');
      await ref.putFile(image);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  Future<String?> updateProfile({
    String? name,
    String? phone,
    String? bio,
    File? profileImage,
  }) async {
    try {
      if (_firebaseUser == null) return 'Not authenticated';

      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;

      if (profileImage != null) {
        final imageUrl = await uploadProfileImage(profileImage, _firebaseUser!.uid);
        if (imageUrl != null) {
          updates['profileImageUrl'] = imageUrl;
        }
      }

      await _firestore.collection('users').doc(_firebaseUser!.uid).update(updates);

      if (isLawyer && bio != null) {
        await _firestore.collection('lawyers').doc(_firebaseUser!.uid).update({'bio': bio});
      }

      await loadUserData(_firebaseUser!.uid);
      return null;
    } catch (e) {
      return 'Error updating profile: $e';
    }
  }
}

