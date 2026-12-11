import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../password_strength.dart';

/// The bar under the Password field on sign up: four segments, the level
/// word, the checklist of required kinds of character (ticked when
/// present) and a tip to make it longer.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({
    super.key,
    required this.result,
    this.flagMissing = false,
  });

  final PasswordStrengthResult result;

  /// Shows the kinds still missing in the error colour.
  final bool flagMissing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final level = result.strength.index;
    final (color, word) = switch (result.strength) {
      PasswordStrength.weak => (colors.danger, l10n.passwordStrengthWeak),
      PasswordStrength.fair => (colors.warn, l10n.passwordStrengthFair),
      PasswordStrength.good => (colors.brandText, l10n.passwordStrengthGood),
      PasswordStrength.strong => (colors.ok, l10n.passwordStrengthStrong),
    };
    final kinds = {
      PasswordCharKind.uppercase: l10n.passwordMixUppercase,
      PasswordCharKind.lowercase: l10n.passwordMixLowercase,
      PasswordCharKind.number: l10n.passwordMixNumber,
      PasswordCharKind.symbol: l10n.passwordMixSymbol,
    };

    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpace.s1,
        end: AppSpace.s1,
        top: AppSpace.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.passwordStrengthLabel,
            value: word,
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpace.s1),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: AppSpace.s1,
                      decoration: BoxDecoration(
                        color: i <= level ? color : colors.line,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: AppSpace.s3),
                Text(word, style: text.labelMedium?.copyWith(color: color)),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s2),
          Text(
            l10n.passwordMixTip,
            style: text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.s1),
          Wrap(
            spacing: AppSpace.s3,
            runSpacing: AppSpace.s1,
            children: [
              for (final MapEntry(key: kind, value: label) in kinds.entries)
                _MixItem(
                  label: label,
                  done: result.kinds.contains(kind),
                  flag: flagMissing,
                ),
            ],
          ),
          if (result.suggestLonger) ...[
            const SizedBox(height: AppSpace.s1),
            Text(
              l10n.passwordLongerTip(kStrongPasswordLength),
              style: text.bodySmall?.copyWith(color: colors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _MixItem extends StatelessWidget {
  const _MixItem({required this.label, required this.done, required this.flag});

  final String label;
  final bool done;
  final bool flag;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = done
        ? colors.ok
        : flag
        ? colors.danger
        : colors.inkMuted;
    return Semantics(
      checked: done,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: AppSize.iconSmall,
            color: color,
          ),
          const SizedBox(width: AppSpace.s1),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: done ? colors.ink : color),
          ),
        ],
      ),
    );
  }
}
