import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/part_details_controller.dart';
import '../controllers/part_form_controller.dart';
import '../controllers/reminders_controller.dart';
import '../temp_1_5/in_memory_maintenance_data.dart';
import '../widgets/category_name.dart';
import '../widgets/reminder_tile.dart';

/// The part details screen (AppRoutes.partDetails). The route argument is
/// the part id (a String).
class PartDetailsView extends StatelessWidget {
  const PartDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final partId = ModalRoute.of(context)?.settings.arguments;
    return ChangeNotifierProvider(
      create: (_) {
        // TODO(1.5): use context.read of SelectedCarController,
        // PartRepository and CategoryRepository instead of the dev data.
        final data = InMemoryMaintenanceData.instance;
        return PartDetailsController(
          partId: partId is String ? partId : '',
          selectedCar: data,
          parts: data,
          categories: data,
        );
      },
      child: const PartDetailsScreen(),
    );
  }
}

/// The part details screen's UI. Reads [PartDetailsController] from above.
class PartDetailsScreen extends StatelessWidget {
  const PartDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<PartDetailsController>();
    final part = controller.part;
    final reminder = controller.reminder;

    final Widget body;
    if (controller.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (controller.hasError) {
      body = _centered(
        EmptyState(
          icon: Icons.error_outline_rounded,
          title: l10n.maintenanceLoadErrorTitle,
          message: l10n.maintenanceLoadErrorMessage,
        ),
      );
    } else if (part == null || reminder == null) {
      body = _centered(
        EmptyState(
          icon: Icons.search_off_rounded,
          title: l10n.partDetailsNotFound,
          message: l10n.partDetailsNotFoundMessage,
        ),
      );
    } else {
      final languageCode = context.watch<LanguageController>().languageCode;
      String km(int value) => l10n.valueKm(formatNumber(value, languageCode));
      String date(DateTime value) => formatDate(value, languageCode);
      final notSet = l10n.partDetailsNotSet;
      final intervalKm = part.intervalKm;
      final intervalMonths = part.intervalMonths;
      final notifyAtKm = reminder.notifyAtKm;
      final notifyDate = reminder.notifyDate;
      final dueDate = reminder.dueDate;

      final rows = [
        (
          l10n.partFieldCategory,
          categoryDisplayName(
            l10n,
            part.category,
            controller.customCategoryName,
          ),
        ),
        (
          l10n.partFieldIntervalKm,
          intervalKm == null ? notSet : km(intervalKm),
        ),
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

      body = ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.s4,
          AppSpace.s2,
          AppSpace.s4,
          AppSpace.s6,
        ),
        children: [
          Card(
            child: ReminderTile(
              item: ReminderItem(
                part: part,
                reminder: reminder,
                customCategoryName: controller.customCategoryName,
              ),
              padding: const EdgeInsetsDirectional.all(AppSpace.s4),
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          SectionCard(
            title: l10n.partDetailsSection,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, (label, value)) in rows.indexed) ...[
                  if (index > 0) const Divider(),
                  _DetailRow(label: label, value: value),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s6),
          // TODO(3.6): the Mark as changed button goes here, above Edit.
          OutlinedButton.icon(
            // Deleting in the form closes this screen too.
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.partForm,
              arguments: PartFormArguments.edit(part),
            ),
            icon: const Icon(Icons.edit_rounded),
            label: Text(l10n.editPart),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.partDetailsTitle)),
      body: SafeArea(child: body),
    );
  }

  static Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

/// A label at the start and its value at the end.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
    );
  }
}
