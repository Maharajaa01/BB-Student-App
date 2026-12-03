import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../api/api_exception.dart';

extension ContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ThemeData get theme => Theme.of(this);
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
  AppColors get appColors => AppColors.of(this);
  /// Design tokens; falls back to the stock palette outside the app theme.
  AppPalette get palette =>
      Theme.of(this).extension<AppColors>()?.palette ?? AppPalette.of(Theme.of(this).brightness);

  void showSnack(String message, {bool error = false}) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// The text to show a parent for any error.
  String errorText(Object? error) {
    final l = l10n;
    if (error is ApiException) {
      final server = error.message;
      switch (error.kind) {
        case ApiErrorKind.network:
          return l.errorOffline;
        case ApiErrorKind.server:
        case ApiErrorKind.unknown:
        case ApiErrorKind.cancelled:
          return server ?? l.errorGeneric;
        case ApiErrorKind.unauthorized:
          return server ?? l.errorSignedOut;
        case ApiErrorKind.forbidden:
          return server ?? l.errorNotLinked;
        case ApiErrorKind.notFound:
          return server ?? l.errorNotFound;
        case ApiErrorKind.rateLimited:
          return server ?? l.errorTooMany;
        case ApiErrorKind.validation:
          return server ?? l.errorGeneric;
      }
    }
    return l.errorGeneric;
  }
}

/// Platform-appropriate confirm dialog (Cupertino on iOS).
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: Text(message),
      actions: [
        adaptiveAction(
          context: ctx,
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(ctx.l10n.cancel),
        ),
        adaptiveAction(
          context: ctx,
          onPressed: () => Navigator.of(ctx).pop(true),
          destructive: destructive,
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

Widget adaptiveAction({
  required BuildContext context,
  required VoidCallback onPressed,
  required Widget child,
  bool destructive = false,
}) {
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    return CupertinoDialogAction(onPressed: onPressed, isDestructiveAction: destructive, child: child);
  }
  final style = destructive ? TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error) : null;
  return TextButton(onPressed: onPressed, style: style, child: child);
}
