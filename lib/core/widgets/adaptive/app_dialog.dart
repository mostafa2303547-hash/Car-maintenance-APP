import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'glass.dart';
import 'platform.dart';

/// Asks the user to confirm, usually before deleting something. Returns
/// true only when they pick [confirmLabel].
/// - iOS 26: a centred glass alert with two capsules side by side.
/// - Android 12+: a `surfaceHigh` dialog with text buttons at the end.
///
/// When [destructive], the confirm action is red. Cancel is never the
/// filled one.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final cancel =
      cancelLabel ?? MaterialLocalizations.of(context).cancelButtonLabel;
  final result = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (dialogContext) => context.isCupertino
        ? _GlassAlert(
            title: title,
            message: message,
            confirmLabel: confirmLabel,
            cancelLabel: cancel,
            destructive: destructive,
          )
        : _MaterialAlert(
            title: title,
            message: message,
            confirmLabel: confirmLabel,
            cancelLabel: cancel,
            destructive: destructive,
          ),
  );
  return result ?? false;
}

class _MaterialAlert extends StatelessWidget {
  const _MaterialAlert({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AlertDialog(
      backgroundColor: c.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel),
        ),
        TextButton(
          style: destructive
              ? TextButton.styleFrom(foregroundColor: c.danger)
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

class _GlassAlert extends StatelessWidget {
  const _GlassAlert({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  static const _maxWidth = 320.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    ButtonStyle capsule(Color background, Color foreground) =>
        FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size.fromHeight(AppSize.touchIos),
          textStyle: AppText.iosLink,
          shape: const StadiumBorder(),
        );
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Material(
            type: MaterialType.transparency,
            child: GlassSurface(
              strong: true,
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              padding: const EdgeInsetsDirectional.all(AppSpace.s6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: AppSpace.s2),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                  ),
                  const SizedBox(height: AppSpace.s6),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: capsule(c.glassSelect, c.ink),
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(cancelLabel),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: FilledButton(
                          style: destructive
                              ? capsule(c.dangerSoft, c.danger)
                              : capsule(c.brand, c.onBrand),
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(confirmLabel),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
