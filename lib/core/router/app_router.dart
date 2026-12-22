import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/login_page.dart';
import '../../features/auth/splash_page.dart';
import '../../features/shell/app_shell.dart';
import '../../features/attendance/attendance_page.dart';
import '../../features/visits/visits_page.dart';
import '../../features/tasks/tasks_page.dart';
import '../../features/requests/requests_page.dart';
import '../../features/payslips/payslips_page.dart';
import '../../features/documents/documents_page.dart';
import '../../features/support/support_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/more/more_page.dart';
import '../../features/expenses/expenses_page.dart';
import '../../features/reports/daily_reports_page.dart';
import '../../features/routes/routes_page.dart';
import '../../features/activity/activity_page.dart';
import '../../features/onboarding/onboarding_page.dart';
import '../../features/privacy/privacy_page.dart';
import '../../features/schedules/schedules_page.dart';
import '../../features/leave/leave_page.dart';
import '../../features/manager/manager_approvals_page.dart';
import '../../features/manager/manager_workforce_page.dart';
import '../../features/manager/manager_assignments_page.dart';
import '../../features/manager/manager_schedules_page.dart';
import '../../features/manager/manager_schedule_exceptions_page.dart';
import '../../features/manager/manager_dashboard_page.dart';

final routerProvider = Provider<GoRouter>((ref) => GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    ShellRoute(
      builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const AttendancePage()),
        GoRoute(path: '/attendance', builder: (context, state) => const AttendancePage()),
        GoRoute(path: '/visits', builder: (context, state) => const VisitsPage()),
        GoRoute(path: '/tasks', builder: (context, state) => const TasksPage()),
        GoRoute(path: '/requests', builder: (context, state) => const RequestsPage()),
        GoRoute(path: '/payslips', builder: (context, state) => const PayslipsPage()),
        GoRoute(path: '/documents', builder: (context, state) => const DocumentsPage()),
        GoRoute(path: '/support', builder: (context, state) => const SupportPage()),
        GoRoute(path: '/notifications', builder: (context, state) => const NotificationsPage()),
        GoRoute(path: '/profile', builder: (context, state) => const ProfilePage()),
        GoRoute(path: '/more', builder: (context, state) => const MorePage()),
        GoRoute(path: '/expenses', builder: (context, state) => const ExpensesPage()),
        GoRoute(path: '/daily-reports', builder: (context, state) => const DailyReportsPage()),
        GoRoute(path: '/routes', builder: (context, state) => const RoutesPage()),
        GoRoute(path: '/activity', builder: (context, state) => const ActivityPage()),
        GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingPage()),
        GoRoute(path: '/privacy', builder: (context, state) => const PrivacyPage()),
        GoRoute(path: '/schedules', builder: (context, state) => const SchedulesPage()),
        GoRoute(path: '/leave', builder: (context, state) => const LeavePage()),
        GoRoute(path: '/manager-approvals', builder: (context, state) => const ManagerApprovalsPage()),
        GoRoute(path: '/manager-workforce', builder: (context, state) => const ManagerWorkforcePage()),
        GoRoute(path: '/manager-assignments', builder: (context, state) => const ManagerAssignmentsPage()),
        GoRoute(path: '/manager-schedules', builder: (context, state) => const ManagerSchedulesPage()),
        GoRoute(path: '/manager-schedule-exceptions', builder: (context, state) => const ManagerScheduleExceptionsPage()),
        GoRoute(path: '/manager-dashboard', builder: (context, state) => const ManagerDashboardPage()),
      ],
    ),
  ],
));
