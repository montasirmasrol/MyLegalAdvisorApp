import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lawyer_model.dart';

class LawyerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<LawyerModel>> getAllLawyers() {
    return _firestore
        .collection('lawyers')
        .where('isSuspended', isEqualTo: false)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LawyerModel.fromMap(doc.data()))
            .toList());
  }

  Future<LawyerModel?> getLawyerById(String lawyerId) async {
    final doc = await _firestore.collection('lawyers').doc(lawyerId).get();
    if (doc.exists) {
      return LawyerModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<List<LawyerModel>> getLawyersBySpecialization(String specialization) {
    return _firestore
        .collection('lawyers')
        .where('specialization', isEqualTo: specialization)
        .where('isSuspended', isEqualTo: false)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LawyerModel.fromMap(doc.data()))
            .toList());
  }
}

