import 'package:flutter/material.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:shared/shared.dart';

class PhoneNumberTextField extends StatelessWidget {
  PhoneNumberTextField({
    super.key,
    required this.label,
    required this.placeholder,
    this.errorMsg,
    required this.value,
    this.validator,
    this.onChanged,
    this.onTap,
  });

  String label;
  String placeholder;
  String? errorMsg;
  String value;
  String? Function(PhoneNumber?)? validator;
  Function(PhoneNumber?)? onChanged;
  Function()? onTap; // Add validator parameter

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fieldWidth(context.isDesktop),
      child: PhoneFormField(
        initialValue: PhoneNumber.parse('+91'),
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
