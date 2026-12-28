import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/app/theme/study_board_theme.dart';
import 'package:studyboard/core/widgets/deferred_page.dart';
import 'package:studyboard/l10n/generated/app_localizations.dart';

Widget _host(DeferredPage page) {
  return MaterialApp(
    theme: StudyBoardTheme.dark,
    locale: const Locale('es'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: page),
  );
}

void main() {
  testWidgets('shows a loader until the deferred library is ready', (
    tester,
  ) async {
    final completer = Completer<void>();
    var builds = 0;

    await tester.pumpWidget(
      _host(
        DeferredPage(
          load: () => completer.future,
          builder: () {
            builds += 1;
            return const Text('Pantalla diferida');
          },
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Pantalla diferida'), findsNothing);
    expect(builds, 0);

    completer.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Pantalla diferida'), findsOneWidget);
    expect(builds, 1);
  });

  testWidgets('offers a retry when the chunk fails to load', (tester) async {
    var attempts = 0;

    await tester.pumpWidget(
      _host(
        DeferredPage(
          load: () async {
            attempts += 1;
            if (attempts == 1) throw StateError('network down');
          },
          builder: () => const Text('Pantalla recuperada'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No se pudo cargar esta pantalla'),
      findsOneWidget,
    );
    expect(find.text('Pantalla recuperada'), findsNothing);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Pantalla recuperada'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
  });
}
