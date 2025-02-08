import 'package:flutter/material.dart';

class TimeRangeSelector extends StatelessWidget {
  final String selectedTimeRange;
  final Function(String) onSelectionChanged;

  const TimeRangeSelector({
    super.key,
    required this.selectedTimeRange,
    required this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'Tuần này', label: Text('Tuần này')),
        ButtonSegment(value: 'Tháng này', label: Text('Tháng này')),
        ButtonSegment(value: '6 tháng', label: Text('6 tháng')),
      ],
      selected: {selectedTimeRange},
      onSelectionChanged: (Set<String> newValue) {
        onSelectionChanged(newValue.first);
      },
    );
  }
}