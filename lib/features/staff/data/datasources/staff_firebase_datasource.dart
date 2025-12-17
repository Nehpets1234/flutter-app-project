import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/staff.dart';

abstract class StaffFirebaseDataSource {
  Future<List<Staff>> getAllStaff();
  Future<Staff?> getStaffById(String id);
  Future<List<Staff>> getStaffByService(String serviceId);
  Future<void> createStaff(Staff staff);
  Future<void> updateStaff(Staff staff);
  Future<void> deleteStaff(String id);
}

class StaffFirebaseDataSourceImpl implements StaffFirebaseDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'staff';

  @override
  Future<List<Staff>> getAllStaff() async {
    QuerySnapshot snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.map((doc) => Staff.fromJson(doc.data() as Map<String, dynamic>)).toList();
  }

  @override
  Future<Staff?> getStaffById(String id) async {
    DocumentSnapshot doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return Staff.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  @override
  Future<List<Staff>> getStaffByService(String serviceId) async {
    QuerySnapshot snapshot = await _firestore
        .collection(_collection)
        .where('services', arrayContains: serviceId)
        .get();
    return snapshot.docs.map((doc) => Staff.fromJson(doc.data() as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> createStaff(Staff staff) async {
    await _firestore.collection(_collection).doc(staff.id).set(staff.toJson());
  }

  @override
  Future<void> updateStaff(Staff staff) async {
    await _firestore.collection(_collection).doc(staff.id).update(staff.toJson());
  }

  @override
  Future<void> deleteStaff(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}