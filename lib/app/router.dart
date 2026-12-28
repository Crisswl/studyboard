import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/agenda/presentation/agenda_page.dart';
import '../features/explore/presentation/explore_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/periods/presentation/periods_page.dart';
import '../features/schedule/presentation/schedule_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/subjects/presentation/subjects_page.dart';
import 'route_screens.dart'
    if (dart.library.js_interop) 'route_screens_web.dart'
    as screens;

/// App router. All screens share the responsive [AppShell].
///
/// Core daily screens (home, agenda, schedule, subjects, settings) are part of
/// the initial bundle. Optional or heavier modules (AI scan, sync, PDF import,
/// notes, focus, grades…) are served by `route_screens.dart`, whose web variant
/// puts each one in a deferred chunk that downloads the first time its route
/// is opened.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomePage()),
          GoRoute(
            path: '/agenda',
            builder: (context, state) => const AgendaPage(),
          ),
          GoRoute(
            path: '/schedule',
            builder: (context, state) => const SchedulePage(),
          ),
          GoRoute(
            path: '/subjects',
            builder: (context, state) => const SubjectsPage(),
          ),
          GoRoute(
            path: '/grades',
            builder: (context, state) => screens.gradesScreen(),
          ),
          GoRoute(
            path: '/compare',
            builder: (context, state) => screens.compareScreen(),
          ),
          GoRoute(
            path: '/attendance',
            builder: (context, state) => screens.attendanceScreen(),
          ),
          GoRoute(
            path: '/focus',
            builder: (context, state) => screens.focusScreen(),
          ),
          GoRoute(
            path: '/breaks',
            builder: (context, state) => screens.breaksScreen(),
          ),
          GoRoute(
            path: '/notes',
            builder: (context, state) => screens.notesScreen(),
          ),
          GoRoute(
            path: '/groups',
            builder: (context, state) => screens.groupsScreen(),
          ),
          GoRoute(
            path: '/sync',
            builder: (context, state) => screens.syncScreen(),
          ),
          GoRoute(
            path: '/scan',
            builder: (context, state) => screens.scanScreen(),
          ),
          GoRoute(
            path: '/explore',
            builder: (context, state) => const ExplorePage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: '/settings/periods',
            builder: (context, state) => const PeriodsPage(),
          ),
          GoRoute(
            path: '/settings/import-schedule',
            builder: (context, state) => screens.schedulePdfImportScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
