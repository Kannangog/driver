// lib/shared/widgets/status_chip.dart
import 'package:flutter/material.dart';
import '../../features/jobs/models/job_model.dart';
import '../../core/theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  final JobStatus status;
  final bool small;

  const StatusChip({super.key, required this.status, this.small = false});

  @override
  Widget build(BuildContext context) {
    final color = _colorForStatus(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 10,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: small ? 11 : 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Color _colorForStatus(JobStatus s) {
    switch (s) {
      case JobStatus.assigned:
        return AppColors.statusAssigned;
      case JobStatus.onTheWay:
        return AppColors.statusOnTheWay;
      case JobStatus.arrived:
        return AppColors.statusArrived;
      case JobStatus.inProgress:
        return AppColors.statusInProgress;
      case JobStatus.completed:
        return AppColors.statusCompleted;
      case JobStatus.failed:
        return AppColors.statusFailed;
      case JobStatus.cancelled:
        return AppColors.statusCancelled;
    }
  }
}
