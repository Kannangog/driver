// lib/features/issues/repositories/issue_repository.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../models/issue_model.dart';

class IssueRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final _uuid = const Uuid();

  IssueRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference get _issues =>
      _firestore.collection(AppConstants.issuesCollection);

  Future<void> reportIssue({
    required String jobId,
    required String driverId,
    required IssueType type,
    required String description,
    File? imageFile,
  }) async {
    String? imageUrl;
    if (imageFile != null) {
      final fileName = '${jobId}_${_uuid.v4()}';
      final ref = _storage
          .ref()
          .child(AppConstants.issuePhotosPath)
          .child(fileName);
      final task = await ref.putFile(imageFile);
      imageUrl = await task.ref.getDownloadURL();
    }

    final issue = IssueModel(
      id: '',
      jobId: jobId,
      driverId: driverId,
      type: type,
      description: description,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
      status: IssueStatus.open,
    );

    await _issues.add(issue.toMap());
  }

  Stream<List<IssueModel>> streamJobIssues(String jobId) {
    return _issues
        .where('jobId', isEqualTo: jobId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) =>
                IssueModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }
}

// lib/features/issues/providers/issue_provider.dart (included here)
