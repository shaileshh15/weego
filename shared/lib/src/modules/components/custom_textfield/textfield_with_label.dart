import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared/shared.dart';

class TextFieldWithLabel extends StatelessWidget with LogMixin {
  TextFieldWithLabel({
    super.key,
    required this.label,
    this.placeholder = "",
    this.value,
    this.validator,
    this.onChanged,
    this.onTap,
    this.keyboardType = TextInputType.text,
    this.textInputFormatter,
    this.enable = true,
    this.controller,
    this.errorText,
    this.isExpanded = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.postfixIcon,
    this.onPostfixIconTap,
    this.autoValidateMode,
    this.readOnly = false
  });

  final double intrinsicWidth = 250;
  final bool enable;
  final String label;
  final String placeholder;
  final String? errorText;
  final String? value;
  String? Function(String?)? validator;
  Function(String?)? onChanged;
  Function()? onTap;
  TextInputType keyboardType;
  List<TextInputFormatter>? textInputFormatter;
  TextEditingController? controller;
  final bool isExpanded;
  final int maxLines;
  final Icon? prefixIcon;
  final Icon? postfixIcon;
  final Function()? onPostfixIconTap;
  final bool readOnly;
  final AutovalidateMode? autoValidateMode;

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      stepWidth: isExpanded ? double.infinity : fieldWidth(context.isDesktop),
      child: TextFormField(
        controller: controller,
        enabled: enable,
        initialValue: value,
        keyboardType: keyboardType,
        inputFormatters: textInputFormatter,
        onChanged: onChanged,
        style: TextStyle().descriptionStyle(context),
        maxLines: maxLines,
        autovalidateMode: autoValidateMode,
        decoration: InputDecoration(
          fillColor: context.theme.colorScheme.onPrimary,
          filled: true,
          hintText: placeholder,
          labelText: label,
          errorText: errorText,
          hintStyle: TextStyle().descriptionStyle(context, fontSize: 12),
          focusColor: context.theme.colorScheme.primary,
          prefixIcon: prefixIcon,
          suffixIcon: postfixIcon != null
              ? InkWell(
            onTap: onPostfixIconTap,
            child: postfixIcon,
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onTap: onTap,
        readOnly: readOnly,
        validator: validator, // Use the passed validator here
      ),
    );
  }
}

// @override
// Widget build(BuildContext context) {
//   return IntrinsicWidth(
//     stepWidth: intrinsicWidth,
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle().descriptionStyle(context),
//         ),
//         const SizedBox(height: 4),
//         TextFormField(
//           controller: controller,
//           enabled: enable,
//           initialValue: value,
//           keyboardType: keyboardType,
//           inputFormatters: textInputFormatter,
//           onChanged: onChanged,
//           style: TextStyle().descriptionStyle(context),
//           decoration: InputDecoration(
//             fillColor: context.theme.colorScheme.onPrimary,
//             filled: true,
//             hintText: placeholder,
//             hintStyle: TextStyle().descriptionStyle(context, fontSize: 12),
//             focusColor: context.theme.colorScheme.primary,
//           ),
//           onTap: onTap,
//           validator: validator, // Use the passed validator here
//         ),
//       ],
//     ),
//   );
// }
//}
