import 'package:material_ui/material_ui.dart';

import '../core/widgets/deferred_page.dart';
import '../features/ai_scan/presentation/scan_page.dart' deferred as scan;
import '../features/attendance/presentation/attendance_page.dart'
    deferred as attendance;
import '../features/breaks/presentation/breaks_page.dart' deferred as breaks;
import '../features/compare/presentation/compare_page.dart' deferred as compare;
import '../features/focus/presentation/focus_page.dart' deferred as focus;
import '../features/grades/presentation/grades_page.dart' deferred as grades;
import '../features/groups/presentation/groups_page.dart' deferred as groups;
import '../features/notes/presentation/notes_page.dart' deferred as notes;
import '../features/schedule_import/presentation/schedule_pdf_import_page.dart'
    deferred as schedule_import;
import '../features/sync/presentation/sync_page.dart' deferred as sync;

/// Web variants of the optional module screens. Each one lives in its own
/// deferred chunk that downloads the first time its route is opened, keeping
/// the initial bundle small (the PDF analyzer alone is ~800 KB). Keep both
/// files in sync with `route_screens.dart`.
Widget scanScreen() =>
    DeferredPage(load: scan.loadLibrary, builder: () => scan.ScanPage());
Widget syncScreen() =>
    DeferredPage(load: sync.loadLibrary, builder: () => sync.SyncPage());
Widget compareScreen() => DeferredPage(
  load: compare.loadLibrary,
  builder: () => compare.ComparePage(),
);
Widget attendanceScreen() => DeferredPage(
  load: attendance.loadLibrary,
  builder: () => attendance.AttendancePage(),
);
Widget focusScreen() =>
    DeferredPage(load: focus.loadLibrary, builder: () => focus.FocusPage());
Widget breaksScreen() =>
    DeferredPage(load: breaks.loadLibrary, builder: () => breaks.BreaksPage());
Widget notesScreen() =>
    DeferredPage(load: notes.loadLibrary, builder: () => notes.NotesPage());
Widget groupsScreen() =>
    DeferredPage(load: groups.loadLibrary, builder: () => groups.GroupsPage());
Widget gradesScreen() =>
    DeferredPage(load: grades.loadLibrary, builder: () => grades.GradesPage());
Widget schedulePdfImportScreen() => DeferredPage(
  load: schedule_import.loadLibrary,
  builder: () => schedule_import.SchedulePdfImportPage(),
);
