import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/scan_controller.dart';
import '../widgets/scan_messages.dart';

/// The number read from the photo, which the user can correct, or an empty
/// field for "Type it manually". Pushed by [ScanView] with its
/// [ScanController]; pops with true once the reading is saved.
class ConfirmReadingView extends StatefulWidget {
  const ConfirmReadingView({super.key});

  @override
  State<ConfirmReadingView> createState() => _ConfirmReadingViewState();
}

class _ConfirmReadingViewState extends State<ConfirmReadingView> {
  final _reading = TextEditingController();
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final detected = int.tryParse(
      context.read<ScanController>().detectedNumber ?? '',
    );
    if (detected == null) return;
    final language = context.read<LanguageController>().languageCode;
    _reading.text = formatNumber(detected, language);
  }

  @override
  void dispose() {
    _reading.dispose();
    super.dispose();
  }

  /// True once the reading is saved: a second tap while the screen closes
  /// must not save it twice or close the screen under it.
  bool _saved = false;

  Future<void> _save() async {
    if (_saved) return;
    FocusScope.of(context).unfocus();
    final controller = context.read<ScanController>();
    var result = controller.save(_reading.text);
    if (result == ReadingSaveResult.needsConfirm) {
      final l10n = AppLocalizations.of(context)!;
      final sure = await showAppConfirmDialog(
        context,
        title: l10n.readingWarningTitle,
        message: l10n.readingWarningMessage,
        confirmLabel: l10n.saveAnyway,
      );
      if (!sure || !mounted) return;
      result = controller.save(_reading.text, confirmed: true);
    }
    if (result == ReadingSaveResult.saved && mounted) {
      _saved = true;
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ScanController>();
    final language = context.watch<LanguageController>().languageCode;
    final ios = context.isCupertino;
    final photo = controller.photoPath;
    final currentKm = formatNumber(controller.car.currentOdometer, language);

    return AppFormScaffold(
      horizontalPadding: AppSpace.s4,
      top: AppFormBar(
        title: photo == null
            ? l10n.manualReadingTitle
            : l10n.confirmReadingTitle,
        onSave: _save,
        saveTooltip: l10n.saveTooltip,
      ),
      form: [
        const SizedBox(height: AppSpace.s4),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.s2,
          ),
          child: Text(
            photo == null ? l10n.manualReadingIntro : l10n.confirmReadingIntro,
            style:
                (ios ? AppText.iosBody : Theme.of(context).textTheme.bodyLarge)
                    ?.copyWith(color: context.colors.inkMuted),
          ),
        ),
        const SizedBox(height: AppSpace.s6),
        if (photo != null) ...[
          _Photo(path: photo),
          const SizedBox(height: AppSpace.s4),
        ],
        if (controller.issue == ScanIssue.noNumber) ...[
          AppErrorBanner(message: l10n.scanIssue(ScanIssue.noNumber)),
          const SizedBox(height: AppSpace.s4),
        ],
        AppTextField(
          controller: _reading,
          label: l10n.odometerReadingLabel,
          helperText: l10n.readingCurrentHelper(currentKm),
          errorText: l10n.readingFieldError(controller.readingError, currentKm),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          onFocusLost: () => controller.checkReading(_reading.text),
        ),
      ],
      bottom: [
        AppPrimaryButton(label: l10n.saveReadingButton, onPressed: _save),
      ],
    );
  }
}

/// The photo being read. It stays on the phone and is never uploaded.
class _Photo extends StatelessWidget {
  const _Photo({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: ColoredBox(
          color: c.surfaceHigh,
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            // Decoded small: a full camera photo can take hundreds of MB.
            cacheWidth: 1200,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => Center(
              child: Icon(
                Icons.image_not_supported_rounded,
                color: c.inkMuted,
                size: AppSize.iconTile,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
