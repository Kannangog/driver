// lib/features/jobs/providers/job_provider.dart
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/job_repository.dart';
import '../models/job_model.dart';
import '../../auth/providers/auth_provider.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return JobRepository();
});

// Driver: my jobs stream
final driverJobsProvider = StreamProvider<List<JobModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  return userAsync.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(jobRepositoryProvider).streamDriverJobs(user.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// Manager: all jobs with optional filter
final selectedStatusFilterProvider = StateProvider<String>((ref) => 'all');

final managerJobsProvider = StreamProvider<List<JobModel>>((ref) {
  final filter = ref.watch(selectedStatusFilterProvider);
  return ref
      .watch(jobRepositoryProvider)
      .streamAllJobs(statusFilter: filter == 'all' ? null : filter);
});

// Single job
final jobProvider = StreamProvider.family<JobModel?, String>((ref, jobId) {
  return ref.watch(jobRepositoryProvider).streamJob(jobId);
});

// Search query
final jobSearchQueryProvider = StateProvider<String>((ref) => '');

// Filtered jobs for manager list with search
final filteredManagerJobsProvider = Provider<AsyncValue<List<JobModel>>>((ref) {
  final jobsAsync = ref.watch(managerJobsProvider);
  final query = ref.watch(jobSearchQueryProvider).toLowerCase();

  return jobsAsync.whenData((jobs) {
    if (query.isEmpty) return jobs;
    return jobs.where((job) {
      return job.customerName.toLowerCase().contains(query) ||
          job.address.toLowerCase().contains(query) ||
          job.title.toLowerCase().contains(query);
    }).toList();
  });
});

// Dashboard summary
final dashboardSummaryProvider =
    FutureProvider.autoDispose<Map<String, int>>((ref) async {
  return ref.watch(jobRepositoryProvider).getTodaySummary();
});

// Job action notifier
class JobActionNotifier extends StateNotifier<AsyncValue<void>> {
  final JobRepository _repo;

  JobActionNotifier(this._repo) : super(const AsyncValue.data(null));

  Future<bool> updateStatus(String jobId, JobStatus status) async {
    state = const AsyncValue.loading();
    try {
      await _repo.updateJobStatus(jobId, status);
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> completeJob({
    required String jobId,
    required String note,
    File? photo,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.completeJob(jobId: jobId, note: note, photoFile: photo);
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> failJob(String jobId, String reason) async {
    state = const AsyncValue.loading();
    try {
      await _repo.failJob(jobId, reason);
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> createJob(JobModel job) async {
    state = const AsyncValue.loading();
    try {
      await _repo.createJob(job);
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> updateJob(
      String jobId, Map<String, dynamic> updates) async {
    state = const AsyncValue.loading();
    try {
      await _repo.updateJob(jobId, updates);
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }
}

final jobActionProvider =
    StateNotifierProvider<JobActionNotifier, AsyncValue<void>>((ref) {
  return JobActionNotifier(ref.watch(jobRepositoryProvider));
});
