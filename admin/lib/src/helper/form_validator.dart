
import 'package:resources/resources.dart';

// form_validators.dart
class FormValidators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return S.current.fieldRequired(fieldName);
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return S.current.emailRequired;
    }
    final emailRegex = RegExp(
        r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$');
        if (!emailRegex.hasMatch(value)) {
    return S.current.enterValidEmail;
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return S.current.phoneNumberRequired;
    }
    if (value.length < 10) {
      return S.current.phoneNumberMinDigits;
    }
    return null;
  }

  static String? validatePincode(String? value) {
    if (value == null || value.isEmpty) {
      return S.current.pincodeRequired;
    }
    if (value.length != 6 || int.tryParse(value) == null) {
      return S.current.enterValid6DigitPincode;
    }
    return null;
  }
}