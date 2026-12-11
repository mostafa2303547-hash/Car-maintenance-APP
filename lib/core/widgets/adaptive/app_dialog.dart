import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show TextInputFormatter;

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'app_text_field.dart';
import 'glass.dart';
import 'platform.dart';

/// One button of an adaptive dialog.
class _DialogAction {
  const _DialogAction(this.label, this.onPressed, {this.kind = _Kind.plain});

  final String label;
  final VoidCallback onPressed;
  final _Kind kind;
}

enum _Kind { plain, main, destructive }

/// - iOS 26: a centred glass alert, radius 28, capsules side by side.
/// - Android 12+: a `surfaceHigh` dialog, radius 28, text buttons at the
///   end.
class _AdaptiveAlert extends StatelessWidget {
  const _AdaptiveAlert({
    required this.title,
    this.message,
    this.content,
    this.icon,
    required this.actions,
  });

  /// Shown above the title, such as the app icon in About.
  final Widget? icon;
  final String title;
  final String? message;
  final Widget? content;
  final List<_DialogAction> actions;

  static const _maxWidth = 320.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    if (!context.isCupertino) {
      return AlertDialog(
        icon: icon,
        backgroundColor: c.surfaceHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        title: Text(title),
        content: content ?? (message == null ? null : Text(message!)),
        actions: [
          for (final action in actions)
            TextButton(
              style: action.kind == _Kind.destructive
                  ? TextButton.styleFrom(foregroundColor: c.danger)
                  : null,
              onPressed: action.onPressed,
              child: Text(action.label),
            ),
        ],
      );
    }

    ButtonStyle capsule(Color background, Color foreground) =>
        FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size.fromHeight(AppSize.touchIos),
          textStyle: AppText.iosLink,
          shape: const StadiumBorder(),
        );
    return Center(
      child: SingleChildScrollView(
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (icon != null) ...[
                    Center(child: icon),
                    const SizedBox(height: AppSpace.s4),
                  ],
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: AppSpace.s2),
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                    ),
                  ],
                  if (content != null) ...[
                    const SizedBox(height: AppSpace.s4),
                    content!,
                  ],
                  const SizedBox(height: AppSpace.s6),
                  Row(
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpace.s3),
                        Expanded(
                          child: FilledButton(
                            style: switch (actions[i].kind) {
                              _Kind.plain => capsule(c.glassSelect, c.ink),
                              _Kind.main => capsule(c.brand, c.onBrand),
                              _Kind.destructive => capsule(
                                c.dangerSoft,
                                c.danger,
                              ),
                            },
                            onPressed: actions[i].onPressed,
                            child: Text(
                              actions[i].label,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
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

/// Asks the user to confirm, usually before deleting something. Returns
/// true only when they pick [confirmLabel]. When [destructive], the confirm
/// action is red. Cancel is never the filled one.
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
    builder: (dialogContext) => _AdaptiveAlert(
      title: title,
      message: message,
      actions: [
        _DialogAction(cancel, () => Navigator.pop(dialogContext, false)),
        _DialogAction(
          confirmLabel,
          () => Navigator.pop(dialogContext, true),
          kind: destructive ? _Kind.destructive : _Kind.main,
        ),
      ],
    ),
  );
  return result ?? false;
}

/// A message with one OK button (About, errors that block). [content]
/// goes under the message, such as the logo and version in About.
Future<void> showAppMessageDialog(
  BuildContext context, {
  required String title,
  String? message,
  Widget? content,
  Widget? icon,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (dialogContext) => _AdaptiveAlert(
      icon: icon,
      title: title,
      message: message,
      content: content,
      actions: [
        _DialogAction(
          MaterialLocalizations.of(dialogContext).okButtonLabel,
          () => Navigator.pop(dialogContext),
          kind: _Kind.main,
        ),
      ],
    ),
  );
}

/// Edits one value in a dialog. [onSave] gets the text and returns an
/// error message to show under the field, or null to close. Returns true
/// when saved.
Future<bool> showAppTextDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String saveLabel,
  required String? Function(String text) onSave,
  String initialValue = '',
  String? helperText,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  TextCapitalization textCapitalization = TextCapitalization.none,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (_) => _TextDialog(
      title: title,
      label: label,
      saveLabel: saveLabel,
      onSave: onSave,
      initialValue: initialValue,
      helperText: helperText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
    ),
  );
  return result ?? false;
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.saveLabel,
    required this.onSave,
    required this.initialValue,
    this.helperText,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
  });

  final String title;
  final String label;
  final String saveLabel;
  final String? Function(String text) onSave;
  final String initialValue;
  final String? helperText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initialValue);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// True once saved: a second tap while the dialog closes must not save
  /// again or close the screen under it.
  bool _saved = false;

  void _save() {
    if (_saved) return;
    final error = widget.onSave(_text.text);
    if (error == null) {
      _saved = true;
      Navigator.pop(context, true);
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AdaptiveAlert(
      title: widget.title,
      content: AppTextField(
        controller: _text,
        label: widget.label,
        helperText: widget.helperText,
        errorText: _error,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        textCapitalization: widget.textCapitalization,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        _DialogAction(
          MaterialLocalizations.of(context).cancelButtonLabel,
          () => Navigator.pop(context, false),
        ),
        _DialogAction(widget.saveLabel, _save, kind: _Kind.main),
      ],
    );
  }
}
