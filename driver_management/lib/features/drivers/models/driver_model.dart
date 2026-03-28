// lib/features/drivers/models/driver_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverModel {
  final String userId;
  final String vehicleNumber;
  final String vehicleType;
  final String licenseNumber;
  final double? currentLat;
  final double? currentLng;
  final bool isOnDuty;
  final DateTime? lastLocationUpdatedAt;
  // Joined from users
  final String? name;
  final String? email;
  final String? phone;

  const DriverModel({
    required this.userId,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.licenseNumber,
    this.currentLat,
    this.currentLng,
    required this.isOnDuty,
    this.lastLocationUpdatedAt,
    this.name,
    this.email,
    this.phone,
  });

  bool get hasLocation => currentLat != null && currentLng != null;

  factory DriverModel.fromMap(Map<String, dynamic> map, String userId) {
    return DriverModel(
      userId: userId,
      vehicleNumber: map['vehicleNumber'] as String? ?? '',
      vehicleType: map['vehicleType'] as String? ?? '',
      licenseNumber: map['licenseNumber'] as String? ?? '',
      currentLat: (map['currentLat'] as num?)?.toDouble(),
      currentLng: (map['currentLng'] as num?)?.toDouble(),
      isOnDuty: map['isOnDuty'] as bool? ?? false,
      lastLocationUpdatedAt: map['lastLocationUpdatedAt'] is Timestamp
          ? (map['lastLocationUpdatedAt'] as Timestamp).toDate()
          : null,
      name: map['name'] as String?,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'vehicleNumber': vehicleNumber,
      'vehicleType': vehicleType,
      'licenseNumber': licenseNumber,
      if (currentLat != null) 'currentLat': currentLat,
      if (currentLng != null) 'currentLng': currentLng,
      'isOnDuty': isOnDuty,
      if (lastLocationUpdatedAt != null)
        'lastLocationUpdatedAt': Timestamp.fromDate(lastLocationUpdatedAt!),
    };
  }

  DriverModel copyWith({
    double? currentLat,
    double? currentLng,
    bool? isOnDuty,
    DateTime? lastLocationUpdatedAt,
    String? name,
    String? vehicleNumber,
  }) {
    return DriverModel(
      userId: userId,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleType: vehicleType,
      licenseNumber: licenseNumber,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
      isOnDuty: isOnDuty ?? this.isOnDuty,
      lastLocationUpdatedAt:
          lastLocationUpdatedAt ?? this.lastLocationUpdatedAt,
      name: name ?? this.name,
      email: email,
      phone: phone,
    );
  }
}
