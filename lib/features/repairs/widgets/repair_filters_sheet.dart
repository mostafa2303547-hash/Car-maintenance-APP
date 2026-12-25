import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/models/shop.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../../maintenance/widgets/picker_field.dart';
import '../controllers/repair_filter.dart';
import '../controllers/repair_form_controller.dart';

/// What the More filters sheet returns: the date range, cost range and
/// shop. Null values mean "any".
class RepairMoreFilters {
  const RepairMoreFilters({
    this.from,
    this.to,
    this.minCost,
    this.maxCost,
    this.shopId,
  });

  final DateTime? from;
  final DateTime? to;
  final double? minCost;
  final double? maxCost;
  final String? shopId;
}

/// Opens the More filters sheet on the current [filter]. Returns the new
/// More filters, or null when the sheet is closed without Apply.
Future<RepairMoreFilters?> showRepairFiltersSheet(
  BuildContext context, {
  required RepairFilter filter,
  required List<Shop> shops,
}) {
  return showModalBottomSheet<RepairMoreFilters>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RepairFiltersSheet(filter: filter, shops: shops),
  );
}

class _RepairFiltersSheet extends StatefulWidget {
  const _RepairFiltersSheet({required this.filter, required this.shops});

  final RepairFilter filter;
  final List<Shop> shops;

  @override
  State<_RepairFiltersSheet> createState() => _RepairFiltersSheetState();
}

class _RepairFiltersSheetState extends State<_RepairFiltersSheet> {
  /// The shop picker's value for "Any shop" (a sheet returns null when
  /// dismissed, so null cannot mean "any").
  static const _anyShop = '';

  late DateTimeRange? _range;
  late final TextEditingController _minCost;
  late final TextEditingController _maxCost;
  late String? _shopId;
  var _costRangeInvalid = false;

  @override
  void initState() {
    super.initState();
    final filter = widget.filter;
    final from = filter.from;
    final to = filter.to;
    _range = from != null && to != null
        ? DateTimeRange(start: from, end: to)
        : null;
    _minCost = TextEditingController(text: _costText(filter.minCost));
    _maxCost = TextEditingController(text: _costText(filter.maxCost));
    _shopId = filter.shopId;
  }

  @override
  void dispose() {
    _minCost.dispose();
    _maxCost.dispose();
    super.dispose();
  }

  static String _costText(double? cost) {
    if (cost == null) return '';
    return cost == cost.roundToDouble() ? cost.toInt().toString() : '$cost';
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1980),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _range,
    );
    if (picked != null && mounted) setState(() => _range = picked);
  }

  Future<void> _pickShop() async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showAppChoiceSheet<String?>(
      context,
      title: l10n.repairsFilterShop,
      options: [
        (_anyShop, l10n.repairsFilterAnyShop),
        for (final shop in widget.shops) (shop.id, shop.name),
      ],
      selected: _shopId ?? _anyShop,
    );
    if (picked != null && mounted) {
      setState(() => _shopId = picked == _anyShop ? null : picked);
    }
  }

  String? _shopName() {
    for (final shop in widget.shops) {
      if (shop.id == _shopId) return shop.name;
    }
    return null;
  }

  void _apply() {
    final min = RepairFormController.parseCost(_minCost.text);
    final max = RepairFormController.parseCost(_maxCost.text);
    if (!RepairFilter.isCostRangeValid(min, max)) {
      setState(() => _costRangeInvalid = true);
      return;
    }
    Navigator.pop(
      context,
      RepairMoreFilters(
        from: _range?.start,
        to: _range?.end,
        minCost: min,
        maxCost: max,
        shopId: _shopId,
      ),
    );
  }

  void _reset() => Navigator.pop(context, const RepairMoreFilters());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    final range = _range;
    final costFormatter = FilteringTextInputFormatter.allow(
      RegExp('[0-9٠-٩۰-۹.,٫]'),
    );
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpace.s4,
        end: AppSpace.s4,
        bottom: AppSpace.s4 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.repairsMoreFilters,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpace.s4),
            PickerField(
              label: l10n.repairsFilterDateRange,
              value: range == null
                  ? null
                  : l10n.repairsDateRangeValue(
                      formatDate(range.start, language),
                      formatDate(range.end, language),
                    ),
              trailingIcon: Icons.date_range_rounded,
              onTap: _pickRange,
            ),
            const SizedBox(height: AppSpace.s4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _minCost,
                    label: l10n.repairsFilterMinCost,
                    suffixText: l10n.unitEgp,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [costFormatter],
                    errorText: _costRangeInvalid
                        ? l10n.repairsCostRangeInvalid
                        : null,
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: AppTextField(
                    controller: _maxCost,
                    label: l10n.repairsFilterMaxCost,
                    suffixText: l10n.unitEgp,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [costFormatter],
                    textInputAction: TextInputAction.done,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s4),
            PickerField(
              label: l10n.repairsFilterShop,
              value: _shopName() ?? l10n.repairsFilterAnyShop,
              leading: const Icon(Icons.store_rounded),
              onTap: _pickShop,
            ),
            const SizedBox(height: AppSpace.s6),
            AppPrimaryButton(
              label: l10n.repairsApplyFilters,
              onPressed: _apply,
            ),
            const SizedBox(height: AppSpace.s2),
            AppTextButton(label: l10n.repairsResetFilters, onPressed: _reset),
          ],
        ),
      ),
    );
  }
}
