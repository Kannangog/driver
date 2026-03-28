// lib/features/jobs/screens/driver_jobs_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/job_provider.dart';
import '../widgets/job_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../app/routes.dart';
import '../../auth/providers/auth_provider.dart';

class DriverJobsScreen extends ConsumerWidget {
  const DriverJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 74,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Jobs'),
            if (user != null)
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
        ],
      ),
      body: const _JobsBody(),
    );
  }
}

class _JobsBody extends ConsumerWidget {
  const _JobsBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(driverJobsProvider);
    final user = ref.watch(currentUserProvider).value;

    return jobsAsync.when(
      loading: () => const LoadingState(),
      error: (e, _) => ErrorState(message: e.toString()),
      data: (jobs) {
        final now = DateTime.now();
        final todayStart = DateTime(now.year, now.month, now.day);
        final todayEnd = todayStart.add(const Duration(days: 1));

        final todayJobs = jobs.where((j) {
          return !j.status.isTerminal &&
              j.scheduledAt.isAfter(todayStart) &&
              j.scheduledAt.isBefore(todayEnd);
        }).toList();

        final upcomingJobs = jobs.where((j) {
          return !j.status.isTerminal &&
              j.scheduledAt.isAfter(todayEnd);
        }).toList();

        final completedJobs = jobs
            .where((j) => j.status.isTerminal)
            .toList()
          ..sort((a, b) => (b.completedAt ?? b.updatedAt)
              .compareTo(a.completedAt ?? a.updatedAt));

        if (jobs.isEmpty) {
          return const EmptyState(
            message: 'No Jobs Assigned',
            subtitle: 'Your manager hasn\'t assigned any jobs yet.',
            icon: Icons.work_outline,
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _DriverHero(
              userName: user?.name ?? 'Driver',
              totalJobs: jobs.length,
              todayJobs: todayJobs.length,
            ),
            const SizedBox(height: 20),
            if (todayJobs.isNotEmpty) ...[
              _SectionHeader(title: 'Today', count: todayJobs.length),
              ...todayJobs.map((job) => JobCard(
                    job: job,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.jobDetails,
                      arguments: job.id,
                    ),
                  )),
              const SizedBox(height: 16),
            ],
            if (upcomingJobs.isNotEmpty) ...[
              _SectionHeader(title: 'Upcoming', count: upcomingJobs.length),
              ...upcomingJobs.map((job) => JobCard(
                    job: job,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.jobDetails,
                      arguments: job.id,
                    ),
                  )),
              const SizedBox(height: 16),
            ],
            if (completedJobs.isNotEmpty) ...[
              _SectionHeader(
                  title: 'Completed', count: completedJobs.length),
              ...completedJobs.take(10).map((job) => JobCard(
                    job: job,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.jobDetails,
                      arguments: job.id,
                    ),
                  )),
            ],
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverHero extends StatelessWidget {
  final String userName;
  final int totalJobs;
  final int todayJobs;

  const _DriverHero({
    required this.userName,
    required this.totalJobs,
    required this.todayJobs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF062F63), Color(0xFF1450B8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, $userName',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'You have $todayJobs active job${todayJobs == 1 ? '' : 's'} lined up for today and $totalJobs total in your timeline.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'Today',
                  value: '$todayJobs',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroStat(
                  label: 'Total',
                  value: '$totalJobs',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStat({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
