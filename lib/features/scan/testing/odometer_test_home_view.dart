import 'package:flutter/material.dart';

import '../../../core/models/odometer_reading.dart';
import '../views/scan_view.dart';
import 'test_car_repository.dart';

/// Temporary debug-only screen to exercise the odometer flow before the
/// authentication and car-selection screens are connected.
class OdometerTestHomeView extends StatefulWidget {
  const OdometerTestHomeView({super.key});

  @override
  State<OdometerTestHomeView> createState() => _OdometerTestHomeViewState();
}

class _OdometerTestHomeViewState extends State<OdometerTestHomeView> {
  final TestCarRepository _repository = TestCarRepository();

  Future<void> _openScan() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ScanView(
          arguments: ScanRouteArguments(
            car: _repository.testCar,
            carRepository: _repository,
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _reset() {
    setState(_repository.reset);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Odometer UI Test'),
        actions: [
          IconButton(
            tooltip: 'Reset test data',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.science_outlined),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'TEST MODE ONLY\nAll readings are stored temporarily in memory. Nothing is uploaded to Firebase.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Selected test car'),
                    const SizedBox(height: 8),
                    Text(
                      _repository.testCar.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    const Text('Current odometer'),
                    Text(
                      '${_repository.currentOdometer} km',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text('Last reading: ${_formatDate(_repository.lastReadingDate)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _openScan,
              icon: const Icon(Icons.speed),
              label: const Text('Open odometer feature'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset test data'),
            ),
            const SizedBox(height: 24),
            Text('Test scenarios', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text('• Enter a value lower than 120000: it should be rejected.\n'
                '• Enter a normal higher value: it should be saved.\n'
                '• Enter an unusually high value: a warning should ask for confirmation.\n'
                '• Try camera or gallery to test OCR.'),
            const SizedBox(height: 24),
            Text('Saved test readings', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_repository.readings.isEmpty)
              const Text('No readings saved yet.')
            else
              ..._repository.readings.map(
                (reading) => Card(
                  child: ListTile(
                    leading: Icon(
                      reading.source == ReadingSource.camera
                          ? Icons.camera_alt_outlined
                          : Icons.edit_outlined,
                    ),
                    title: Text('${reading.value} km'),
                    subtitle: Text(
                      '${reading.source.name} • ${_formatDate(reading.date)}',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
