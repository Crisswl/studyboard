import 'package:material_ui/material_ui.dart';

import '../features/ai_scan/presentation/scan_page.dart';
import '../features/attendance/presentation/attendance_page.dart';
import '../features/breaks/presentation/breaks_page.dart';
import '../features/compare/presentation/compare_page.dart';
import '../features/focus/presentation/focus_page.dart';
import '../features/grades/presentation/grades_page.dart';
import '../features/groups/presentation/groups_page.dart';
import '../features/notes/presentation/notes_page.dart';
import '../features/schedule_import/presentation/schedule_pdf_import_page.dart';
import '../features/sync/presentation/sync_page.dart';

/// Screens of the optional modules, imported directly on native platforms and
/// in tests. `route_screens_web.dart` provides the same functions with
/// deferred imports so the web build downloads each chunk on first visit.
/// Keep both files in sync.
Widget scanScreen() => const ScanPage();
Widget syncScreen() => const SyncPage();
Widget compareScreen() => const ComparePage();
Widget attendanceScreen() => const AttendancePage();
Widget focusScreen() => const FocusPage();
Widget breaksScreen() => const BreaksPage();
Widget notesScreen() => const NotesPage();
Widget groupsScreen() => const GroupsPage();
Widget gradesScreen() => const GradesPage();
Widget schedulePdfImportScreen() => const SchedulePdfImportPage();
