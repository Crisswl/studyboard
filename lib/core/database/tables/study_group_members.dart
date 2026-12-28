import 'package:drift/drift.dart';

import 'study_groups.dart';

/// A person in a local study group. Contact data is optional and stays local.
@DataClassName('StudyGroupMemberRow')
class StudyGroupMembers extends Table {
  TextColumn get id => text()();
  TextColumn get groupId =>
      text().references(StudyGroups, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get contact => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
