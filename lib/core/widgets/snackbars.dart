import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';
import 'app_icons.dart';

/// Shows a floating message replacing any snackbar currently on screen.
///
/// Errors stay on screen longer and use the theme's danger color with a
/// warning icon so failures are easy to tell apart from confirmations.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final c = context.colors;
  final onError = Theme.of(context).colorScheme.onError;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? c.danger : null,
        content: Row(
          children: [
            if (isError) ...[
              Icon(AppIconsRegular.warningCircle, size: 18, color: onError),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                message,
                style: isError
                    ? TextStyle(color: onError, fontWeight: FontWeight.w500)
                    : null,
              ),
            ),
          ],
        ),
        duration: Duration(seconds: isError ? 5 : 2),
      ),
    );
}
