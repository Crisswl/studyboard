import 'study_group.dart';

enum StudyGroupValidationError {
  emptyName,
  nameTooLong,
  duplicateName,
  subjectMissing,
  emptyMemberName,
  memberNameTooLong,
  memberContactTooLong,
}

class StudyGroupValidationException implements Exception {
  const StudyGroupValidationException(this.error);

  final StudyGroupValidationError error;

  @override
  String toString() => 'StudyGroupValidationException($error)';
}

abstract interface class StudyGroupRepository {
  Stream<List<StudyGroup>> watchForPeriod(String periodId);

  Future<String> createGroup({
    required String periodId,
    String? subjectId,
    required String name,
    String? description,
    String? meetingNote,
    required int color,
  });

  Future<void> updateGroup({
    required String id,
    String? subjectId,
    required String name,
    String? description,
    String? meetingNote,
    required int color,
  });

  /// Soft-deletes the group and all of its members.
  Future<void> deleteGroup(String id);

  Future<String> addMember({
    required String groupId,
    required String name,
    String? contact,
  });

  Future<void> removeMember(String id);
}
