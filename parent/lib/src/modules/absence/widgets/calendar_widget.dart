// parent/lib/src/modules/absence_notification/widgets/calendar_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarWidget extends StatelessWidget {
  final DateTime selectedMonth;
  final DateTime? selectedDate;
  final List<DateTime> markedDates;
  final Function(DateTime) onMonthChanged;
  final Function(DateTime) onDateSelected;

  const CalendarWidget({
    super.key,
    required this.selectedMonth,
    required this.selectedDate,
    required this.markedDates,
    required this.onMonthChanged,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildMonthSelector(),
        const SizedBox(height: 20),
        _buildWeekdayHeaders(),
        const SizedBox(height: 10),
        _buildCalendarGrid(),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Previous month button
        _buildNavigationButton(
          icon: Icons.chevron_left,
          onTap: () => onMonthChanged(
            DateTime(selectedMonth.year, selectedMonth.month - 1),
          ),
        ),

        // Month and year display
        Expanded(
          child: Column(
            children: [
              Text(
                DateFormat('MMMM').format(selectedMonth),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold
                ),
              ),
              Text(
                selectedMonth.year.toString(),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),

        // Next month button
        _buildNavigationButton(
          icon: Icons.chevron_right,
          onTap: () => onMonthChanged(
            DateTime(selectedMonth.year, selectedMonth.month + 1),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: IconButton(
        icon: Icon(icon),
        onPressed: onTap,
        color: Colors.black,
      ),
    );
  }

  Widget _buildWeekdayHeaders() {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: weekdays.map((day) {
        return SizedBox(
          width: 40,
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid() {
    // Calculate first day of grid (may be from previous month)
    final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final firstDayOffset = (firstDay.weekday - 1) % 7;
    final startDate = firstDay.subtract(Duration(days: firstDayOffset));

    // Create list of dates to display (6 weeks = 42 days)
    final dates = List.generate(
      42,
      (index) => startDate.add(Duration(days: index))
    );

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: dates.length,
      itemBuilder: (context, index) {
        final date = dates[index];
        final isCurrentMonth = date.month == selectedMonth.month;
        final isToday = _isSameDay(date, DateTime.now());
        final isSelected = selectedDate != null && _isSameDay(date, selectedDate!);

        // Check for marked dates
        final markings = markedDates
            .where((markedDate) => _isSameDay(markedDate, date))
            .toList();

        return _buildDateCell(
          date: date,
          isCurrentMonth: isCurrentMonth,
          isToday: isToday,
          isSelected: isSelected,
          markings: markings.length,
        );
      },
    );
  }

  Widget _buildDateCell({
    required DateTime date,
    required bool isCurrentMonth,
    required bool isToday,
    required bool isSelected,
    required int markings,
  }) {
    final backgroundColor = isSelected
        ? const Color(0xFF76B947)
        : Colors.transparent;

    final textColor = isSelected
        ? Colors.white
        : isCurrentMonth
            ? Colors.black
            : Colors.grey[400]!;

    return GestureDetector(
      onTap: () {
        if (isCurrentMonth) {
          onDateSelected(date);
        }
      },
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              date.day.toString(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            if (markings > 0)
              _buildMarkings(markings, isSelected),
          ],
        ),
      ),
    );
  }

  Widget _buildMarkings(int count, bool isSelected) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count > 3 ? 3 : count,
        (index) => Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected
                ? Colors.white
                : _getMarkingColor(index),
          ),
        ),
      ),
    );
  }

  Color _getMarkingColor(int index) {
    final colors = [
      Colors.purple[300]!,
      Colors.blue[300]!,
      Colors.green[300]!,
    ];
    return colors[index % colors.length];
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}