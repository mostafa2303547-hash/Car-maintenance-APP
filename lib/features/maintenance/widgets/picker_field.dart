import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';

/// A field that opens a picker (a sheet or a date picker) instead of the
/// keyboard. Looks like AppTextField on each platform: label above and a
/// filled box on iOS, outlined with the label on the border on Android.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
    this.trailingIcon = Icons.expand_more_rounded,
    this.errorText,
  });

  final String label;

  /// The chosen value; null shows an empty field.
  final String? value;
  final VoidCallback onTap;
  final Widget? leading;
  final IconData trailingIcon;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    final c = context.colors;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: width == 0
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    );
    final decoration = InputDecoration(
      labelText: ios ? null : label,
      floatingLabelBehavior: ios ? null : FloatingLabelBehavior.always,
      errorText: errorText,
      filled: ios,
      fillColor: ios ? c.surfaceHigh : null,
      prefixIcon: leading,
      suffixIcon: Icon(trailingIcon, color: c.inkMuted),
      contentPadding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpace.s4,
        vertical: ios ? 13 : AppSpace.s4,
      ),
      border: ios ? border(c.line, 0) : border(c.lineStrong, 1),
      enabledBorder: ios ? border(c.line, 0) : border(c.lineStrong, 1),
      errorBorder: border(c.danger, 2),
    );
    final field = Semantics(
      button: true,
      label: label,
      value: value,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InputDecorator(
          isEmpty: value == null,
          decoration: decoration,
          child: ExcludeSemantics(
            child: Text(
              value ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (ios
                          ? AppText.iosBody
                          : Theme.of(context).textTheme.bodyLarge)
                      ?.copyWith(color: c.ink),
            ),
          ),
        ),
      ),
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
              label,
              style: AppText.iosFieldLabel.copyWith(color: c.inkMuted),
            ),
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}
