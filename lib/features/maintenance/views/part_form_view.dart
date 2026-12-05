import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/models/part.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/part_form_controller.dart';
import '../temp_1_5/in_memory_maintenance_data.dart';
import '../widgets/category_name.dart';
import '../widgets/part_form_error_text.dart';

/// The add / edit part form (AppRoutes.partForm). The route argument is a
/// [PartFormArguments].
class PartFormView extends StatelessWidget {
  const PartFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    final args = arguments is PartFormArguments ? arguments : null;
    return ChangeNotifierProvider(
      create: (_) {
        // TODO(1.5): use context.read of SelectedCarController,
        // PartRepository and CategoryRepository instead of the dev data.
        final data = InMemoryMaintenanceData.instance;
        return PartFormController(
          selectedCar: data,
          parts: data,
          categories: data,
          initialCategory: args?.category,
          part: args?.part,
        );
      },
      child: const PartFormScreen(),
    );
  }
}

/// The part form's UI. Reads [PartFormController] from above.
class PartFormScreen extends StatefulWidget {
  const PartFormScreen({super.key});

  @override
  State<PartFormScreen> createState() => _PartFormScreenState();
}

class _PartFormScreenState extends State<PartFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _intervalKm;
  late final TextEditingController _intervalMonths;
  late final TextEditingController _odometer;
  late final TextEditingController _notifyPercent;

  @override
  void initState() {
    super.initState();
    final controller = context.read<PartFormController>();
    _name = TextEditingController(text: controller.name);
    _intervalKm = TextEditingController(text: controller.intervalKmText);
    _intervalMonths = TextEditingController(
      text: controller.intervalMonthsText,
    );
    _odometer = TextEditingController(text: controller.lastChangeOdometerText);
    _notifyPercent = TextEditingController(text: controller.notifyPercentText);
  }

  @override
  void dispose() {
    _name.dispose();
    _intervalKm.dispose();
    _intervalMonths.dispose();
    _odometer.dispose();
    _notifyPercent.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final controller = context.read<PartFormController>();
    final latest = controller.latestDate;
    var initial = controller.lastChangeDate ?? latest;
    if (initial.isAfter(latest)) initial = latest;
    final earliest = DateTime(1980);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(earliest) ? initial : earliest,
      lastDate: latest,
    );
    if (picked != null) controller.updateLastChangeDate(picked);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!context.read<PartFormController>().save()) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.partSavedMessage)));
    Navigator.maybePop(context);
  }

  Future<void> _delete() async {
    final controller = context.read<PartFormController>();
    final part = controller.part;
    if (part == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deletePartTitle(part.name)),
        content: Text(l10n.deletePartMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.partFormCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deletePartConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !controller.delete()) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.partDeletedMessage)));
    // The part details screen under the form shows a deleted part: close
    // both at once.
    Navigator.popUntil(
      context,
      (route) =>
          route.isFirst ||
          (route.settings.name != AppRoutes.partForm &&
              route.settings.name != AppRoutes.partDetails),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<PartFormController>();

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
    } else if (!controller.hasCar) {
      body = _centered(
        EmptyState(
          icon: Icons.directions_car_rounded,
          title: l10n.emptyCarTitle,
          message: l10n.emptyCarMessage,
        ),
      );
    } else {
      body = _form(context, l10n, controller);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.isEditing ? l10n.partFormEditTitle : l10n.partFormAddTitle,
        ),
        actions: [
          if (controller.isEditing)
            IconButton(
              onPressed: _delete,
              tooltip: l10n.deletePartTooltip,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    PartFormController controller,
  ) {
    final languageCode = context.watch<LanguageController>().languageCode;
    String? errorText(PartFormError? error) => error == null
        ? null
        : partFormErrorText(
            l10n,
            error,
            languageCode,
            currentOdometer: controller.currentOdometer,
          );
    String number(int value) => formatNumber(value, languageCode);
    final currentOdometer = controller.currentOdometer;
    final intervalKmError = controller.intervalKmError;
    final date = controller.lastChangeDate;
    final keys = controller.categoryKeys;

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.s4,
        AppSpace.s4,
        AppSpace.s4,
        AppSpace.s6,
      ),
      children: [
        TextField(
          controller: _name,
          onChanged: controller.updateName,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.partFieldName,
            errorText: errorText(controller.nameError),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        DropdownButtonFormField<String>(
          // Rebuilt when the car's custom categories change, so the chosen
          // value is always one of the items.
          key: ValueKey(keys.join('|')),
          initialValue: controller.category,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.partFieldCategory,
            errorText: errorText(controller.categoryError),
          ),
          items: [
            for (final key in keys)
              DropdownMenuItem(
                value: key,
                child: Row(
                  children: [
                    Icon(
                      CategoryIcon.iconFor(key),
                      color: context.colors.brandText,
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Text(
                        categoryDisplayName(
                          l10n,
                          key,
                          controller.customNameOf(key),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (key) {
            if (key != null) {
              context.read<PartFormController>().selectCategoryKey(key);
            }
          },
        ),
        const SizedBox(height: AppSpace.s4),
        _NumberField(
          controller: _intervalKm,
          onChanged: controller.updateIntervalKm,
          label: l10n.partFieldIntervalKm,
          suffix: l10n.unitKm,
          maxDigits: 7,
          // "Set at least one interval" shows once, under the months field;
          // this field only turns red.
          errorText: intervalKmError == PartFormError.intervalMissing
              ? null
              : errorText(intervalKmError),
          errorWithoutText: intervalKmError == PartFormError.intervalMissing,
        ),
        const SizedBox(height: AppSpace.s4),
        _NumberField(
          controller: _intervalMonths,
          onChanged: controller.updateIntervalMonths,
          label: l10n.partFieldIntervalMonths,
          suffix: l10n.unitMonths,
          maxDigits: 3,
          helper: l10n.partFormIntervalsHelper,
          errorText: errorText(controller.intervalMonthsError),
        ),
        const SizedBox(height: AppSpace.s4),
        _NumberField(
          controller: _odometer,
          onChanged: controller.updateLastChangeOdometer,
          label: l10n.partFieldLastChangeOdometer,
          suffix: l10n.unitKm,
          maxDigits: 7,
          helper: currentOdometer == null
              ? null
              : l10n.partFormOdometerHelper(number(currentOdometer)),
          errorText: errorText(controller.odometerError),
        ),
        const SizedBox(height: AppSpace.s4),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InputDecorator(
            isEmpty: date == null,
            decoration: InputDecoration(
              labelText: l10n.partFieldLastChangeDate,
              errorText: errorText(controller.dateError),
              suffixIcon: const Icon(Icons.calendar_today_rounded),
            ),
            child: Text(
              date == null ? '' : formatDate(date, languageCode),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        _NumberField(
          controller: _notifyPercent,
          onChanged: controller.updateNotifyPercent,
          label: l10n.partFieldNotifyPercent,
          suffix: l10n.unitPercent,
          maxDigits: 2,
          helper: l10n.partFormNotifyHelper(
            number(Part.minNotifyPercent),
            number(Part.maxNotifyPercent),
          ),
          errorText: errorText(controller.notifyPercentError),
          isLast: true,
        ),
        const SizedBox(height: AppSpace.s6),
        FilledButton(onPressed: _save, child: Text(l10n.partFormSave)),
      ],
    );
  }

  static Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

/// A whole-number field. Accepts Western and Arabic-Indic digits only.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.onChanged,
    required this.label,
    required this.suffix,
    required this.maxDigits,
    this.helper,
    this.errorText,
    this.errorWithoutText = false,
    this.isLast = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String label;
  final String suffix;
  final int maxDigits;
  final String? helper;
  final String? errorText;

  /// Red border with no message (the message shows on another field).
  final bool errorWithoutText;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.number,
      textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
        LengthLimitingTextInputFormatter(maxDigits),
      ],
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        helperText: helper,
        errorText: errorText,
        error: errorWithoutText ? const SizedBox.shrink() : null,
      ),
    );
  }
}
