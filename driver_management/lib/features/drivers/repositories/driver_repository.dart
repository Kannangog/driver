// lib/features/drivers/repositories/driver_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../models/driver_model.dart';

class DriverRepository {
  final FirebaseFirestore _firestore;

  DriverRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _drivers =>
      _firestore.collection(AppConstants.driversCollection);
  CollectionReference get _users =>
      _firestore.collection(AppConstants.usersCollection);

  // Stream all active drivers with user info joined
  Stream<List<DriverModel>> streamActiveDrivers() {
    return _drivers
        .where('isOnDuty', isEqualTo: true)
        .snapshots()
        .asyncMap((snap) async {
      final drivers = <DriverModel>[];
      for (final doc in snap.docs) {
        final driver = DriverModel.fromMap(
            doc.data() as Map<String, dynamic>, doc.id);
        // Join user info
        final userDoc = await _users.doc(doc.id).get();
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          drivers.add(driver.copyWith(name: userData['name'] as String?));
        } else {
          drivers.add(driver);
        }
      }
      return drivers;
    });
  }

  // Get all drivers (for manager creating jobs)
  Future<List<DriverModel>> getAllDrivers() async {
    final usersSnap = await _users
        .where('role', isEqualTo: 'driver')
        .where('isActive', isEqualTo: true)
        .get();

    final drivers = <DriverModel>[];
    for (final userDoc in usersSnap.docs) {
      final userData = userDoc.data() as Map<String, dynamic>;
      final driverDoc = await _drivers.doc(userDoc.id).get();

      DriverModel driver;
      if (driverDoc.exists) {
        driver = DriverModel.fromMap(
            driverDoc.data() as Map<String, dynamic>, userDoc.id);
      } else {
        driver = DriverModel(
          userId: userDoc.id,
          vehicleNumber: '',
          vehicleType: '',
          licenseNumber: '',
          isOnDuty: false,
        );
      }
      drivers.add(driver.copyWith(name: userData['name'] as String?));
    }
    return drivers;
  }

  // Update driver location
  Future<void> updateDriverLocation({
    required String driverId,
    required double lat,
    required double lng,
  }) async {
    // Firestore security rule: allow update if request.auth.uid == driverId
    await _drivers.doc(driverId).set({
      'currentLat': lat,
      'currentLng': lng,
      'isOnDuty': true,
      'lastLocationUpdatedAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  // Set driver off duty
  Future<void> setDriverOffDuty(String driverId) async {
    await _drivers.doc(driverId).set({
      'isOnDuty': false,
      'lastLocationUpdatedAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  // Get active driver count
  Future<int> getActiveDriverCount() async {
    final snap =
        await _drivers.where('isOnDuty', isEqualTo: true).count().get();
    return snap.count ?? 0;
  }
}
