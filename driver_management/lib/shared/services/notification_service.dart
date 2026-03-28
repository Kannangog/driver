import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';

// Background message handler; must be top-level.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message received: ${message.messageId}');
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _pendingNavigationData;

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(
      _firebaseMessagingBackgroundHandler,
    );

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'Notification permission status: ${settings.authorizationStatus}',
    );

    final token = await _messaging.getToken();
    debugPrint('FCM Token: $token');
    await _saveTokenToCurrentUser(token);

    _auth.authStateChanges().listen((user) async {
      if (user == null) return;
      final latestToken = await _messaging.getToken();
      await _saveTokenToCurrentUser(latestToken);
    });

    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('FCM Token refreshed: $newToken');
      await _saveTokenToCurrentUser(newToken);
    });

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('Foreground message: ${message.notification?.title}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Notification tapped (background): ${message.data}');
      _handleNotificationNavigation(message.data);
    });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App opened from notification: ${initialMessage.data}');
      _handleNotificationNavigation(initialMessage.data);
    }
  }

  Future<void> _saveTokenToCurrentUser(String? token) async {
    final user = _auth.currentUser;
    if (user == null || token == null || token.isEmpty) return;

    await _firestore.collection(AppConstants.usersCollection).doc(user.uid).set(
      {
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    final jobId = data['jobId']?.toString();
    if (jobId == null || jobId.isEmpty) return;

    final navigator = AppRoutes.navigatorKey.currentState;
    if (navigator == null) {
      _pendingNavigationData = data;
      return;
    }

    navigator.pushNamed(AppRoutes.jobDetails, arguments: jobId);
  }

  void flushPendingNavigation() {
    final pendingData = _pendingNavigationData;
    if (pendingData == null) return;

    _pendingNavigationData = null;
    _handleNotificationNavigation(pendingData);
  }

  /// Call this after creating a job to notify the assigned driver.
  /// Implementation: Use Firebase Cloud Functions to send push via Admin SDK.
  /// Trigger: Firestore onCreate on jobs/{jobId}
  ///
  /// Example Cloud Function (Node.js):
  /// exports.onJobCreated = functions.firestore
  ///   .document('jobs/{jobId}')
  ///   .onCreate(async (snap, context) => {
  ///     const job = snap.data();
  ///     const driverDoc = await admin.firestore()
  ///       .collection('users').doc(job.assignedDriverId).get();
  ///     const token = driverDoc.data().fcmToken;
  ///     if (token) {
  ///       await admin.messaging().send({
  ///         token,
  ///         notification: { title: 'New Job Assigned', body: job.customerName },
  ///         data: { jobId: context.params.jobId },
  ///       });
  ///     }
  ///   });
  void sendJobAssignedNotification() {
    // Handled server-side via Cloud Functions.
  }
}
