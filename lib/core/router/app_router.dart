import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Import Screens
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/get_started_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_shell.dart';
import '../../features/dashboard/presentation/screens/dashboard_home_screen.dart';
import '../../features/dashboard/presentation/screens/placeholder_screens.dart';
import '../../features/ponds/presentation/screens/ponds_list_screen.dart';
import '../../features/ponds/presentation/screens/pond_details_screen.dart';
import '../../features/water_testing/presentation/screens/water_test_history_screen.dart';
import '../../features/water_testing/presentation/screens/add_water_test_screen.dart';
import '../../features/maintenance/presentation/screens/maintenance_screen.dart';
import '../../features/maintenance/presentation/screens/add_maintenance_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/pond_builder/domain/pond_model.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorDashboardKey = GlobalKey<NavigatorState>(debugLabel: 'shellDashboard');
final _shellNavigatorPondsKey = GlobalKey<NavigatorState>(debugLabel: 'shellPonds');
final _shellNavigatorMaintenanceKey = GlobalKey<NavigatorState>(debugLabel: 'shellMaintenance');
final _shellNavigatorReportsKey = GlobalKey<NavigatorState>(debugLabel: 'shellReports');
final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

final goRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const GetStartedScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return DashboardShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorDashboardKey,
          routes: [
            GoRoute(
              path: '/dashboard',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: DashboardHomeScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorPondsKey,
          routes: [
            GoRoute(
              path: '/ponds',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: PondsListScreen(),
              ),
              routes: [
                GoRoute(
                  path: ':pondId',
                  builder: (context, state) {
                    final pond = state.extra as PondModel;
                    return PondDetailsScreen(pond: pond);
                  },
                  routes: [
                    GoRoute(
                      path: 'water-history',
                      builder: (context, state) {
                        return WaterTestHistoryScreen(pondId: state.pathParameters['pondId']!);
                      },
                    ),
                    GoRoute(
                      path: 'add-test',
                      builder: (context, state) {
                        return AddWaterTestScreen(pondId: state.pathParameters['pondId']!);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorMaintenanceKey,
          routes: [
            GoRoute(
              path: '/maintenance',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MaintenanceScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) => const AddMaintenanceScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorReportsKey,
          routes: [
            GoRoute(
              path: '/reports',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ReportsScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorProfileKey,
          routes: [
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ProfileScreen(),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
