import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/appointment_model.dart';
import 'notification_service.dart';
import 'email_service.dart';

class AppointmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Future<String?> requestAppointment({
    required String userId,
    required String lawyerId,
    required String type,
    required DateTime requestedDate,
    String? location,
    String? notes,
  }) async {
    try {
      final appointment = AppointmentModel(
        id: _uuid.v4(),
        userId: userId,
        lawyerId: lawyerId,
        type: type,
        requestedDate: requestedDate,
        location: location,
        status: 'pending',
        notes: notes,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('appointments').doc(appointment.id).set(appointment.toMap());

      // Create notification for lawyer
      await NotificationService.createNotification(
        userId: lawyerId,
        title: 'New Appointment Request',
        body: 'You have a new $type appointment request',
        type: 'appointment_request',
        relatedId: appointment.id,
      );

      return null;
    } catch (e) {
      return 'Error requesting appointment: $e';
    }
  }

  Future<String?> acceptAppointment(String appointmentId, DateTime scheduledDate) async {
    try {
      final appointmentDoc = await _firestore.collection('appointments').doc(appointmentId).get();
      if (!appointmentDoc.exists) return 'Appointment not found';

      final appointment = AppointmentModel.fromMap(appointmentDoc.data()!);
      
      String? googleMeetLink;
      if (appointment.type == 'online') {
        googleMeetLink = 'https://meet.google.com/${_generateMeetCode()}';
      }

      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': 'accepted',
        'scheduledDate': scheduledDate.toIso8601String(),
        'googleMeetLink': googleMeetLink,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Get user and lawyer details for email
      final userDoc = await _firestore.collection('users').doc(appointment.userId).get();
      final lawyerDoc = await _firestore.collection('users').doc(appointment.lawyerId).get();
      
      final userName = userDoc.data()?['name'] ?? 'User';
      final lawyerName = lawyerDoc.data()?['name'] ?? 'Lawyer';
      final userEmail = userDoc.data()?['email'] ?? '';

      // Send email notification
      if (appointment.type == 'online') {
        await EmailService.sendOnlineAppointmentEmail(
          userEmail: userEmail,
          userName: userName,
          lawyerName: lawyerName,
          scheduledDate: scheduledDate,
          googleMeetLink: googleMeetLink!,
        );
      } else {
        await EmailService.sendOfflineAppointmentEmail(
          userEmail: userEmail,
          userName: userName,
          lawyerName: lawyerName,
          scheduledDate: scheduledDate,
          location: appointment.location ?? 'TBD',
        );
      }

      // Create notification for user
      await NotificationService.createNotification(
        userId: appointment.userId,
        title: 'Appointment Accepted',
        body: '$lawyerName has accepted your appointment request',
        type: 'appointment_accepted',
        relatedId: appointmentId,
      );

      return null;
    } catch (e) {
      return 'Error accepting appointment: $e';
    }
  }

  Future<String?> rejectAppointment(String appointmentId) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': 'rejected',
        'updatedAt': DateTime.now().toIso8601String(),
      });

      final appointmentDoc = await _firestore.collection('appointments').doc(appointmentId).get();
      final appointment = AppointmentModel.fromMap(appointmentDoc.data()!);
      
      // Get user and lawyer details
      final userDoc = await _firestore.collection('users').doc(appointment.userId).get();
      final lawyerDoc = await _firestore.collection('users').doc(appointment.lawyerId).get();
      
      final userName = userDoc.data()?['name'] ?? 'User';
      final userEmail = userDoc.data()?['email'] ?? '';
      final lawyerName = lawyerDoc.data()?['name'] ?? 'Lawyer';

      // Send rejection email to user
      if (userEmail.isNotEmpty) {
        await EmailService.sendAppointmentRejectedEmail(
          userEmail: userEmail,
          userName: userName,
          lawyerName: lawyerName,
        );
      }

      // Create notification for user
      await NotificationService.createNotification(
        userId: appointment.userId,
        title: 'Appointment Rejected',
        body: '$lawyerName has rejected your appointment request',
        type: 'appointment_rejected',
        relatedId: appointmentId,
      );

      return null;
    } catch (e) {
      return 'Error rejecting appointment: $e';
    }
  }

  Stream<List<AppointmentModel>> getUserAppointments(String userId) {
    return _firestore
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppointmentModel.fromMap(doc.data()))
            .toList());
  }

  Stream<List<AppointmentModel>> getLawyerAppointments(String lawyerId) {
    return _firestore
        .collection('appointments')
        .where('lawyerId', isEqualTo: lawyerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppointmentModel.fromMap(doc.data()))
            .toList());
  }

  String _generateMeetCode() {
    // Generate a random meet code (simplified - in production use proper Google Meet API)
    const chars = 'abcdefghijklmnopqrstuvwxyz';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(12, (index) => chars[random % chars.length]).join();
  }
}

