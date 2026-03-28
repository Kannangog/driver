// lib/features/drivers/providers/driver_provider.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../repositories/driver_repository.dart';
import '../models/driver_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepository();
});

// All active drivers for map
final activeDriversProvider = StreamProvider<List<DriverModel>>((ref) {
  return ref.watch(driverRepositoryProvider).streamActiveDrivers();
});

// All drivers list (for job assignment)
final allDriversProvider = FutureProvider<List<DriverModel>>((ref) {
  return ref.watch(driverRepositoryProvider).getAllDrivers();
});

// Location tracking notifier
class LocationTrackingNotifier extends StateNotifier<bool> {
  final DriverRepository _repo;
  final String _driverId;
  Timer? _timer;

  LocationTrackingNotifier(this._repo, this._driverId) : super(false);

  Future<void> startTracking() async {
    if (state) return; // already tracking

    final permission = await _checkPermission();
    if (!permission) return;

    state = true;
    _updateLocation(); // immediately
    _timer = Timer.periodic(
      const Duration(seconds: AppConstants.locationUpdateInterval),
      (_) => _updateLocation(),
    );
  }

  Future<void> stopTracking() async {
    _timer?.cancel();
    _timer = null;
    state = false;
    await _repo.setDriverOffDuty(_driverId);
  }

  Future<void> _updateLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      await _repo.updateDriverLocation(
        driverId: _driverId,
        lat: position.latitude,
        lng: position.longitude,
      );
    } catch (_) {
      // Location error — silently continue; will retry on next tick
    }
  }

  Future<bool> _checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final locationTrackingProvider =
    StateNotifierProvider.autoDispose<LocationTrackingNotifier, bool>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final userId = userAsync.value?.id ?? '';
  return LocationTrackingNotifier(
    ref.watch(driverRepositoryProvider),
    userId,
  );
});
