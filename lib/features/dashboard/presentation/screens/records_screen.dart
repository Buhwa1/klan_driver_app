
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/dashboard_providers.dart';

class RecordsScreen extends ConsumerStatefulWidget {
  final String area;

  const RecordsScreen({super.key, required this.area});

  @override
  ConsumerState<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends ConsumerState<RecordsScreen> {
  int page = 1;

  String get title => widget.area
      .replaceAll('_', ' ')
      .split(' ')
      .map((word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(
      recordsProvider((area: widget.area, page: page)),
    );

    return Scaffold(
      appBar: AppBar(title: Text('$title Records')),
      body: recordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Unable to load records.'),
              TextButton(
                onPressed: () => ref.invalidate(
                  recordsProvider((area: widget.area, page: page)),
                ),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
        data: (response) {
          if (response.records.isEmpty) {
            return const Center(child: Text('No records available.'));
          }

          final hasNextPage = page * response.pageSize < response.total;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${response.total} total records'),
                    Text('Page ${response.page}'),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: response.records.length,
                  itemBuilder: (context, index) {
                    final record = response.records[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: record.entries
                              .where((entry) => entry.key != 'id')
                              .map((entry) => _RecordField(
                                    label: _formatLabel(entry.key),
                                    value: _formatValue(entry.value),
                                  ))
                              .toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton(
                      onPressed: page > 1
                          ? () => setState(() => page--)
                          : null,
                      child: const Text('Previous'),
                    ),
                    ElevatedButton(
                      onPressed: hasNextPage
                          ? () => setState(() => page++)
                          : null,
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RecordField extends StatelessWidget {
  final String label;
  final String value;

  const _RecordField({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatLabel(String key) {
  return key
      .replaceAll('_', ' ')
      .split(' ')
      .map((word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

String _formatValue(dynamic value) {
  if (value == null) return 'N/A';
  if (value is bool) return value ? 'Yes' : 'No';
  if (value is Map || value is List) return value.toString();
  return value.toString();
}
