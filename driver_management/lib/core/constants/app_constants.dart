// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  static const String appName = 'FieldOps';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String driversCollection = 'drivers';
  static const String jobsCollection = 'jobs';
  static const String issuesCollection = 'issues';

  // Storage Paths
  static const String completionPhotosPath = 'completion_photos';
  static const String issuePhotosPath = 'issue_photos';

  // Location Update Interval (seconds)
  static const int locationUpdateInterval = 30;

  // Job Status
  static const String statusAssigned = 'assigned';
  static const String statusOnTheWay = 'on_the_way';
  static const String statusArrived = 'arrived';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusFailed = 'failed';
  static const String statusCancelled = 'cancelled';
}

class AppStrings {
  AppStrings._();

  static const String loginTitle = 'Welcome Back';
  static const String loginSubtitle = 'Sign in to continue';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String loginButton = 'Sign In';
  static const String myJobs = 'My Jobs';
  static const String jobDetails = 'Job Details';
  static const String dashboard = 'Dashboard';
  static const String createJob = 'Create Job';
  static const String editJob = 'Edit Job';
  static const String driverMap = 'Driver Map';
  static const String jobHistory = 'Job History';
  static const String reportIssue = 'Report Issue';
  static const String completeJob = 'Complete Job';
  static const String openInMaps = 'Open in Maps';
  static const String startJob = 'Start Job';
  static const String markOnTheWay = 'Mark On The Way';
  static const String markArrived = 'Mark Arrived';
  static const String markInProgress = 'Mark In Progress';
}
