import 'package:flutter/material.dart';
import 'package:flutter_date_range_picker/flutter_date_range_picker.dart';
import 'package:intl/intl.dart';

class CustomDateRangePickerWidget extends StatefulWidget {
  final DateRange? initialDateRange;
  final Function(DateRange) onRangeSelected;

  const CustomDateRangePickerWidget({
    super.key,
    this.initialDateRange,
    required this.onRangeSelected,
  });

  @override
  State<CustomDateRangePickerWidget> createState() =>
      _CustomDateRangePickerWidgetState();
}

class _CustomDateRangePickerWidgetState
    extends State<CustomDateRangePickerWidget> {
  final DateFormat _dateFormatter = DateFormat('MMM dd');
  late DateRange _selectedRange;

  @override
  void initState() {
    super.initState();
    // Initialize with provided date range or default to current date
    _selectedRange = widget.initialDateRange ??
        DateRange(
          DateTime.now(),
          DateTime.now(),
        );
  }

  @override
  Widget build(BuildContext context) {
    // Use initial range or default to current date
    final DateRange displayRange = widget.initialDateRange ??
        DateRange(
          DateTime.now(),
          DateTime.now(),
        );

    return GestureDetector(
      onTap: () => _showDateRangePicker(context, displayRange),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                _getDisplayText(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Colors.grey,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  String _getDisplayText() {
    if (_selectedRange.start.year == _selectedRange.end.year &&
        _selectedRange.start.month == _selectedRange.end.month &&
        _selectedRange.start.day == _selectedRange.end.day) {
      return _dateFormatter.format(_selectedRange.start);
    }
    return "${_dateFormatter.format(_selectedRange.start)} - ${_dateFormatter.format(_selectedRange.end)}";
  }

  void _showDateRangePicker(
      BuildContext context, DateRange currentRange) async {
    final DateRange? result = await showDateRangePickerDialogOnWidget(
      context: context,
      delta: Offset(-350, 80),
      pickerBuilder: (context, onDateRangeChanged) {
        return DateRangePickerWidget(
          doubleMonth: true,
          //maximumDateRangeLength: 10,
          minimumDateRangeLength: 3,
          initialDateRange: DateRange(DateTime.now(), DateTime.now()),
          disabledDates: [DateTime(2023, 11, 20)],
          onDateRangeChanged: onDateRangeChanged,
        );
      },
      widgetContext: context,
    );

    if (result != null) {
      setState(() {
        _selectedRange = result;
      });
      widget.onRangeSelected(result);
    }
  }
}
