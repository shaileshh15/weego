// import 'package:flutter/material.dart';
// import 'package:phone_form_field/phone_form_field.dart';
// import 'package:shared/shared.dart';
//
// class PhoneNumberTextField extends StatelessWidget with LogMixin {
//   PhoneNumberTextField({
//     super.key,
//     required this.label,
//     required this.placeholder,
//     this.errorMsg,
//     this.value,
//     this.validator,
//     this.onChanged,
//     this.onTap,
//     required this.controller,
//   });
//
//   final String label;
//   final String placeholder;
//   final String? errorMsg;
//   final String? value;
//   final String? Function(PhoneNumber?)? validator;
//   final Function(PhoneNumber?)? onChanged;
//   final Function()? onTap;
//   final PhoneController? controller;
//
//   @override
//   Widget build(BuildContext context) {
//     logD("Building PhoneNumberTextField with controller value: ${controller
//         ?.value}");
//
//     // Use ValueListenableBuilder to rebuild when controller value changes
//     return ValueListenableBuilder<PhoneNumber?>(
//       builder: (context, phoneValue, child) {
//         logD("Phone field rebuilt with value: $phoneValue");
//         return SizedBox(
//           width: fieldWidth(context.isDesktop),
//           child: PhoneFormField(
//             key: ValueKey(phoneValue?.hashCode ?? 0),
//             controller: controller,
//             style: TextStyle().descriptionStyle(context),
//             countrySelectorNavigator: CountrySelectorNavigator
//                 .draggableBottomSheet(
//               backgroundColor: context.theme.colorScheme.surface,
//               searchBoxTextStyle: TextStyle().descriptionStyle(context),
//             ),
//             onChanged: (value) {
//               if (onChanged != null) {
//                 onChanged!(value);
//               }
//             },
//             validator: validator,
//             enabled: true,
//             isCountrySelectionEnabled: true,
//             isCountryButtonPersistent: true,
//             decoration: InputDecoration(
//               labelText: label,
//               hintText: placeholder,
//               hintStyle: TextStyle().descriptionStyle(context, fontSize: 12),
//               errorText: errorMsg,
//               border: const OutlineInputBorder(),
//             ),
//             countryButtonStyle: CountryButtonStyle(
//               textStyle: TextStyle().descriptionStyle(context),
//               showDialCode: true,
//               showIsoCode: false,
//               showFlag: true,
//               flagSize: 16,
//             ),
//             autovalidateMode: AutovalidateMode.onUserInteraction,
//           ),
//         );
//       },
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:shared/shared.dart';

class PhoneNumberTextField extends StatelessWidget with LogMixin {
  PhoneNumberTextField({
    super.key,
    required this.label,
    required this.placeholder,
    this.errorMsg,
    this.value,
    this.validator,
    this.onChanged,
    this.onTap,
    required this.controller,
  });

  String label;
  String placeholder;
  String? errorMsg;
  String? value;
  String? Function(PhoneNumber?)? validator;
  Function(PhoneNumber?)? onChanged;
  Function()? onTap; // Add validator parameter
  PhoneController? controller;

  @override
  Widget build(BuildContext context) {
    logE("################################### ${controller?.value}");
    return SizedBox(
      width: fieldWidth(context.isDesktop),
      child: PhoneFormField(
        key: ObjectKey(controller),
        controller: controller,
        //initialValue: PhoneNumber.parse('+91'),
        style: TextStyle().descriptionStyle(
          context,
        ),
        countrySelectorNavigator: CountrySelectorNavigator.draggableBottomSheet(
          backgroundColor: context.theme.colorScheme.surface,
          searchBoxTextStyle: TextStyle().descriptionStyle(context),
        ),
        onChanged: onChanged,
        validator: validator,
        enabled: true,
        isCountrySelectionEnabled: true,
        isCountryButtonPersistent: true,
        decoration: InputDecoration(
          hintText: "Enter your phone number",
          hintStyle: TextStyle().descriptionStyle(context, fontSize: 12),
          errorText: errorMsg,
          border: const OutlineInputBorder(),
        ),
        countryButtonStyle: CountryButtonStyle(
            textStyle: TextStyle().descriptionStyle(context),
            showDialCode: true,
            showIsoCode: false,
            showFlag: true,
            flagSize: 16),
        autovalidateMode: AutovalidateMode.onUserInteraction,
      ),
    );
  }
}
