// lib/features/jobs/models/job_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';

enum JobStatus {
  assigned,
  onTheWay,
  arrived,
  inProgress,
  completed,
  failed,
  cancelled;

  static JobStatus fromString(String value) {
    switch (value) {
      case AppConstants.statusAssigned:
        return JobStatus.assigned;
      case AppConstants.statusOnTheWay:
        return JobStatus.onTheWay;
      case AppConstants.statusArrived:
        return JobStatus.arrived;
      case AppConstants.statusInProgress:
        return JobStatus.inProgress;
      case AppConstants.statusCompleted:
        return JobStatus.completed;
      case AppConstants.statusFailed:
        return JobStatus.failed;
      case AppConstants.statusCancelled:
        return JobStatus.cancelled;
      default:
        return JobStatus.assigned;
    }
  }

  String toValue() {
    switch (this) {
      case JobStatus.assigned:
        return AppConstants.statusAssigned;
      case JobStatus.onTheWay:
        return AppConstants.statusOnTheWay;
      case JobStatus.arrived:
        return AppConstants.statusArrived;
      case JobStatus.inProgress:
        return AppConstants.statusInProgress;
      case JobStatus.completed:
        return AppConstants.statusCompleted;
      case JobStatus.failed:
        return AppConstants.statusFailed;
      case JobStatus.cancelled:
        return AppConstants.statusCancelled;
    }
  }

  String get label {
    switch (this) {
      case JobStatus.assigned:
        return 'Assigned';
      case JobStatus.onTheWay:
        return 'On The Way';
      case JobStatus.arrived:
        return 'Arrived';
      case JobStatus.inProgress:
        return 'In Progress';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.failed:
        return 'Failed';
      case JobStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isActive =>
      this == JobStatus.onTheWay ||
      this == JobStatus.arrived ||
      this == JobStatus.inProgress;

  bool get isTerminal =>
      this == JobStatus.completed ||
      this == JobStatus.failed ||
      this == JobStatus.cancelled;
}

class JobModel {
  final String id;
  final String title;
  final String customerName;
  final String address;
  final double latitude;
  final double longitude;
  final String contactName;
  final String contactPhone;
  final DateTime scheduledAt;
  final String assignedDriverId;
  final JobStatus status;
  final String notes;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? completionPhotoUrl;
  final String? completionNote;
  final String? failureReason;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  // Joined
  final String? driverName;

  const JobModel({
    required this.id,
    required this.title,
    required this.customerName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.contactName,
    required this.contactPhone,
    required this.scheduledAt,
    required this.assignedDriverId,
    required this.status,
    required this.notes,
    this.startedAt,
    this.completedAt,
    this.completionPhotoUrl,
    this.completionNote,
    this.failureReason,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.driverName,
  });

  bool get isToday {
    final now = DateTime.now();
    return scheduledAt.year == now.year &&
        scheduledAt.month == now.month &&
        scheduledAt.day == now.day;
  }

  bool get isUpcoming {
    final now = DateTime.now();
    final startOfTomorrow = DateTime(now.year, now.month, now.day + 1);
    return scheduledAt.isAfter(startOfTomorrow);
  }

  factory JobModel.fromMap(Map<String, dynamic> map, String id) {
    return JobModel(
      id: id,
      title: map['title'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      address: map['address'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      contactName: map['contactName'] as String? ?? '',
      contactPhone: map['contactPhone'] as String? ?? '',
      scheduledAt: map['scheduledAt'] is Timestamp
          ? (map['scheduledAt'] as Timestamp).toDate()
          : DateTime.now(),
      assignedDriverId: map['assignedDriverId'] as String? ?? '',
      status: JobStatus.fromString(map['status'] as String? ?? 'assigned'),
      notes: map['notes'] as String? ?? '',
      startedAt: map['startedAt'] is Timestamp
          ? (map['startedAt'] as Timestamp).toDate()
          : null,
      completedAt: map['completedAt'] is Timestamp
          ? (map['completedAt'] as Timestamp).toDate()
          : null,
      completionPhotoUrl: map['completionPhotoUrl'] as String?,
      completionNote: map['completionNote'] as String?,
      failureReason: map['failureReason'] as String?,
      createdBy: map['createdBy'] as String? ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      driverName: map['driverName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'customerName': customerName,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'assignedDriverId': assignedDriverId,
      'status': status.toValue(),
      'notes': notes,
      if (startedAt != null) 'startedAt': Timestamp.fromDate(startedAt!),
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      if (completionPhotoUrl != null) 'completionPhotoUrl': completionPhotoUrl,
      if (completionNote != null) 'completionNote': completionNote,
      if (failureReason != null) 'failureReason': failureReason,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  JobModel copyWith({
    String? title,
    String? customerName,
    String? address,
    double? latitude,
    double? longitude,
    String? contactName,
    String? contactPhone,
    DateTime? scheduledAt,
    String? assignedDriverId,
    JobStatus? status,
    String? notes,
    DateTime? startedAt,
    DateTime? completedAt,
    String? completionPhotoUrl,
    String? completionNote,
    String? failureReason,
    DateTime? updatedAt,
  }) {
    return JobModel(
      id: id,
      title: title ?? this.title,
      customerName: customerName ?? this.customerName,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      assignedDriverId: assignedDriverId ?? this.assignedDriverId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      completionPhotoUrl: completionPhotoUrl ?? this.completionPhotoUrl,
      completionNote: completionNote ?? this.completionNote,
      failureReason: failureReason ?? this.failureReason,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      driverName: driverName,
    );
  }
}
