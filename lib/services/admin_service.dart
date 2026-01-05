import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/lawyer_model.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .where('userType', isEqualTo: 'user')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList());
  }

  Stream<List<LawyerModel>> getAllLawyers() {
    return _firestore
        .collection('lawyers')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LawyerModel.fromMap(doc.data()))
            .toList());
  }

  Future<String?> suspendUser(String userId) async {
    try {
      // Update in users collection
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        await _firestore.collection('users').doc(userId).update({'isSuspended': true});
      }
      
      // Update in lawyers collection if exists
      final lawyerDoc = await _firestore.collection('lawyers').doc(userId).get();
      if (lawyerDoc.exists) {
        await _firestore.collection('lawyers').doc(userId).update({'isSuspended': true});
      }
      
      return null;
    } catch (e) {
      return 'Error suspending user: $e';
    }
  }

  Future<String?> unsuspendUser(String userId) async {
    try {
      // Update in users collection
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        await _firestore.collection('users').doc(userId).update({'isSuspended': false});
      }
      
      // Update in lawyers collection if exists
      final lawyerDoc = await _firestore.collection('lawyers').doc(userId).get();
      if (lawyerDoc.exists) {
        await _firestore.collection('lawyers').doc(userId).update({'isSuspended': false});
      }
      
      return null;
    } catch (e) {
      return 'Error unsuspending user: $e';
    }
  }

  Future<String?> deleteUser(String userId) async {
    try {
      // Delete from Firestore
      await _firestore.collection('users').doc(userId).delete();
      await _firestore.collection('lawyers').doc(userId).delete();
      
      // Delete related data (messages, appointments, notifications)
      final messages = await _firestore.collection('messages')
          .where('senderId', isEqualTo: userId)
          .get();
      for (var doc in messages.docs) {
        await doc.reference.delete();
      }
      
      final receivedMessages = await _firestore.collection('messages')
          .where('receiverId', isEqualTo: userId)
          .get();
      for (var doc in receivedMessages.docs) {
        await doc.reference.delete();
      }
      
      final appointments = await _firestore.collection('appointments')
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in appointments.docs) {
        await doc.reference.delete();
      }
      
      final lawyerAppointments = await _firestore.collection('appointments')
          .where('lawyerId', isEqualTo: userId)
          .get();
      for (var doc in lawyerAppointments.docs) {
        await doc.reference.delete();
      }
      
      final notifications = await _firestore.collection('notifications')
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in notifications.docs) {
        await doc.reference.delete();
      }
      
      // Note: Firebase Auth user deletion requires admin SDK or Firebase Functions
      // For now, we just delete Firestore data. User can't login because Firestore data is gone.
      print('✅ User deleted from Firestore. Firebase Auth account still exists.');
      
      return null;
    } catch (e) {
      return 'Error deleting user: $e';
    }
  }
}

