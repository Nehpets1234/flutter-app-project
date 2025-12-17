import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../models/user.dart' as model;

abstract class AdminFirebaseDataSource {
  Future<List<model.User>> getAllAdmins();
  Future<model.User?> getAdminById(String id);
  Future<void> createAdmin(model.User admin);
  Future<void> updateAdmin(model.User admin);
  Future<void> deleteAdmin(String id);
}

class AdminFirebaseDataSourceImpl implements AdminFirebaseDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'admins';

  @override
  Future<List<model.User>> getAllAdmins() async {
    QuerySnapshot snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.map((doc) => model.User.fromJson(doc.data() as Map<String, dynamic>)).toList();
  }

  @override
  Future<model.User?> getAdminById(String id) async {
    DocumentSnapshot doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return model.User.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  @override
  Future<void> createAdmin(model.User admin) async {
    await _firestore.collection(_collection).doc(admin.id).set(admin.toJson());
  }

  @override
  Future<void> updateAdmin(model.User admin) async {
    await _firestore.collection(_collection).doc(admin.id).update(admin.toJson());
  }

  @override
  Future<void> deleteAdmin(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}