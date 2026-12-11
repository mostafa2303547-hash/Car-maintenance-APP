import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;

import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/categories_controller.dart';

/// The longest custom category name the field accepts.
const categoryNameMaxLength = 30;

/// Asks for a custom category name, to add or rename one, in the app's
/// adaptive dialog. [onSave] checks and saves the name (through the
/// controller) and returns why it was not accepted, or null when it was
/// saved. Returns true when saved.
Future<bool> showCategoryNameDialog(
  BuildContext context, {
  required String title,
  String initialName = '',
  required CategoryNameError? Function(String name) onSave,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAppTextDialog(
    context,
    title: title,
    label: l10n.categoryFieldName,
    saveLabel: l10n.partFormSave,
    initialValue: initialName,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [LengthLimitingTextInputFormatter(categoryNameMaxLength)],
    onSave: (name) => switch (onSave(name)) {
      null => null,
      CategoryNameError.empty => l10n.categoryErrorNameEmpty,
      CategoryNameError.taken => l10n.categoryErrorNameTaken,
    },
  );
}
