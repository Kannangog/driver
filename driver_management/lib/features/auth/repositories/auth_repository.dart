// lib/features/auth/repositories/auth_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) throw Exception('Authentication failed');

    return _fetchUserModel(user.uid);
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String role = 'driver',
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) throw Exception('Account creation failed');

    final userModel = UserModel(
      id: user.uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: role,
      isActive: true,
      createdAt: DateTime.now(),
    );

    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(userModel.toMap());

      if (role == 'driver') {
        await _firestore
            .collection(AppConstants.driversCollection)
            .doc(user.uid)
            .set({
          'vehicleNumber': '',
          'vehicleType': '',
          'licenseNumber': '',
          'isOnDuty': false,
        }, SetOptions(merge: true));
      }

      await user.updateDisplayName(userModel.name);
      return userModel;
    } catch (e) {
      await user.delete();
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserModel> _fetchUserModel(String uid) async {
    // Firestore security rule: allow read if request.auth.uid == resource.data.userId
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();

    if (!doc.exists || doc.data() == null) {
      throw Exception(
        'Your account is missing profile details. Please sign in again or contact support.',
      );
    }

    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Future<UserModel?> getCurrentUserModel() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchUserModel(user.uid);
  }

  Stream<UserModel?> userModelStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromMap(snap.data()!, snap.id);
    });
  }
}
