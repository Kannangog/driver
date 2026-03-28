// lib/features/jobs/repositories/job_repository.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../models/job_model.dart';

class JobRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final _uuid = const Uuid();

  JobRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference get _jobs =>
      _firestore.collection(AppConstants.jobsCollection);

  // Driver: stream jobs assigned to me
  Stream<List<JobModel>> streamDriverJobs(String driverId) {
    // Firestore rule: allow read if request.auth.uid == resource.data.assignedDriverId
    return _jobs
        .where('assignedDriverId', isEqualTo: driverId)
        .orderBy('scheduledAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => JobModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // Manager: stream all jobs
  Stream<List<JobModel>> streamAllJobs({String? statusFilter}) {
    Query query = _jobs.orderBy('scheduledAt', descending: false);
    if (statusFilter != null && statusFilter != 'all') {
      query = query.where('status', isEqualTo: statusFilter);
    }
    return query.snapshots().map((snap) => snap.docs
        .map((d) => JobModel.fromMap(d.data() as Map<String, dynamic>, d.id))
        .toList());
  }

  // Get single job by id
  Stream<JobModel?> streamJob(String jobId) {
    return _jobs.doc(jobId).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return JobModel.fromMap(snap.data() as Map<String, dynamic>, snap.id);
    });
  }

  // Manager: create job
  Future<String> createJob(JobModel job) async {
    final docRef = await _jobs.add(job.toMap());
    return docRef.id;
  }

  // Manager: update job
  Future<void> updateJob(String jobId, Map<String, dynamic> updates) async {
    updates['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _jobs.doc(jobId).update(updates);
  }

  // Driver: update job status
  Future<void> updateJobStatus(String jobId, JobStatus status) async {
    final updates = <String, dynamic>{
      'status': status.toValue(),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };

    if (status == JobStatus.inProgress) {
      updates['startedAt'] = Timestamp.fromDate(DateTime.now());
    }

    await _jobs.doc(jobId).update(updates);
  }

  // Driver: complete job with proof
  Future<void> completeJob({
    required String jobId,
    required String note,
    File? photoFile,
  }) async {
    String? photoUrl;
    if (photoFile != null) {
      photoUrl = await _uploadPhoto(
        file: photoFile,
        path: AppConstants.completionPhotosPath,
        jobId: jobId,
      );
    }

    await _jobs.doc(jobId).update({
      'status': JobStatus.completed.toValue(),
      'completedAt': Timestamp.fromDate(DateTime.now()),
      'completionNote': note,
      if (photoUrl != null) 'completionPhotoUrl': photoUrl,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // Driver: mark job failed
  Future<void> failJob(String jobId, String reason) async {
    await _jobs.doc(jobId).update({
      'status': JobStatus.failed.toValue(),
      'failureReason': reason,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<String> _uploadPhoto({
    required File file,
    required String path,
    required String jobId,
  }) async {
    final fileName = '${jobId}_${_uuid.v4()}';
    final ref = _storage.ref().child(path).child(fileName);
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  // Dashboard: today's jobs summary
  Future<Map<String, int>> getTodaySummary() async {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = start.add(const Duration(days: 1));

    final snap = await _jobs
        .where('scheduledAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('scheduledAt', isLessThan: Timestamp.fromDate(end))
        .get();

    final counts = {
      'total': 0,
      'assigned': 0,
      'inProgress': 0,
      'completed': 0,
      'failed': 0,
    };

    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] as String? ?? '';
      counts['total'] = (counts['total'] ?? 0) + 1;
      switch (status) {
        case 'assigned':
        case 'on_the_way':
        case 'arrived':
          counts['assigned'] = (counts['assigned'] ?? 0) + 1;
          break;
        case 'in_progress':
          counts['inProgress'] = (counts['inProgress'] ?? 0) + 1;
          break;
        case 'completed':
          counts['completed'] = (counts['completed'] ?? 0) + 1;
          break;
        case 'failed':
          counts['failed'] = (counts['failed'] ?? 0) + 1;
          break;
      }
    }
    return counts;
  }
}
