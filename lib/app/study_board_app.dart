import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/preferences/app_preferences.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_scroll_behavior.dart';
import 'router.dart';
import 'theme/study_board_theme.dart';

/// Root widget: wires localization, theming, preferences, and routing.
class StudyBoardApp extends ConsumerWidget {
  const StudyBoardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(appPreferencesProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: router,
      scrollBehavior: const AppScrollBehavior(),
      theme: StudyBoardTheme.light,
      darkTheme: StudyBoardTheme.dark,
      themeMode: preferences.themeMode.themeMode,
      locale: preferences.language.locale,
      // Material/Cupertino delegates come from material_ui and cupertino_ui
      // so localized Material widgets resolve against this Flutter version.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      themeAnimationDuration: const Duration(milliseconds: 200),
    );
  }
}
