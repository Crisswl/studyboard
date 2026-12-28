import 'package:material_ui/material_ui.dart';

import '../../app/theme/study_board_colors.dart';
import '../../l10n/generated/app_localizations.dart';

extension BuildContextX on BuildContext {
  StudyBoardColors get colors =>
      Theme.of(this).extension<StudyBoardColors>() ?? StudyBoardColors.dark;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  String get languageCode => Localizations.localeOf(this).languageCode;
}
