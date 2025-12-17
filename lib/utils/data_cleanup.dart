import 'package:cloud_firestore/cloud_firestore.dart';

class DataCleanup {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Clean up orphaned appointment data
  Future<void> cleanupOrphanedAppointments() async {
    print('🔧 Starting appointment data cleanup...');

    try {
      // Get all appointments from main collection
      final mainSnapshot = await _firestore.collection('appointments').get();
      final mainAppointmentIds = mainSnapshot.docs.map((doc) => doc.id).toSet();

      print('📊 Found ${mainAppointmentIds.length} appointments in main collection');

      // Get all users
      final usersSnapshot = await _firestore.collection('users').get();
      print('👥 Found ${usersSnapshot.docs.length} users');

      int totalCleaned = 0;

      // Check each user's appointment subcollection
      for (var userDoc in usersSnapshot.docs) {
        final userId = userDoc.id;
        final userAppointmentsSnapshot = await userDoc.reference.collection('appointments').get();

        print('   User $userId has ${userAppointmentsSnapshot.docs.length} appointments in subcollection');

        for (var apptDoc in userAppointmentsSnapshot.docs) {
          final apptId = apptDoc.id;

          // Check if this appointment exists in main collection
          if (!mainAppointmentIds.contains(apptId)) {
            print('   🗑️ Removing orphaned appointment $apptId from user $userId subcollection');
            await apptDoc.reference.delete();
            totalCleaned++;
          } else {
            // Check if the data is valid
            try {
              final data = apptDoc.data();
              if (data['id'] == null || data['id'].toString().isEmpty ||
                  data['customerId'] == null || data['customerId'].toString().isEmpty) {
                print('   🗑️ Removing corrupted appointment $apptId from user $userId subcollection');
                await apptDoc.reference.delete();
                totalCleaned++;
              }
            } catch (e) {
              print('   🗑️ Removing malformed appointment $apptId from user $userId subcollection: $e');
              await apptDoc.reference.delete();
              totalCleaned++;
            }
          }
        }
      }

      // Check for corrupted data in main collection
      for (var doc in mainSnapshot.docs) {
        try {
          final data = doc.data();
          if (data['id'] == null || data['id'].toString().isEmpty ||
              data['customerId'] == null || data['customerId'].toString().isEmpty) {
            print('   🗑️ Removing corrupted appointment ${doc.id} from main collection');
            await doc.reference.delete();
            totalCleaned++;
          }
        } catch (e) {
          print('   🗑️ Removing malformed appointment ${doc.id} from main collection: $e');
          await doc.reference.delete();
          totalCleaned++;
        }
      }

      print('✅ Cleanup completed! Removed $totalCleaned corrupted/orphaned records');

    } catch (e) {
      print('❌ Error during cleanup: $e');
      rethrow;
    }
  }

  /// Get statistics about appointment data
  Future<void> getAppointmentStats() async {
    print('📊 Gathering appointment statistics...');

    try {
      // Main collection stats
      final mainSnapshot = await _firestore.collection('appointments').get();
      print('📋 Main collection: ${mainSnapshot.docs.length} appointments');

      // User subcollection stats
      final usersSnapshot = await _firestore.collection('users').get();
      int totalSubcollectionAppointments = 0;

      for (var userDoc in usersSnapshot.docs) {
        final appts = await userDoc.reference.collection('appointments').get();
        totalSubcollectionAppointments += appts.docs.length;
      }

      print('📋 User subcollections: $totalSubcollectionAppointments appointments');
      print('👥 Total users: ${usersSnapshot.docs.length}');

      // Check for inconsistencies
      final mainIds = mainSnapshot.docs.map((doc) => doc.id).toSet();
      Set<String> subcollectionIds = {};

      for (var userDoc in usersSnapshot.docs) {
        final appts = await userDoc.reference.collection('appointments').get();
        subcollectionIds.addAll(appts.docs.map((doc) => doc.id));
      }

      final onlyInMain = mainIds.difference(subcollectionIds);
      final onlyInSubcollections = subcollectionIds.difference(mainIds);

      print('🔍 Only in main collection: ${onlyInMain.length}');
      if (onlyInMain.isNotEmpty) {
        onlyInMain.forEach((id) => print('   - $id'));
      }

      print('🔍 Only in subcollections: ${onlyInSubcollections.length}');
      if (onlyInSubcollections.isNotEmpty) {
        onlyInSubcollections.forEach((id) => print('   - $id'));
      }

    } catch (e) {
      print('❌ Error getting stats: $e');
    }
  }
}