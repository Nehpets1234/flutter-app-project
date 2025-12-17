import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/service.dart';

abstract class ServiceFirebaseDataSource {
  Future<List<Service>> getAllServices();
  Future<Service?> getServiceById(String id);
  Future<List<Service>> getServicesByCategory(String category);
  Future<void> createService(Service service);
  Future<void> updateService(Service service);
  Future<void> deleteService(String id);
}

class ServiceFirebaseDataSourceImpl implements ServiceFirebaseDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'services';

  @override
  Future<List<Service>> getAllServices() async {
    QuerySnapshot snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.map((doc) => Service.fromJson(doc.data() as Map<String, dynamic>)).toList();
  }

  @override
  Future<Service?> getServiceById(String id) async {
    DocumentSnapshot doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return Service.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  @override
  Future<List<Service>> getServicesByCategory(String category) async {
    QuerySnapshot snapshot = await _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .get();
    return snapshot.docs.map((doc) => Service.fromJson(doc.data() as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> createService(Service service) async {
    await _firestore.collection(_collection).doc(service.id).set(service.toJson());
  }

  @override
  Future<void> updateService(Service service) async {
    await _firestore.collection(_collection).doc(service.id).update(service.toJson());
  }

  @override
  Future<void> deleteService(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}