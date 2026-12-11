import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoTheme,
        CupertinoThemeData;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/part.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/part_form_controller.dart';
import '../widgets/category_name.dart';
import '../widgets/part_form_error_text.dart';
import '../widgets/picker_field.dart';

/// The add / edit part form (AppRoutes.partForm). The route argument is a
/// [PartFormArguments].
class PartFormView extends StatelessWidget {
  const PartFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    final args = arguments is PartFormArguments ? arguments : null;
    return ChangeNotifierProvider(
      create: (context) {
        final uid = context.signedInUid;
        final repositories = context.read<Repositories>();
        return PartFormController(
          selectedCar: context.read<SelectedCarController>(),
          parts: repositories.part(uid),
          categories: repositories.category(uid),
          initialCategory: args?.category,
          part: args?.part,
        );
      },
      child: const PartFormScreen(),
    );
  }
}

/// The part form's UI, the module 2 form: the adaptive form bar, the
/// fields, and Save at the foot. Reads [PartFormController] from above.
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
  final _intervalKmFocus = FocusNode();
  final _intervalMonthsFocus = FocusNode();
  final _odometerFocus = FocusNode();
  final _notifyFocus = FocusNode();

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
    _intervalKmFocus.dispose();
    _intervalMonthsFocus.dispose();
    _odometerFocus.dispose();
    _notifyFocus.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<PartFormController>();
    final picked = await showAppChoiceSheet<String?>(
      context,
      title: l10n.partFieldCategory,
      options: [
        for (final key in controller.categoryKeys)
          (key, categoryDisplayName(l10n, key, controller.customNameOf(key))),
      ],
      selected: controller.category,
    );
    if (picked != null && mounted) controller.selectCategoryKey(picked);
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final controller = context.read<PartFormController>();
    final latest = controller.latestDate;
    var initial = controller.lastChangeDate ?? latest;
    if (initial.isAfter(latest)) initial = latest;
    final earliest = DateTime(1980);
    final first = initial.isBefore(earliest) ? initial : earliest;
    final picked = context.isCupertino
        ? await _pickDateIos(initial, first, latest)
        : await showDatePicker(
            context: context,
            initialDate: initial,
            firstDate: first,
            lastDate: latest,
          );
    if (picked != null && mounted) controller.updateLastChangeDate(picked);
  }

  /// iOS: the wheel date picker in a floating glass sheet with Done.
  Future<DateTime?> _pickDateIos(
    DateTime initial,
    DateTime first,
    DateTime last,
  ) {
    final l10n = AppLocalizations.of(context)!;
    var chosen = initial;
    return showModalBottomSheet<DateTime>(
      context: context,
      useSafeArea: true,
      backgroundColor: context.colors.bg.withValues(alpha: 0),
      elevation: 0,
      builder: (sheetContext) {
        final c = sheetContext.colors;
        return Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s2),
          child: GlassSurface(
            strong: true,
            borderRadius: BorderRadius.circular(AppRadius.xxxl),
            padding: const EdgeInsetsDirectional.all(AppSpace.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.partFieldLastChangeDate,
                    textAlign: TextAlign.center,
                    style: AppText.iosInlineTitle.copyWith(color: c.ink),
                  ),
                ),
                SizedBox(
                  height: 216,
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      brightness: Theme.of(sheetContext).brightness,
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: initial,
                      minimumDate: first,
                      maximumDate: last,
                      onDateTimeChanged: (value) => chosen = value,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s3),
                AppPrimaryButton(
                  label: MaterialLocalizations.of(sheetContext).okButtonLabel,
                  onPressed: () => Navigator.pop(sheetContext, chosen),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!context.read<PartFormController>().save()) return;
    final navigator = Navigator.of(context);
    // The form closes once the part is saved, whatever happens after.
    try {
      showAppToast(context, AppLocalizations.of(context)!.partSavedMessage);
    } finally {
      navigator.pop();
    }
  }

  Future<void> _delete() async {
    final controller = context.read<PartFormController>();
    final part = controller.part;
    if (part == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deletePartTitle(part.name),
      message: l10n.deletePartMessage,
      confirmLabel: l10n.deletePartConfirm,
      cancelLabel: l10n.partFormCancel,
      destructive: true,
    );
    if (!confirmed || !mounted || !controller.delete()) return;
    showAppToast(context, l10n.partDeletedMessage);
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
    final ready =
        !controller.isLoading && !controller.hasError && controller.hasCar;
    final bar = AppFormBar(
      title: controller.isEditing
          ? l10n.partFormEditTitle
          : l10n.partFormAddTitle,
      onSave: ready ? _save : null,
      saveTooltip: l10n.partFormSave,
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
              title: l10n.maintenanceLoadErrorTitle,
              message: l10n.maintenanceLoadErrorMessage,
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
      bottom: [AppPrimaryButton(label: l10n.partFormSave, onPressed: _save)],
    );
  }

  List<Widget> _fields(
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
    final category = controller.category;

    return [
      const SizedBox(height: AppSpace.s6),
      AppTextField(
        controller: _name,
        label: l10n.partFieldName,
        onChanged: controller.updateName,
        errorText: errorText(controller.nameError),
        textCapitalization: TextCapitalization.sentences,
        nextFocus: _intervalKmFocus,
      ),
      const SizedBox(height: AppSpace.s4),
      PickerField(
        label: l10n.partFieldCategory,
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
        errorText: errorText(controller.categoryError),
        onTap: _pickCategory,
      ),
      const SizedBox(height: AppSpace.s4),
      _NumberField(
        controller: _intervalKm,
        focusNode: _intervalKmFocus,
        nextFocus: _intervalMonthsFocus,
        onChanged: controller.updateIntervalKm,
        label: l10n.partFieldIntervalKm,
        suffix: l10n.unitKm,
        maxDigits: 7,
        // "Set at least one interval" shows once, under the months field;
        // this field only turns red.
        errorText: intervalKmError == PartFormError.intervalMissing
            ? ''
            : errorText(intervalKmError),
      ),
      const SizedBox(height: AppSpace.s4),
      _NumberField(
        controller: _intervalMonths,
        focusNode: _intervalMonthsFocus,
        nextFocus: _odometerFocus,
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
        focusNode: _odometerFocus,
        nextFocus: _notifyFocus,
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
      PickerField(
        label: l10n.partFieldLastChangeDate,
        value: date == null ? null : formatDate(date, languageCode),
        trailingIcon: Icons.calendar_today_rounded,
        errorText: errorText(controller.dateError),
        onTap: _pickDate,
      ),
      const SizedBox(height: AppSpace.s4),
      _NumberField(
        controller: _notifyPercent,
        focusNode: _notifyFocus,
        onChanged: controller.updateNotifyPercent,
        label: l10n.partFieldNotifyPercent,
        suffix: l10n.unitPercent,
        maxDigits: 2,
        helper: l10n.partFormNotifyHelper(
          number(Part.minNotifyPercent),
          number(Part.maxNotifyPercent),
        ),
        errorText: errorText(controller.notifyPercentError),
        onSubmitted: (_) => _save(),
      ),
      if (controller.isEditing) ...[
        const SizedBox(height: AppSpace.s6),
        AppListGroup(
          children: [
            AppListRow(
              title: l10n.deletePartTooltip,
              destructive: true,
              onTap: _delete,
            ),
          ],
        ),
      ],
    ];
  }
}

/// A whole-number field in the app's text field. Accepts Western and
/// Arabic-Indic digits only.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.label,
    required this.suffix,
    required this.maxDigits,
    this.nextFocus,
    this.helper,
    this.errorText,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocus;
  final ValueChanged<String> onChanged;
  final String label;
  final String suffix;
  final int maxDigits;
  final String? helper;

  /// An empty string turns the field red with no message (the message shows
  /// on another field).
  final String? errorText;

  /// The last field: the keyboard's Done key runs this.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      focusNode: focusNode,
      nextFocus: nextFocus,
      onChanged: onChanged,
      label: label,
      suffixText: suffix,
      helperText: helper,
      errorText: errorText,
      keyboardType: TextInputType.number,
      textInputAction: onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      onSubmitted: onSubmitted,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
        LengthLimitingTextInputFormatter(maxDigits),
      ],
    );
  }
}
