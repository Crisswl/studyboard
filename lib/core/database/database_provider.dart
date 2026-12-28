import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The single local SQLite database used by the app.
///
/// Tests override this provider with [AppDatabase.forTesting] wrapping an
/// in-memory executor.
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
});
