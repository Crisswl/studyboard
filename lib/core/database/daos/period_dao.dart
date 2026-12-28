import 'package:drift/drift.dart';

import '../app_database.dart';
import '../database_exceptions.dart';
import '../tables/academic_periods.dart';
import '../tables/subjects.dart';

part 'period_dao.g.dart';

@DriftAccessor(tables: [AcademicPeriods, Subjects])
class PeriodDao extends DatabaseAccessor<AppDatabase> with _$PeriodDaoMixin {
  PeriodDao(super.db);

  Stream<List<AcademicPeriodRow>> watchAllPeriods() {
    final query = select(academicPeriods)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.isActive),
        (t) => OrderingTerm.desc(t.startDate),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch();
  }

  Stream<AcademicPeriodRow?> watchActivePeriod() {
    final query = select(academicPeriods)
      ..where((t) => t.deletedAt.isNull() & t.isActive.equals(true))
      ..limit(1);
    return query.watchSingleOrNull();
  }

  Future<AcademicPeriodRow?> getById(String id) {
    final query = select(academicPeriods)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  Future<List<AcademicPeriodRow>> getAllPeriods() {
    final query = select(academicPeriods)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.isActive),
        (t) => OrderingTerm.desc(t.startDate),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.get();
  }

  Future<AcademicPeriodRow?> findByName(
    String name, {
    String? excludingId,
  }) async {
    final normalized = name.trim().toLowerCase();
    final rows = await (select(
      academicPeriods,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in rows) {
      if (excludingId != null && row.id == excludingId) continue;
      if (row.name.trim().toLowerCase() == normalized) return row;
    }
    return null;
  }

  /// Inserts a period. It becomes active when [activate] is true or when there
  /// is no other active period yet. Activating a new one deactivates the
  /// previous one in the same transaction.
  Future<void> insertPeriod(
    AcademicPeriodsCompanion period, {
    required bool activate,
    required int now,
  }) async {
    await transaction(() async {
      final hasActive = await _hasActivePeriod();
      final shouldActivate = activate || !hasActive;
      if (shouldActivate) await _clearActive(now);
      await into(academicPeriods)
          .insert(period.copyWith(isActive: Value(shouldActivate)));
    });
  }

  Future<void> updatePeriod(String id, AcademicPeriodsCompanion changes) async {
    final affected = await (update(
      academicPeriods,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(changes);
    if (affected == 0) throw const PeriodNotFoundException();
  }

  Future<void> setActive(String id, int now) async {
    await transaction(() async {
      await _clearActive(now);
      final affected =
          await (update(
            academicPeriods,
          )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
            AcademicPeriodsCompanion(
              isActive: const Value(true),
              updatedAt: Value(now),
            ),
          );
      if (affected == 0) throw const PeriodNotFoundException();
    });
  }

  Future<int> countSubjects(String periodId) async {
    final count = subjects.id.count();
    final query = selectOnly(subjects)
      ..addColumns([count])
      ..where(subjects.periodId.equals(periodId) & subjects.deletedAt.isNull());
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// Soft-deletes a period. Periods with live subjects cannot be deleted. If
  /// the deleted period was active, the most recent remaining period becomes
  /// active automatically.
  Future<void> softDelete(String id, int now) async {
    await transaction(() async {
      final row = await getById(id);
      if (row == null) throw const PeriodNotFoundException();

      if (await countSubjects(id) > 0) {
        throw const PeriodHasSubjectsException();
      }

      await (update(academicPeriods)..where((t) => t.id.equals(id))).write(
        AcademicPeriodsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isActive: const Value(false),
        ),
      );

      if (row.isActive) {
        final next =
            await (select(academicPeriods)
                  ..where((t) => t.deletedAt.isNull() & t.id.equals(id).not())
                  ..orderBy([
                    (t) => OrderingTerm.desc(t.startDate),
                    (t) => OrderingTerm.desc(t.createdAt),
                  ])
                  ..limit(1))
                .getSingleOrNull();
        if (next != null) {
          await (update(
            academicPeriods,
          )..where((t) => t.id.equals(next.id))).write(
            AcademicPeriodsCompanion(
              isActive: const Value(true),
              updatedAt: Value(now),
            ),
          );
        }
      }
    });
  }

  Future<bool> _hasActivePeriod() async {
    final query = select(academicPeriods)
      ..where((t) => t.deletedAt.isNull() & t.isActive.equals(true))
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  Future<void> _clearActive(int now) async {
    await (update(
      academicPeriods,
    )..where((t) => t.deletedAt.isNull() & t.isActive.equals(true))).write(
      AcademicPeriodsCompanion(
        isActive: const Value(false),
        updatedAt: Value(now),
      ),
    );
  }
}
