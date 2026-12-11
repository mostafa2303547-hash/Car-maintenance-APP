import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/part_details_controller.dart';
import '../controllers/part_form_controller.dart';
import '../controllers/reminders_controller.dart';
import '../widgets/category_name.dart';
import '../widgets/maintenance_card.dart';
import '../widgets/reminder_tile.dart';

/// The part details screen (AppRoutes.partDetails). The route argument is
/// the part id (a String).
class PartDetailsView extends StatelessWidget {
  const PartDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final partId = ModalRoute.of(context)?.settings.arguments;
    return ChangeNotifierProvider(
      create: (context) {
        final uid = context.signedInUid;
        final repositories = context.read<Repositories>();
        return PartDetailsController(
          partId: partId is String ? partId : '',
          selectedCar: context.read<SelectedCarController>(),
          parts: repositories.part(uid),
          categories: repositories.category(uid),
        );
      },
      child: const PartDetailsScreen(),
    );
  }
}

/// The part details screen's UI, a pushed module 2 page: the reminder card,
/// every value in a grouped list, then Mark as changed and Edit. Reads
/// [PartDetailsController] from above.
class PartDetailsScreen extends StatelessWidget {
  const PartDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<PartDetailsController>();
    final part = controller.part;
    final reminder = controller.reminder;

    if (controller.isLoading ||
        controller.hasError ||
        part == null ||
        reminder == null) {
      return AppPage(
        title: l10n.partDetailsTitle,
        pushed: true,
        children: [
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsetsDirectional.all(AppSpace.s8),
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          else if (controller.hasError)
            EmptyState(
              icon: Icons.error_outline_rounded,
              title: l10n.maintenanceLoadErrorTitle,
              message: l10n.maintenanceLoadErrorMessage,
            )
          else
            EmptyState(
              icon: Icons.search_off_rounded,
              title: l10n.partDetailsNotFound,
              message: l10n.partDetailsNotFoundMessage,
            ),
        ],
      );
    }

    final languageCode = context.watch<LanguageController>().languageCode;
    String km(int value) => l10n.valueKm(formatNumber(value, languageCode));
    String date(DateTime value) => formatDate(value, languageCode);
    final notSet = l10n.partDetailsNotSet;
    final intervalKm = part.intervalKm;
    final intervalMonths = part.intervalMonths;
    final notifyAtKm = reminder.notifyAtKm;
    final notifyDate = reminder.notifyDate;
    final dueDate = reminder.dueDate;
    final categoryName = categoryDisplayName(
      l10n,
      part.category,
      controller.customCategoryName,
    );
    final rows = [
      (l10n.partFieldCategory, categoryName),
      (l10n.partFieldIntervalKm, intervalKm == null ? notSet : km(intervalKm)),
      (
        l10n.partFieldIntervalMonths,
        intervalMonths == null
            ? notSet
            : l10n.valueMonths(
                intervalMonths,
                formatNumber(intervalMonths, languageCode),
              ),
      ),
      (l10n.partFieldLastChangeOdometer, km(part.lastChangeOdometer)),
      (l10n.partFieldLastChangeDate, date(part.lastChangeDate)),
      (
        l10n.partFieldNotifyPercent,
        l10n.valuePercentOfInterval(
          formatNumber(part.notifyPercent, languageCode),
        ),
      ),
      (
        l10n.partDetailsNotifyAtKm,
        notifyAtKm == null ? notSet : km(notifyAtKm),
      ),
      (
        l10n.partDetailsNotifyDate,
        notifyDate == null ? notSet : date(notifyDate),
      ),
      (l10n.partDetailsDueDate, dueDate == null ? notSet : date(dueDate)),
    ];

    void edit() => Navigator.pushNamed(
      context,
      AppRoutes.partForm,
      arguments: PartFormArguments.edit(part),
    );

    return AppPage(
      title: l10n.partDetailsTitle,
      pushed: true,
      actions: [
        AppBarAction(
          icon: Icons.edit_rounded,
          tooltip: l10n.editPart,
          onPressed: (_) => edit(),
        ),
      ],
      children: [
        MaintenanceCard(
          child: ReminderTile(
            item: ReminderItem(
              part: part,
              reminder: reminder,
              customCategoryName: controller.customCategoryName,
            ),
            padding: EdgeInsetsDirectional.zero,
          ),
        ),
        const SizedBox(height: AppSpace.s6),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpace.s1,
            bottom: AppSpace.s2,
          ),
          child: Semantics(
            header: true,
            child: Text(
              l10n.partDetailsSection,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        AppListGroup(
          children: [
            for (final (label, value) in rows)
              _DetailRow(label: label, value: value),
          ],
        ),
        const SizedBox(height: AppSpace.s6),
        AppPrimaryButton(
          label: l10n.markChangedButton,
          onPressed: () => _markAsChanged(context),
        ),
        const SizedBox(height: AppSpace.s3),
        // Deleting in the form closes this screen too.
        AppSecondaryButton(
          label: l10n.editPart,
          icon: const Icon(Icons.edit_rounded),
          onPressed: edit,
        ),
      ],
    );
  }

  /// Asks first, then sets the last change to the current odometer and today.
  static Future<void> _markAsChanged(BuildContext context) async {
    final controller = context.read<PartDetailsController>();
    final part = controller.part;
    final car = controller.car;
    if (part == null || car == null) return;
    final l10n = AppLocalizations.of(context)!;
    final languageCode = context.read<LanguageController>().languageCode;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.markChangedTitle(part.name),
      message: l10n.markChangedMessage(
        formatNumber(car.currentOdometer, languageCode),
        formatDate(controller.markChangedDate, languageCode),
      ),
      confirmLabel: l10n.markChangedButton,
      cancelLabel: l10n.partFormCancel,
    );
    if (!confirmed || !context.mounted) return;
    if (!controller.markAsChanged()) return;
    showAppToast(context, l10n.markedChangedMessage);
  }
}

/// A label at the start and its value at the end, as one row of the
/// grouped list. Wraps to two lines instead of cutting text.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: context.isCupertino ? AppSize.touchIos : AppSize.touch,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.s4,
            vertical: AppSpace.s3,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Text(
                  value,
                  style: textTheme.titleSmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
