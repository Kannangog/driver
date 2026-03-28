import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart' show ErrorState, LoadingState;
import '../../../shared/widgets/status_chip.dart';
import '../../auth/providers/auth_provider.dart';
import '../../drivers/providers/driver_provider.dart';
import '../../issues/providers/issue_provider.dart';
import '../models/job_model.dart';
import '../providers/job_provider.dart';

class JobDetailsScreen extends ConsumerWidget {
  final String jobId;

  const JobDetailsScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobAsync = ref.watch(jobProvider(jobId));

    return jobAsync.when(
      loading: () => const Scaffold(body: LoadingState()),
      error: (e, _) => Scaffold(body: ErrorState(message: e.toString())),
      data: (job) {
        if (job == null) {
          return const Scaffold(body: ErrorState(message: 'Job not found'));
        }
        return _JobDetailsView(job: job);
      },
    );
  }
}

class _JobDetailsView extends ConsumerStatefulWidget {
  final JobModel job;

  const _JobDetailsView({required this.job});

  @override
  ConsumerState<_JobDetailsView> createState() => _JobDetailsViewState();
}

class _JobDetailsViewState extends ConsumerState<_JobDetailsView> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final isDriver = user?.isDriver ?? false;
    final isManager = user?.isManager ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.job.title),
        actions: [
          if (isManager)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.editJob,
                arguments: widget.job.id,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusSection(job: widget.job),
          const SizedBox(height: 16),
          _MapPreview(job: widget.job),
          const SizedBox(height: 16),
          _InfoCard(job: widget.job),
          const SizedBox(height: 16),
          if (widget.job.completionPhotoUrl != null)
            _CompletionPhotoCard(url: widget.job.completionPhotoUrl!),
          if (widget.job.completionNote != null &&
              widget.job.completionNote!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _CompletionNoteCard(note: widget.job.completionNote!),
          ],
          if (isManager) ...[
            const SizedBox(height: 16),
            _IssuesSection(jobId: widget.job.id),
          ],
          const SizedBox(height: 16),
          if (isDriver) _DriverActions(job: widget.job),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _StatusSection extends StatelessWidget {
  final JobModel job;

  const _StatusSection({required this.job});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        StatusChip(status: job.status),
        const Spacer(),
        Text(
          DateFormat('MMM d, yyyy - h:mm a').format(job.scheduledAt),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _MapPreview extends StatelessWidget {
  final JobModel job;

  const _MapPreview({required this.job});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF1FF), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Job Location',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      job.address,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Coordinates: ${job.latitude.toStringAsFixed(5)}, ${job.longitude.toStringAsFixed(5)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => _openInMaps(job),
            icon: const Icon(Icons.directions),
            label: const Text('Open in Maps'),
          ),
        ],
      ),
    );
  }

  Future<void> _openInMaps(JobModel job) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${job.latitude},${job.longitude}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _InfoCard extends StatelessWidget {
  final JobModel job;

  const _InfoCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.business_outlined,
              label: 'Customer',
              value: job.customerName,
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Address',
              value: job.address,
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.person_outline,
              label: 'Contact',
              value: job.contactName,
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: job.contactPhone,
              isPhone: true,
            ),
            if (job.notes.isNotEmpty) ...[
              const Divider(height: 20),
              _InfoRow(
                icon: Icons.notes_outlined,
                label: 'Notes',
                value: job.notes,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isPhone;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isPhone = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 2),
              if (isPhone)
                GestureDetector(
                  onTap: () => launchUrl(Uri.parse('tel:$value')),
                  child: Text(
                    value,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                        ),
                  ),
                )
              else
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompletionPhotoCard extends StatelessWidget {
  final String url;

  const _CompletionPhotoCard({required this.url});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Completion Photo',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: url,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: AppColors.border,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, __, ___) =>
                    const Icon(Icons.broken_image_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletionNoteCard extends StatelessWidget {
  final String note;

  const _CompletionNoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Completion Note',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              note,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IssuesSection extends ConsumerWidget {
  final String jobId;

  const _IssuesSection({required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issuesAsync = ref.watch(jobIssuesProvider(jobId));

    return issuesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (issues) {
        if (issues.isEmpty) return const SizedBox.shrink();
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reported Issues',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                ...issues.map(
                  (issue) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            issue.type.label,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            issue.description,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DriverActions extends ConsumerStatefulWidget {
  final JobModel job;

  const _DriverActions({required this.job});

  @override
  ConsumerState<_DriverActions> createState() => _DriverActionsState();
}

class _DriverActionsState extends ConsumerState<_DriverActions> {
  Future<void> _updateStatus(JobStatus status) async {
    final confirm = await _showConfirmDialog(
      'Update Status',
      'Change status to "${status.label}"?',
    );
    if (!confirm) return;

    final tracking = ref.read(locationTrackingProvider.notifier);
    if (status == JobStatus.onTheWay) {
      await tracking.startTracking();
    } else if (status.isTerminal) {
      await tracking.stopTracking();
    }

    final success = await ref
        .read(jobActionProvider.notifier)
        .updateStatus(widget.job.id, status);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to ${status.label}'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update status'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(80, 40),
                ),
                child: const Text('Confirm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(jobActionProvider);
    final isLoading = actionState is AsyncLoading;
    final job = widget.job;

    return Column(
      children: [
        if (!job.status.isTerminal) ...[
          if (job.status == JobStatus.assigned)
            _ActionButton(
              label: 'Mark On The Way',
              icon: Icons.directions_car_outlined,
              color: AppColors.statusOnTheWay,
              loading: isLoading,
              onPressed: () => _updateStatus(JobStatus.onTheWay),
            ),
          if (job.status == JobStatus.onTheWay)
            _ActionButton(
              label: 'Mark Arrived',
              icon: Icons.location_on_outlined,
              color: AppColors.statusArrived,
              loading: isLoading,
              onPressed: () => _updateStatus(JobStatus.arrived),
            ),
          if (job.status == JobStatus.arrived)
            _ActionButton(
              label: 'Start Job',
              icon: Icons.play_circle_outline,
              color: AppColors.statusInProgress,
              loading: isLoading,
              onPressed: () => _updateStatus(JobStatus.inProgress),
            ),
          if (job.status == JobStatus.inProgress)
            _ActionButton(
              label: 'Complete Job',
              icon: Icons.check_circle_outline,
              color: AppColors.statusCompleted,
              loading: isLoading,
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.completeJob,
                arguments: job.id,
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () => Navigator.of(context).pushNamed(
                      AppRoutes.reportIssue,
                      arguments: job.id,
                    ),
            icon: const Icon(Icons.flag_outlined, color: AppColors.error),
            label: const Text(
              'Report Issue',
              style: TextStyle(color: AppColors.error),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final bool loading;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: color),
    );
  }
}
