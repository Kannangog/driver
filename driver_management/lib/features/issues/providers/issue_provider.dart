// lib/features/issues/providers/issue_provider.dart
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/issue_repository.dart';
import '../models/issue_model.dart';
import '../../auth/providers/auth_provider.dart';

final issueRepositoryProvider = Provider<IssueRepository>((ref) {
  return IssueRepository();
});

final jobIssuesProvider =
    StreamProvider.family<List<IssueModel>, String>((ref, jobId) {
  return ref.watch(issueRepositoryProvider).streamJobIssues(jobId);
});

class IssueNotifier extends StateNotifier<AsyncValue<void>> {
  final IssueRepository _repo;
  final String _driverId;

  IssueNotifier(this._repo, this._driverId) : super(const AsyncValue.data(null));

  Future<bool> reportIssue({
    required String jobId,
    required IssueType type,
    required String description,
    File? image,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.reportIssue(
        jobId: jobId,
        driverId: _driverId,
        type: type,
        description: description,
        imageFile: image,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }
}

final issueNotifierProvider =
    StateNotifierProvider<IssueNotifier, AsyncValue<void>>((ref) {
  final userId = ref.watch(currentUserProvider).value?.id ?? '';
  return IssueNotifier(ref.watch(issueRepositoryProvider), userId);
});
