import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_exceptions.dart';
import '../domain/study_group.dart';
import '../domain/study_group_repository.dart';

class StudyGroupRepositoryImpl implements StudyGroupRepository {
  StudyGroupRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<StudyGroup>> watchForPeriod(String periodId) {
    final query =
        _db.select(_db.studyGroups).join([
            leftOuterJoin(
              _db.studyGroupMembers,
              _db.studyGroups.id.equalsExp(_db.studyGroupMembers.groupId) &
                  _db.studyGroupMembers.deletedAt.isNull(),
            ),
          ])
          ..where(
            _db.studyGroups.periodId.equals(periodId) &
                _db.studyGroups.deletedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.asc(_db.studyGroups.name),
            OrderingTerm.asc(_db.studyGroupMembers.name),
          ]);
    return query.watch().map((rows) {
      final builders = <String, _GroupBuilder>{};
      for (final row in rows) {
        final group = row.readTable(_db.studyGroups);
        final builder = builders.putIfAbsent(
          group.id,
          () => _GroupBuilder(group),
        );
        final member = row.readTableOrNull(_db.studyGroupMembers);
        if (member != null) builder.members.add(_mapMember(member));
      }
      final groups = builders.values
          .map((builder) => _mapGroup(builder.group, builder.members))
          .toList(growable: false);
      groups.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return groups;
    });
  }

  @override
  Future<String> createGroup({
    required String periodId,
    String? subjectId,
    required String name,
    String? description,
    String? meetingNote,
    required int color,
  }) async {
    final normalized = _validateName(name);
    if (await _findByName(periodId, normalized) != null) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.duplicateName,
      );
    }
    final normalizedSubjectId = _normalizeOptional(subjectId);
    await _validateSubject(periodId, normalizedSubjectId);
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final id = _uuid.v7();
    await _db
        .into(_db.studyGroups)
        .insert(
          StudyGroupsCompanion.insert(
            id: id,
            periodId: periodId,
            subjectId: Value(normalizedSubjectId),
            name: normalized,
            description: Value(_normalizeOptional(description)),
            meetingNote: Value(_normalizeOptional(meetingNote)),
            color: color,
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    return id;
  }

  @override
  Future<void> updateGroup({
    required String id,
    String? subjectId,
    required String name,
    String? description,
    String? meetingNote,
    required int color,
  }) async {
    final normalized = _validateName(name);
    final row = await _getGroupRow(id);
    if (await _findByName(row.periodId, normalized, excludingId: id) != null) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.duplicateName,
      );
    }
    final normalizedSubjectId = _normalizeOptional(subjectId);
    await _validateSubject(row.periodId, normalizedSubjectId);
    final affected =
        await (_db.update(
          _db.studyGroups,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          StudyGroupsCompanion(
            subjectId: Value(normalizedSubjectId),
            name: Value(normalized),
            description: Value(_normalizeOptional(description)),
            meetingNote: Value(_normalizeOptional(meetingNote)),
            color: Value(color),
            updatedAt: Value(_now().toUtc().millisecondsSinceEpoch),
          ),
        );
    if (affected == 0) throw const StudyGroupNotFoundException();
  }

  @override
  Future<void> deleteGroup(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final affected =
          await (_db.update(
            _db.studyGroups,
          )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
            StudyGroupsCompanion(
              deletedAt: Value(nowMs),
              updatedAt: Value(nowMs),
            ),
          );
      if (affected == 0) throw const StudyGroupNotFoundException();
      await (_db.update(
        _db.studyGroupMembers,
      )..where((t) => t.groupId.equals(id) & t.deletedAt.isNull())).write(
        StudyGroupMembersCompanion(
          deletedAt: Value(nowMs),
          updatedAt: Value(nowMs),
        ),
      );
    });
  }

  @override
  Future<String> addMember({
    required String groupId,
    required String name,
    String? contact,
  }) async {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.emptyMemberName,
      );
    }
    if (normalized.length > 80) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.memberNameTooLong,
      );
    }
    final normalizedContact = _normalizeOptional(contact);
    if (normalizedContact != null && normalizedContact.length > 120) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.memberContactTooLong,
      );
    }
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final id = _uuid.v7();
    await _db.transaction(() async {
      await _getGroupRow(groupId);
      await _db
          .into(_db.studyGroupMembers)
          .insert(
            StudyGroupMembersCompanion.insert(
              id: id,
              groupId: groupId,
              name: normalized,
              contact: Value(normalizedContact),
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );
    });
    return id;
  }

  @override
  Future<void> removeMember(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final affected =
        await (_db.update(
          _db.studyGroupMembers,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          StudyGroupMembersCompanion(
            deletedAt: Value(nowMs),
            updatedAt: Value(nowMs),
          ),
        );
    if (affected == 0) throw const StudyGroupMemberNotFoundException();
  }

  String _validateName(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.emptyName,
      );
    }
    if (normalized.length > 80) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.nameTooLong,
      );
    }
    return normalized;
  }

  Future<void> _validateSubject(String periodId, String? subjectId) async {
    if (subjectId == null) return;
    final subject =
        await (_db.select(_db.subjects)
              ..where(
                (t) =>
                    t.id.equals(subjectId) &
                    t.periodId.equals(periodId) &
                    t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (subject == null) {
      throw const StudyGroupValidationException(
        StudyGroupValidationError.subjectMissing,
      );
    }
  }

  Future<StudyGroupRow> _getGroupRow(String id) async {
    final row = await (_db.select(
      _db.studyGroups,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    if (row == null) throw const StudyGroupNotFoundException();
    return row;
  }

  Future<StudyGroupRow?> _findByName(
    String periodId,
    String name, {
    String? excludingId,
  }) async {
    final rows = await (_db.select(
      _db.studyGroups,
    )..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull())).get();
    final normalized = name.trim().toLowerCase();
    for (final row in rows) {
      if (excludingId != null && row.id == excludingId) continue;
      if (row.name.trim().toLowerCase() == normalized) return row;
    }
    return null;
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  StudyGroup _mapGroup(StudyGroupRow row, List<StudyGroupMember> members) {
    return StudyGroup(
      id: row.id,
      periodId: row.periodId,
      subjectId: row.subjectId,
      name: row.name,
      description: row.description,
      meetingNote: row.meetingNote,
      color: row.color,
      members: List.unmodifiable(members),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  StudyGroupMember _mapMember(StudyGroupMemberRow row) {
    return StudyGroupMember(
      id: row.id,
      groupId: row.groupId,
      name: row.name,
      contact: row.contact,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }
}

class _GroupBuilder {
  _GroupBuilder(this.group);

  final StudyGroupRow group;
  final List<StudyGroupMember> members = [];
}
