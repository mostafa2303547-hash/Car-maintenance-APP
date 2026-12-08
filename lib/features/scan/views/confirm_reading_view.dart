import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/models/odometer_reading.dart';
import '../../../l10n/app_localizations.dart';

class ReadingInput {
  const ReadingInput({required this.value, required this.source});

  final int value;
  final ReadingSource source;
}

class ConfirmReadingView extends StatefulWidget {
  const ConfirmReadingView({super.key, this.image, this.detectedNumber});

  final File? image;
  final String? detectedNumber;

  @override
  State<ConfirmReadingView> createState() => _ConfirmReadingViewState();
}

class _ConfirmReadingViewState extends State<ConfirmReadingView> {
  late final TextEditingController _numberController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(
      text: widget.detectedNumber ?? '',
    );
  }

  void _confirm() {
    final value = int.tryParse(_numberController.text.trim());
    if (value == null || value < 0) {
      setState(() => _error = AppLocalizations.of(context)!.readingInvalid);
      return;
    }

    Navigator.pop(
      context,
      ReadingInput(
        value: value,
        source: widget.image == null
            ? ReadingSource.manual
            : ReadingSource.camera,
      ),
    );
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.confirmReadingTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.image != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Image.file(
                    widget.image!,
                    height: 220,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: AppSpace.s4),
              ],
              TextField(
                controller: _numberController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.odometerReadingLabel,
                  suffixText: 'km',
                  errorText: _error,
                ),
              ),
              const SizedBox(height: AppSpace.s4),
              FilledButton(
                onPressed: _confirm,
                child: Text(l10n.confirmReadingButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
