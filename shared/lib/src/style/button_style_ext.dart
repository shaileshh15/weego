import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

extension ButtonStyleExt on ButtonStyle {
  ButtonStyle elevatedButtonStyleSecondarySm(BuildContext context) {
    return copyWith(
      backgroundColor: WidgetStateProperty.all(
        context.theme.colorScheme.secondaryContainer,
      ),
      foregroundColor: WidgetStateProperty.all(
        context.theme.colorScheme.onPrimary,
      ),
      textStyle: WidgetStateProperty.all(
        TextStyle().styleProximaNova(context, fontSize: 14),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(
          vertical: 8,
          horizontal: 12,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}
