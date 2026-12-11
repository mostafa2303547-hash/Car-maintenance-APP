import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show TextInputFormatter;

import '../../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'platform.dart';

/// The app's text field. Labels, helper and error text are the same on both
/// platforms; only the container changes:
/// - iOS 26: filled `surfaceHigh`, label above (13/600 `inkMuted`), 2px
///   `focusRing` when focused, 2px `danger` and a message on error.
/// - Android 12+: outlined `lineStrong` 1px with a floating label, 2px
///   `brandText` when focused, `danger` border, trailing alert icon and a
///   message on error.
///
/// [nextFocus] makes the keyboard's Next key move there; the last field
/// passes [onSubmitted] with [TextInputAction.done] instead.
/// [onFocusLost] runs when the user leaves the field, to validate it.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.errorText,
    this.helperText,
    this.hintText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.nextFocus,
    this.onSubmitted,
    this.onFocusLost,
    this.autofillHints,
    this.obscurable = false,
    this.autocorrect = true,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
    this.inputFormatters,
    this.suffixText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final String? helperText;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFocusLost;
  final Iterable<String>? autofillHints;

  /// A password: hidden, with a show/hide eye button.
  final bool obscurable;
  final bool autocorrect;
  final TextCapitalization textCapitalization;

  /// Shown but not editable (muted text, no focus).
  final bool readOnly;

  /// Limits what can be typed, such as digits only.
  final List<TextInputFormatter>? inputFormatters;

  /// A unit after the value, such as "km".
  final String? suffixText;

  /// Runs on every change of the text.
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _ownFocus;
  bool _obscured = true;
  bool _hadFocus = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocusChange);
      _focus.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    final hasFocus = _focus.hasFocus;
    if (_hadFocus && !hasFocus) widget.onFocusLost?.call();
    _hadFocus = hasFocus;
  }

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    final c = context.colors;
    final hasError = widget.errorText != null;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: width == 0
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    );

    final eye = widget.obscurable ? _eyeButton(context) : null;
    final Widget? suffix;
    if (ios) {
      suffix = eye;
    } else {
      final alert = hasError
          ? Icon(Icons.error_rounded, color: c.danger, size: AppSize.icon)
          : null;
      suffix = (eye != null && alert != null)
          ? Row(mainAxisSize: MainAxisSize.min, children: [alert, eye])
          : eye ??
                (alert == null
                    ? null
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: AppSpace.s3,
                        ),
                        child: alert,
                      ));
    }

    final decoration = InputDecoration(
      labelText: ios ? null : widget.label,
      // Android: the label always sits on the border, the hint inside.
      floatingLabelBehavior: ios ? null : FloatingLabelBehavior.always,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      suffixIcon: suffix,
      suffixText: widget.suffixText,
      filled: ios,
      fillColor: ios ? c.surfaceHigh : null,
      contentPadding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpace.s4,
        vertical: ios ? 13 : AppSpace.s4,
      ),
      border: ios ? border(c.line, 0) : border(c.lineStrong, 1),
      enabledBorder: ios ? border(c.line, 0) : border(c.lineStrong, 1),
      focusedBorder: ios ? border(c.focusRing, 2) : border(c.brandText, 2),
      errorBorder: border(c.danger, 2),
      focusedErrorBorder: border(c.danger, 2),
    );

    final field = TextField(
      controller: widget.controller,
      focusNode: _focus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      autocorrect: widget.obscurable ? false : widget.autocorrect,
      enableSuggestions: !widget.obscurable,
      obscureText: widget.obscurable && _obscured,
      textCapitalization: widget.textCapitalization,
      readOnly: widget.readOnly,
      canRequestFocus: !widget.readOnly,
      style: (ios ? AppText.iosBody : Theme.of(context).textTheme.bodyLarge)
          ?.copyWith(color: widget.readOnly ? c.inkMuted : c.ink),
      onEditingComplete: widget.nextFocus == null
          ? null
          : () => widget.nextFocus!.requestFocus(),
      onSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      inputFormatters: widget.inputFormatters,
      decoration: decoration,
    );

    if (!ios) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.s4,
          ),
          child: ExcludeSemantics(
            child: Text(
              widget.label,
              style: AppText.iosFieldLabel.copyWith(color: c.inkMuted),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(label: widget.label, child: field),
      ],
    );
  }

  Widget _eyeButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      tooltip: _obscured ? l10n.showPassword : l10n.hidePassword,
      icon: Icon(
        _obscured ? Icons.visibility_rounded : Icons.visibility_off_rounded,
        color: context.colors.inkMuted,
      ),
      onPressed: () => setState(() => _obscured = !_obscured),
    );
  }
}
