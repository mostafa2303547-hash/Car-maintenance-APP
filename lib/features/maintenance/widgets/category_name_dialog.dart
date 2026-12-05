import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../controllers/categories_controller.dart';

/// Asks for a custom category name, to add or rename a category. [onSave]
/// checks and saves the name (through the controller) and returns why it
/// was not accepted, or null when it was saved. Holds no rules itself.
class CategoryNameDialog extends StatefulWidget {
  const CategoryNameDialog({
    super.key,
    required this.title,
    this.initialName = '',
    required this.onSave,
  });

  final String title;
  final String initialName;
  final Future<CategoryNameError?> Function(String name) onSave;

  /// The longest name accepted by the field.
  static const maxLength = 30;

  /// Shows the dialog. Completes with true when the name was saved.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    String initialName = '',
    required Future<CategoryNameError?> Function(String name) onSave,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => CategoryNameDialog(
        title: title,
        initialName: initialName,
        onSave: onSave,
      ),
    );
    return saved ?? false;
  }

  @override
  State<CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<CategoryNameDialog> {
  late final _name = TextEditingController(text: widget.initialName);
  CategoryNameError? _error;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final error = await widget.onSave(_name.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _error = error;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = _error;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          LengthLimitingTextInputFormatter(CategoryNameDialog.maxLength),
        ],
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: l10n.categoryFieldName,
          errorText: switch (error) {
            null => null,
            CategoryNameError.empty => l10n.categoryErrorNameEmpty,
            CategoryNameError.taken => l10n.categoryErrorNameTaken,
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.partFormCancel),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: Text(l10n.partFormSave),
        ),
      ],
    );
  }
}
