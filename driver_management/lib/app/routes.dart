// lib/app/routes.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/dashboard/screens/manager_dashboard_screen.dart';
import '../features/dashboard/screens/driver_map_screen.dart';
import '../features/jobs/screens/driver_jobs_screen.dart';
import '../features/jobs/screens/job_details_screen.dart';
import '../features/jobs/screens/create_job_screen.dart';
import '../features/jobs/screens/edit_job_screen.dart';
import '../features/jobs/screens/manager_jobs_screen.dart';
import '../features/jobs/screens/complete_job_screen.dart';
import '../features/issues/screens/report_issue_screen.dart';
import '../features/profile/screens/profile_screen.dart';

class AppRoutes {
  AppRoutes._();

  static final navigatorKey = GlobalKey<NavigatorState>();

  static const String login = '/login';
  static const String driverHome = '/driver/home';
  static const String managerDashboard = '/manager/dashboard';
  static const String jobDetails = '/jobs/details';
  static const String createJob = '/manager/jobs/create';
  static const String editJob = '/manager/jobs/edit';
  static const String managerJobs = '/manager/jobs';
  static const String driverMap = '/manager/map';
  static const String completeJob = '/jobs/complete';
  static const String reportIssue = '/jobs/issue';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _route(const LoginScreen());
      case driverHome:
        return _route(const DriverJobsScreen());
      case managerDashboard:
        return _route(const ManagerDashboardScreen());
      case jobDetails:
        final jobId = settings.arguments as String;
        return _route(JobDetailsScreen(jobId: jobId));
      case createJob:
        return _route(const CreateJobScreen());
      case editJob:
        final jobId = settings.arguments as String;
        return _route(EditJobScreen(jobId: jobId));
      case managerJobs:
        return _route(const ManagerJobsScreen());
      case driverMap:
        return _route(const DriverMapScreen());
      case completeJob:
        final jobId = settings.arguments as String;
        return _route(CompleteJobScreen(jobId: jobId));
      case reportIssue:
        final jobId = settings.arguments as String;
        return _route(ReportIssueScreen(jobId: jobId));
      case profile:
        return _route(const ProfileScreen());
      default:
        return _route(const LoginScreen());
    }
  }

  static MaterialPageRoute _route(Widget child) =>
      MaterialPageRoute(builder: (_) => child);
}

// Route Guard Widget
class RouteGuard extends ConsumerWidget {
  const RouteGuard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        }
        return const _RoleRouter();
      },
      loading: () => const _SplashScreen(),
      error: (_, __) => const LoginScreen(),
    );
  }
}

class _RoleRouter extends ConsumerWidget {
  const _RoleRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      data: (user) {
        if (user == null) return const LoginScreen();
        if (user.role == 'manager') return const ManagerDashboardScreen();
        return const DriverJobsScreen();
      },
      loading: () => const _SplashScreen(),
      error: (_, __) => const LoginScreen(),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
