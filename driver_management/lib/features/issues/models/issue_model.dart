// lib/features/issues/models/issue_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum IssueType {
  vehicleIssue,
  customerUnavailable,
  addressProblem,
  delay,
  other;

  String get label {
    switch (this) {
      case IssueType.vehicleIssue:
        return 'Vehicle Issue';
      case IssueType.customerUnavailable:
        return 'Customer Unavailable';
      case IssueType.addressProblem:
        return 'Address Problem';
      case IssueType.delay:
        return 'Delay';
      case IssueType.other:
        return 'Other';
    }
  }

  static IssueType fromString(String value) {
    switch (value) {
      case 'vehicle_issue':
        return IssueType.vehicleIssue;
      case 'customer_unavailable':
        return IssueType.customerUnavailable;
      case 'address_problem':
        return IssueType.addressProblem;
      case 'delay':
        return IssueType.delay;
      default:
        return IssueType.other;
    }
  }

  String toValue() {
    switch (this) {
      case IssueType.vehicleIssue:
        return 'vehicle_issue';
      case IssueType.customerUnavailable:
        return 'customer_unavailable';
      case IssueType.addressProblem:
        return 'address_problem';
      case IssueType.delay:
        return 'delay';
      case IssueType.other:
        return 'other';
    }
  }
}

enum IssueStatus { open, resolved }

class IssueModel {
  final String id;
  final String jobId;
  final String driverId;
  final IssueType type;
  final String description;
  final String? imageUrl;
  final DateTime createdAt;
  final IssueStatus status;

  const IssueModel({
    required this.id,
    required this.jobId,
    required this.driverId,
    required this.type,
    required this.description,
    this.imageUrl,
    required this.createdAt,
    required this.status,
  });

  factory IssueModel.fromMap(Map<String, dynamic> map, String id) {
    return IssueModel(
      id: id,
      jobId: map['jobId'] as String? ?? '',
      driverId: map['driverId'] as String? ?? '',
      type: IssueType.fromString(map['type'] as String? ?? 'other'),
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      status: map['status'] == 'resolved'
          ? IssueStatus.resolved
          : IssueStatus.open,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'jobId': jobId,
      'driverId': driverId,
      'type': type.toValue(),
      'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status == IssueStatus.resolved ? 'resolved' : 'open',
    };
  }
}
