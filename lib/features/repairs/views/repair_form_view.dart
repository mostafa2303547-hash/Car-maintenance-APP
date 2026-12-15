import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/repair.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../maintenance/widgets/category_name.dart';
import '../../maintenance/widgets/picker_field.dart';
import '../controllers/repair_form_controller.dart';
import '../widgets/repair_messages.dart';

/// Add repair and Edit repair (task 5.2). Route: AppRoutes.repairForm; the
/// argument is the [Repair] to edit, or nothing to add one to the selected
/// car.
class RepairFormView extends StatelessWidget {
  const RepairFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    return ChangeNotifierProvider(
      create: (context) {
        final uid = context.signedInUid;
        final repositories = context.read<Repositories>();
        return RepairFormController(
          selectedCar: context.read<SelectedCarController>(),
          repairs: repositories.repair(uid),
          categories: repositories.category(uid),
          shops: repositories.shop(uid),
          repair: argument is Repair ? argument : null,
        );
      },
      child: const RepairFormScreen(),
    );
  }
}

/// The repair form's UI. Reads [RepairFormController] from above.
class RepairFormScreen extends StatefulWidget {
  const RepairFormScreen({super.key});

  @override
  State<RepairFormScreen> createState() => _RepairFormScreenState();
}

class _RepairFormScreenState extends State<RepairFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _odometer;
  late final TextEditingController _cost;
  late final TextEditingController _notes;
  final _costFocus = FocusNode();
  final _notesFocus = FocusNode();

  /// The shop picker's value for "No shop" (a sheet returns null when
  /// dismissed, so null cannot mean "no shop").
  static const _noShop = '';

  @override
  void initState() {
    super.initState();
    final controller = context.read<RepairFormController>();
    _title = TextEditingController(text: controller.title);
    _odometer = TextEditingController(text: controller.odometerText);
    _cost = TextEditingController(text: controller.costText);
    _notes = TextEditingController(text: controller.notes);
  }

  @override
  void dispose() {
    _title.dispose();
    _odometer.dispose();
    _cost.dispose();
    _notes.dispose();
    _costFocus.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<RepairFormController>();
    final picked = await showAppChoiceSheet<String?>(
      context,
      title: l10n.repairFieldCategory,
      options: [
        for (final key in controller.categoryKeys)
          (key, categoryDisplayName(l10n, key, controller.customNameOf(key))),
      ],
      selected: controller.category,
    );
    if (picked != null && mounted) controller.selectCategory(picked);
  }

  Future<void> _pickShop() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<RepairFormController>();
    final picked = await showAppChoiceSheet<String?>(
      context,
      title: l10n.repairFieldShop,
      options: [
        (_noShop, l10n.repairNoShop),
        for (final shop in controller.shops) (shop.id, shop.name),
      ],
      selected: controller.shop?.id ?? _noShop,
    );
    if (picked == null || !mounted) return;
    controller.selectShop(picked == _noShop ? null : picked);
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final controller = context.read<RepairFormController>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var initial = controller.date ?? today;
    if (initial.isAfter(today)) initial = today;
    final earliest = DateTime(1980);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(earliest) ? initial : earliest,
      // A repair is logged after it is done.
      lastDate: today,
    );
    if (picked != null && mounted) controller.updateDate(picked);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!context.read<RepairFormController>().save()) return;
    final navigator = Navigator.of(context);
    // The form closes once the repair is saved, whatever happens after.
    try {
      showAppToast(context, AppLocalizations.of(context)!.repairSaved);
    } finally {
      navigator.pop();
    }
  }

  Future<void> _delete() async {
    final controller = context.read<RepairFormController>();
    final repair = controller.repair;
    if (repair == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteRepairTitle(repair.title),
      message: l10n.deleteRepairMessage,
      confirmLabel: l10n.deleteRepairConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted || !controller.delete()) return;
    showAppToast(context, l10n.repairDeleted);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<RepairFormController>();
    final ready =
        !controller.isLoading && !controller.hasError && controller.hasCar;
    final bar = AppFormBar(
      title: controller.isEditing
          ? l10n.repairFormEditTitle
          : l10n.repairFormAddTitle,
      onSave: ready ? _save : null,
      saveTooltip: l10n.repairFormSave,
    );

    if (!ready) {
      return AppFormScaffold(
        horizontalPadding: AppSpace.s4,
        top: bar,
        form: [
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsetsDirectional.all(AppSpace.s8),
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          else if (controller.hasError)
            EmptyState(
              icon: Icons.error_outline_rounded,
              title: l10n.repairsLoadErrorTitle,
              message: l10n.repairsLoadErrorMessage,
            )
          else
            EmptyState(
              icon: Icons.directions_car_rounded,
              title: l10n.emptyCarTitle,
              message: l10n.emptyCarMessage,
            ),
        ],
      );
    }

    return AppFormScaffold(
      horizontalPadding: AppSpace.s4,
      top: bar,
      form: _fields(context, l10n, controller),
      bottom: [AppPrimaryButton(label: l10n.repairFormSave, onPressed: _save)],
    );
  }

  List<Widget> _fields(
    BuildContext context,
    AppLocalizations l10n,
    RepairFormController controller,
  ) {
    final languageCode = context.watch<LanguageController>().languageCode;
    final category = controller.category;
    final date = controller.date;
    final currentOdometer = controller.car?.currentOdometer;
    const digits = '0-9٠-٩۰-۹';

    return [
      const SizedBox(height: AppSpace.s6),
      AppTextField(
        controller: _title,
        label: l10n.repairFieldTitle,
        onChanged: controller.updateTitle,
        errorText: l10n.repairFieldError(controller.titleError),
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
      ),
      const SizedBox(height: AppSpace.s4),
      PickerField(
        label: l10n.repairFieldCategory,
        value: category == null
            ? null
            : categoryDisplayName(
                l10n,
                category,
                controller.customNameOf(category),
              ),
        leading: category == null
            ? null
            : Icon(
                CategoryIcon.iconFor(category),
                color: context.colors.brandText,
              ),
        errorText: l10n.repairFieldError(controller.categoryError),
        onTap: _pickCategory,
      ),
      const SizedBox(height: AppSpace.s4),
      PickerField(
        label: l10n.repairFieldShop,
        value: controller.shop?.name,
        leading: Icon(Icons.store_rounded, color: context.colors.brandText),
        onTap: _pickShop,
      ),
      const SizedBox(height: AppSpace.s4),
      PickerField(
        label: l10n.repairFieldDate,
        value: date == null ? null : formatDate(date, languageCode),
        trailingIcon: Icons.calendar_today_rounded,
        errorText: l10n.repairFieldError(controller.dateError),
        onTap: _pickDate,
      ),
      const SizedBox(height: AppSpace.s4),
      AppTextField(
        controller: _odometer,
        label: l10n.repairFieldOdometer,
        suffixText: l10n.unitKm,
        helperText: currentOdometer == null
            ? null
            : l10n.repairOdometerHelper(
                formatNumber(currentOdometer, languageCode),
              ),
        onChanged: controller.updateOdometer,
        errorText: l10n.repairFieldError(controller.odometerError),
        keyboardType: TextInputType.number,
        nextFocus: _costFocus,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[$digits]')),
          LengthLimitingTextInputFormatter(7),
        ],
      ),
      const SizedBox(height: AppSpace.s4),
      AppTextField(
        controller: _cost,
        focusNode: _costFocus,
        label: l10n.repairFieldCost,
        suffixText: l10n.unitEgp,
        onChanged: controller.updateCost,
        errorText: l10n.repairFieldError(controller.costError),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        nextFocus: _notesFocus,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[$digits.,٫]')),
          LengthLimitingTextInputFormatter(10),
        ],
      ),
      const SizedBox(height: AppSpace.s4),
      AppTextField(
        controller: _notes,
        focusNode: _notesFocus,
        label: l10n.repairFieldNotes,
        onChanged: controller.updateNotes,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
      ),
      if (controller.isEditing) ...[
        const SizedBox(height: AppSpace.s6),
        AppListGroup(
          children: [
            AppListRow(
              title: l10n.deleteRepairButton,
              destructive: true,
              onTap: _delete,
            ),
          ],
        ),
      ],
    ];
  }
}
