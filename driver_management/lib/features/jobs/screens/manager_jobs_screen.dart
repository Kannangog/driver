// lib/features/jobs/screens/manager_jobs_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/job_provider.dart';
import '../widgets/job_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../app/routes.dart';

const _statusFilters = [
  ('all', 'All'),
  ('assigned', 'Assigned'),
  ('in_progress', 'In Progress'),
  ('completed', 'Completed'),
  ('failed', 'Failed'),
];

class ManagerJobsScreen extends ConsumerWidget {
  const ManagerJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Jobs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.createJob),
          ),
        ],
      ),
      body: const Column(
        children: [
          _SearchBar(),
          _FilterChips(),
          Expanded(child: _JobsList()),
        ],
      ),
    );
  }
}

class _SearchBar extends ConsumerWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Search by customer or address...',
          prefixIcon: Icon(Icons.search, size: 20),
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        onChanged: (v) =>
            ref.read(jobSearchQueryProvider.notifier).state = v,
      ),
    );
  }
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedStatusFilterProvider);

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: _statusFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (value, label) = _statusFilters[i];
          final isSelected = selected == value;
          return FilterChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (_) =>
                ref.read(selectedStatusFilterProvider.notifier).state = value,
            selectedColor: AppColors.primary.withValues(alpha: 0.15),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 12,
            ),
          );
        },
      ),
    );
  }
}

class _JobsList extends ConsumerWidget {
  const _JobsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(filteredManagerJobsProvider);

    return jobsAsync.when(
      loading: () => const LoadingState(),
      error: (e, _) => ErrorState(message: e.toString()),
      data: (jobs) {
        if (jobs.isEmpty) {
          return const EmptyState(
            message: 'No Jobs Found',
            subtitle: 'Try changing the filter or search query.',
            icon: Icons.work_off_outlined,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: jobs.length,
          itemBuilder: (_, i) => JobCard(
            job: jobs[i],
            showDriver: true,
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.jobDetails,
              arguments: jobs[i].id,
            ),
          ),
        );
      },
    );
  }
}
