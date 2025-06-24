
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LicensePlateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue
      ) {
    // Remove any spaces or special characters from the input
    final newText = newValue.text.replaceAll(RegExp(r'[ -]'), '');

    String formattedText = '';
    int selectionIndex = 0;

    // Format the text with spaces
    for (int i = 0; i < newText.length; i++) {
      // Add character
      formattedText += newText[i];

      // Add spaces after positions 2, 4, and 6 (if not at the end)
      if ((i == 1 || i == 3 || i == 5) && i < newText.length - 1) {
        formattedText += ' ';
      }
    }

    // Calculate new cursor position
    selectionIndex = formattedText.length;
    if (newValue.selection.start > 0) {
      selectionIndex = newValue.selection.start + (formattedText.length - newText.length);
      if (selectionIndex > formattedText.length) {
        selectionIndex = formattedText.length;
      }
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class LowerCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toLowerCase(),
      selection: newValue.selection,
    );
  }
}