import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/login_page.dart';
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

final routerProvider = Provider<GoRouter>((ref) => GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child, location: state.uri.path),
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
      ],
    ),
  ],
));
