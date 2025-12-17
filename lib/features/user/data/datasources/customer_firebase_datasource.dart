import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user.dart';

abstract class CustomerFirebaseDataSource {
  Future<List<User>> getAllCustomers();
  Future<User?> getCustomerById(String id);
  Future<void> createCustomer(User customer);
  Future<void> updateCustomer(User customer);
  Future<void> deleteCustomer(String id);
}

class CustomerFirebaseDataSourceImpl implements CustomerFirebaseDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users'; // Since users collection is used for both

  @override
  Future<List<User>> getAllCustomers() async {
    QuerySnapshot snapshot = await _firestore.collection(_collection).where('isAdmin', isEqualTo: false).get();
    return snapshot.docs.map((doc) => User.fromJson(doc.data() as Map<String, dynamic>)).toList();
  }

  @override
  Future<User?> getCustomerById(String id) async {
    DocumentSnapshot doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return User.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  @override
  Future<void> createCustomer(User customer) async {
    await _firestore.collection(_collection).doc(customer.id).set(customer.toJson());
  }

  @override
  Future<void> updateCustomer(User customer) async {
    await _firestore.collection(_collection).doc(customer.id).update(customer.toJson());
  }

  @override
  Future<void> deleteCustomer(String id) async {
    // First delete appointments in main 'appointments' collection for this customer
    try {
      final apptQuery = await _firestore.collection('appointments').where('customerId', isEqualTo: id).get();
      if (apptQuery.docs.isNotEmpty) {
        // Batch delete with chunking to avoid batch size limits
        const batchSize = 400;
        var docs = apptQuery.docs;
        for (var i = 0; i < docs.length; i += batchSize) {
          final batch = _firestore.batch();
          final chunk = docs.sublist(i, i + batchSize > docs.length ? docs.length : i + batchSize);
          for (var doc in chunk) {
            batch.delete(_firestore.collection('appointments').doc(doc.id));
          }
          await batch.commit();
        }
      }
    } catch (e) {
      print('⚠️ CustomerFirebaseDataSource.deleteCustomer: Error deleting appointments in main collection for user $id - $e');
    }

    // Then delete documents in user's appointments subcollection
    try {
      final userApptsSnapshot = await _firestore.collection(_collection).doc(id).collection('appointments').get();
      if (userApptsSnapshot.docs.isNotEmpty) {
        final batch = _firestore.batch();
        for (var doc in userApptsSnapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    } catch (e) {
      print('⚠️ CustomerFirebaseDataSource.deleteCustomer: Error deleting user subcollection appointments for user $id - $e');
    }

    // Finally delete the user document
    await _firestore.collection(_collection).doc(id).delete();
  }
}