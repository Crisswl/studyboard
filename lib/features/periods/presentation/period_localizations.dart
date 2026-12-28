import '../../../l10n/generated/app_localizations.dart';
import '../domain/academic_period.dart';

String periodKindLabel(AppLocalizations l10n, AcademicPeriodKind kind) {
  return switch (kind) {
    AcademicPeriodKind.schoolYear => l10n.periodKindSchoolYear,
    AcademicPeriodKind.semester => l10n.periodKindSemester,
    AcademicPeriodKind.trimester => l10n.periodKindTrimester,
    AcademicPeriodKind.quarter => l10n.periodKindQuarter,
    AcademicPeriodKind.other => l10n.periodKindOther,
  };
}

String periodKindBadgeLabel(AppLocalizations l10n, AcademicPeriodKind kind) {
  return switch (kind) {
    AcademicPeriodKind.schoolYear => l10n.periodKindSchoolYear,
    AcademicPeriodKind.semester => l10n.periodKindSemester,
    AcademicPeriodKind.trimester => l10n.periodKindTrimester,
    AcademicPeriodKind.quarter => l10n.periodKindQuarter,
    AcademicPeriodKind.other => l10n.periodKindOther,
  };
}
