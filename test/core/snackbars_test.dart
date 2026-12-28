import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/app/theme/study_board_colors.dart';
import 'package:studyboard/app/theme/study_board_theme.dart';
import 'package:studyboard/core/widgets/app_icons.dart';
import 'package:studyboard/core/widgets/snackbars.dart';

Widget _host({Key? hostKey = const Key('snackbar-host')}) {
  return MaterialApp(
    key: hostKey,
    theme: StudyBoardTheme.dark,
    home: Scaffold(
      body: Builder(
        builder: (context) => Column(
          children: [
            TextButton(
              key: const Key('show-info'),
              onPressed: () => showAppSnackBar(context, 'Guardado'),
              child: const Text('info'),
            ),
            TextButton(
              key: const Key('show-error'),
              onPressed: () =>
                  showAppSnackBar(context, 'No se pudo guardar', isError: true),
              child: const Text('error'),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('info snackbars show the message without an error icon', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.byKey(const Key('show-info')));
    await tester.pump();

    expect(find.text('Guardado'), findsOneWidget);
    expect(find.byIcon(AppIconsRegular.warningCircle), findsNothing);
    final snack = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snack.backgroundColor, isNull);
  });

  testWidgets('error snackbars use the danger color, icon, and stay longer', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    final context = tester.element(find.byKey(const Key('show-info')));
    final colors = Theme.of(context).extension<StudyBoardColors>();
    expect(colors, isNotNull);

    await tester.tap(find.byKey(const Key('show-error')));
    await tester.pump();

    expect(find.text('No se pudo guardar'), findsOneWidget);
    expect(find.byIcon(AppIconsRegular.warningCircle), findsOneWidget);
    final snack = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snack.backgroundColor, colors!.danger);
    expect(snack.duration, const Duration(seconds: 5));
    final text = tester.widget<Text>(find.text('No se pudo guardar'));
    expect(text.style?.color, Theme.of(context).colorScheme.onError);
  });
}
