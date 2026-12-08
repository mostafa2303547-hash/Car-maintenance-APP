import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/data/car_repository.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/models/car.dart';
import '../../../core/models/odometer_reading.dart';
import '../../../core/services/notification_service.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/scan_controller.dart';
import 'confirm_reading_view.dart';

class ScanRouteArguments {
  const ScanRouteArguments({required this.car, required this.carRepository});

  final Car car;
  final CarRepository carRepository;
}

class ScanView extends StatelessWidget {
  const ScanView({super.key, required this.arguments});

  final ScanRouteArguments arguments;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ScanController(
        car: arguments.car,
        carRepository: arguments.carRepository,
      ),
      child: const _ScanContent(),
    );
  }
}

class _ScanContent extends StatelessWidget {
  const _ScanContent();

  Future<void> _confirmReading(BuildContext context) async {
    final controller = context.read<ScanController>();
    final l10n = AppLocalizations.of(context)!;
    final result = await Navigator.push<ReadingInput>(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmReadingView(
          image: controller.selectedImage,
          detectedNumber: controller.detectedNumber,
        ),
      ),
    );
    if (result == null || !context.mounted) return;

    final status = controller.saveReading(
      value: result.value,
      source: result.source,
    );

    if (status == 'lower') {
      _showMessage(context, l10n.readingLowerError);
      return;
    }

    if (status == 'warning') {
      final shouldSave = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.readingWarningTitle),
          content: Text(l10n.readingWarningMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.saveAnyway),
            ),
          ],
        ),
      );
      if (shouldSave != true || !context.mounted) return;
      final saved = controller.saveReading(
        value: result.value,
        source: result.source,
        allowWarning: true,
      );
      if (saved == 'saved' && context.mounted) {
        _showMessage(context, l10n.readingSaved);
      }
      return;
    }

    if (context.mounted) _showMessage(context, l10n.readingSaved);
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openManualEntry(BuildContext context) async {
    final result = await Navigator.push<ReadingInput>(
      context,
      MaterialPageRoute(builder: (_) => const ConfirmReadingView()),
    );
    if (result == null || !context.mounted) return;
    final controller = context.read<ScanController>();
    final l10n = AppLocalizations.of(context)!;
    final status = controller.saveReading(
      value: result.value,
      source: ReadingSource.manual,
    );
    if (status == 'lower') {
      _showMessage(context, l10n.readingLowerError);
    } else if (status == 'warning') {
      final shouldSave = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.readingWarningTitle),
          content: Text(l10n.readingWarningMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.saveAnyway),
            ),
          ],
        ),
      );
      if (shouldSave == true && context.mounted) {
        controller.saveReading(
          value: result.value,
          source: ReadingSource.manual,
          allowWarning: true,
        );
        _showMessage(context, l10n.readingSaved);
      }
    } else {
      _showMessage(context, l10n.readingSaved);
    }
  }

  Future<void> _showPendingNotifications(BuildContext context) async {
    final pending = await NotificationService.instance.pendingNotifications();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.pendingNotificationsTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: pending.isEmpty
              ? Text(l10n.noPendingNotifications)
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: pending.length,
                    itemBuilder: (context, index) {
                      final item = pending[index];
                      return ListTile(
                        dense: true,
                        title: Text(item.title ?? ''),
                        subtitle: Text(item.body ?? ''),
                        trailing: Text(item.id.toString()),
                      );
                    },
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _openSettings(BuildContext context) async {
    await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ScanController>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanOdometerTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.selectedImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Image.file(
                    controller.selectedImage!,
                    height: 220,
                    fit: BoxFit.contain,
                  ),
                )
              else
                const Icon(Icons.speed_rounded, size: 100),
              const SizedBox(height: AppSpace.s4),
              if (controller.permissionDenied)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.s4),
                    child: Column(
                      children: [
                        Text(
                          l10n.cameraPermissionDenied,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () => _openSettings(context),
                          child: Text(l10n.openSettings),
                        ),
                      ],
                    ),
                  ),
                ),
              if (controller.error != null)
                Text(
                  controller.error == 'noNumber'
                      ? l10n.odometerNumberNotFound
                      : l10n.scanFailed,
                  textAlign: TextAlign.center,
                ),
              if (controller.isLoading)
                const Center(child: CircularProgressIndicator()),
              const SizedBox(height: AppSpace.s4),
              FilledButton.icon(
                onPressed: controller.isLoading
                    ? null
                    : () async {
                        await controller.takePhoto();
                        if (context.mounted &&
                            controller.selectedImage != null) {
                          await _confirmReading(context);
                        }
                      },
                icon: const Icon(Icons.camera_alt_rounded),
                label: Text(l10n.takePhoto),
              ),
              const SizedBox(height: AppSpace.s2),
              OutlinedButton.icon(
                onPressed: controller.isLoading
                    ? null
                    : () async {
                        await controller.pickFromGallery();
                        if (context.mounted &&
                            controller.selectedImage != null) {
                          await _confirmReading(context);
                        }
                      },
                icon: const Icon(Icons.photo_library_rounded),
                label: Text(l10n.chooseFromGallery),
              ),
              TextButton(
                onPressed: () => _openManualEntry(context),
                child: Text(l10n.typeManually),
              ),
              if (kDebugMode) ...[
                const Divider(height: 24),
                OutlinedButton.icon(
                  onPressed: () async {
                    await NotificationService.instance.sendTestNotification(
                      title: l10n.testNotificationTitle,
                      body: l10n.testNotificationBody,
                      channelName: l10n.notificationChannelName,
                      channelDescription: l10n.notificationChannelDescription,
                      isArabic: Localizations.localeOf(context).languageCode ==
                          'ar',
                    );
                  },
                  icon: const Icon(Icons.notifications_active_rounded),
                  label: Text(l10n.sendTestNotification),
                ),
                TextButton(
                  onPressed: () => _showPendingNotifications(context),
                  child: Text(l10n.pendingNotificationsTitle),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
