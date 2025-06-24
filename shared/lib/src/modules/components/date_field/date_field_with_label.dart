import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

class DateFieldWithLabel extends StatelessWidget {
  final String label;
  final String placeholder;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final Function(DateTime?)? onDateChanged;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String dateFormat;
  final bool allowPastDates;
  final bool allowFutureDates;
  final Icon? calendarIcon;
  //final InputDecoration? inputDecoration;

  const DateFieldWithLabel({
    super.key,
    required this.label,
    required this.placeholder,
    this.controller,
    this.validator,
    this.onDateChanged,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.dateFormat = 'dd/MM/yyyy',
    this.allowPastDates = true,
    this.allowFutureDates = true,
    this.calendarIcon,
   // this.inputDecoration,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final DateTime now = DateTime.now();
        final DateTime effectiveInitialDate = initialDate ?? now;

        // Calculate first date based on preferences
        final DateTime effectiveFirstDate = firstDate ??
            (allowPastDates
                ? now.subtract(const Duration(days: 365 * 100))
                : now);

        // Calculate last date based on preferences
        final DateTime effectiveLastDate = lastDate ??
            (allowFutureDates ? now.add(const Duration(days: 365 * 20)) : now);

        final date = await showDatePicker(
          context: context,
          initialDate: _ensureDateInRange(
              effectiveInitialDate, effectiveFirstDate, effectiveLastDate),
          firstDate: effectiveFirstDate,
          lastDate: effectiveLastDate,
          builder: (context, child) {
            return Theme(
              data: context.theme.copyWith(
                colorScheme: context.theme.colorScheme,
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    textStyle: TextStyle().descriptionStyle(context),
                  ),
                ),
              ),
              child: child!,
            );
          },
        );

        if (date != null) {
          onDateChanged?.call(date);
          if (controller != null) {
            final DateFormat formatter = DateFormat(dateFormat);
            controller!.text = formatter.format(date);
          }
        }
      },
      child: AbsorbPointer(
        child: TextFieldWithLabel(
          label: label,
          placeholder: placeholder,
          controller: controller,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: validator,
          postfixIcon: calendarIcon ?? const Icon(Icons.calendar_month)
          // decoration: inputDecoration,
        ),
      ),
    );
  }

  DateTime _ensureDateInRange(
      DateTime date, DateTime firstDate, DateTime lastDate) {
    if (date.isBefore(firstDate)) {
      return firstDate;
    } else if (date.isAfter(lastDate)) {
      return lastDate;
    }
    return date;
  }
}
