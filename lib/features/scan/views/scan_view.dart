import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/car.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/odometer_scanner.dart';
import '../controllers/scan_controller.dart';
import '../widgets/scan_messages.dart';
import 'confirm_reading_view.dart';

/// Scan odometer, opened from Home for the selected car. Route:
/// AppRoutes.scan. Pops with true once a reading is saved, so Home can say
/// so.
class ScanView extends StatelessWidget {
  const ScanView({super.key, this.scanner});

  /// The camera and the reader; the phone's own when null. Tests pass a
  /// fake.
  final OdometerScanner? scanner;

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<SelectedCarController>();
    final car = selected.selectedCar;
    if (car == null && selected.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }
    if (car == null) {
      // Home only offers Scan with a car; a stale route just closes.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.maybePop(context);
      });
      return const Scaffold();
    }
    return ChangeNotifierProvider(
      create: (context) => ScanController(
        car: car,
        readingRepository: context.read<Repositories>().reading(
          context.signedInUid,
        ),
        scanner: scanner ?? DeviceOdometerScanner(),
      ),
      child: const _ScanBody(),
    );
  }
}

class _ScanBody extends StatefulWidget {
  const _ScanBody();

  @override
  State<_ScanBody> createState() => _ScanBodyState();
}

class _ScanBodyState extends State<_ScanBody> {
  @override
  void initState() {
    super.initState();
    // A photo taken just before Android closed the app goes straight to
    // the confirm screen.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ready = await context.read<ScanController>().recoverLostPhoto();
      if (ready && mounted) await _confirm(context);
    });
  }

  Future<void> _confirm(BuildContext context) async {
    final controller = context.read<ScanController>();
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: const ConfirmReadingView(),
        ),
      ),
    );
    if (saved == true && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _takePhoto(BuildContext context) async {
    final ready = await context.read<ScanController>().takePhoto();
    if (ready && context.mounted) await _confirm(context);
  }

  Future<void> _pickFromGallery(BuildContext context) async {
    final ready = await context.read<ScanController>().pickFromGallery();
    if (ready && context.mounted) await _confirm(context);
  }

  Future<void> _typeManually(BuildContext context) {
    context.read<ScanController>().startManualEntry();
    return _confirm(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ScanController>();
    final ios = context.isCupertino;
    final issue = controller.issue;
    // No number found still opens the confirm screen, which says so.
    final showIssue = issue != null && issue != ScanIssue.noNumber;

    return AppFormScaffold(
      horizontalPadding: AppSpace.s4,
      top: AppFormBar(title: l10n.scanOdometer),
      form: [
        const SizedBox(height: AppSpace.s4),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.s2,
          ),
          child: Text(
            l10n.scanIntro,
            style:
                (ios ? AppText.iosBody : Theme.of(context).textTheme.bodyLarge)
                    ?.copyWith(color: context.colors.inkMuted),
          ),
        ),
        const SizedBox(height: AppSpace.s6),
        _CurrentReading(car: controller.car),
        if (showIssue) ...[
          const SizedBox(height: AppSpace.s4),
          AppErrorBanner(message: l10n.scanIssue(issue)),
          if (issue == ScanIssue.cameraBlocked)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTextButton(
                label: l10n.openSettingsButton,
                onPressed: controller.openSettings,
              ),
            ),
        ],
      ],
      bottom: [
        AppPrimaryButton(
          label: l10n.takePhoto,
          isLoading: controller.isBusy,
          onPressed: () => _takePhoto(context),
        ),
        const SizedBox(height: AppSpace.s3),
        AppSecondaryButton(
          label: l10n.chooseFromGallery,
          icon: const Icon(Icons.photo_library_rounded),
          onPressed: controller.isBusy ? null : () => _pickFromGallery(context),
        ),
        const SizedBox(height: AppSpace.s2),
        Center(
          child: AppTextButton(
            label: l10n.typeManually,
            onPressed: controller.isBusy ? null : () => _typeManually(context),
          ),
        ),
      ],
    );
  }
}

/// The car's name and odometer, so the user knows what the new reading
/// must beat.
class _CurrentReading extends StatelessWidget {
  const _CurrentReading({required this.car});

  final Car car;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    final textTheme = Theme.of(context).textTheme;
    final c = context.colors;
    return AppSectionCard(
      child: MergeSemantics(
        child: Row(
          children: [
            const AppIconTile(Icons.speed_rounded),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.scanCurrentReading,
                    style: textTheme.labelMedium?.copyWith(color: c.inkMuted),
                  ),
                  Text(
                    l10n.kmValue(formatNumber(car.currentOdometer, language)),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    car.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
