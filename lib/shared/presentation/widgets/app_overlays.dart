// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';

/// A standard confirmation dialog. Actions are supplied by the caller.
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.title,
    required this.body,
    required this.actions,
    super.key,
  });
  final String title;
  final Widget body;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return AlertDialog(
      backgroundColor: t.color.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radius.lg),
      ),
      title: Text(title, style: t.text.headingM),
      content: body,
      actions: actions,
    );
  }
}

/// A bottom sheet with scrollable body, close action and optional pinned footer.
class AppSheet extends StatelessWidget {
  const AppSheet({
    required this.title,
    required this.closeLabel,
    required this.body,
    this.footer,
    super.key,
  });
  final String title, closeLabel;
  final Widget body;
  final Widget? footer;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.all(t.space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: t.text.headingM)),
                AppIconButton(
                  icon: Icons.close,
                  label: closeLabel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Flexible(child: SingleChildScrollView(child: body)),
            ?footer,
          ],
        ),
      ),
    );
  }
}

enum AppSnackbarKind { success, info, error }

/// Builds feedback with an optional action, such as undo.
abstract final class AppSnackbar {
  static SnackBar build(
    BuildContext context, {
    required String message,
    AppSnackbarKind kind = AppSnackbarKind.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final color = switch (kind) {
      AppSnackbarKind.success => t.color.success,
      AppSnackbarKind.info => t.color.info,
      AppSnackbarKind.error => t.color.error,
    };
    return SnackBar(
      content: Text(
        message,
        style: t.text.bodyM.copyWith(color: t.color.textPrimary),
      ),
      backgroundColor: t.color.surfaceRaised,
      showCloseIcon: true,
      action: actionLabel != null && onAction != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: color,
              onPressed: onAction,
            )
          : null,
    );
  }
}
