import 'package:domain/domain.dart';
import 'package:resources/resources.dart';

mixin Validator {
  // Email validation
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    } else if (!RegExp(r'^.+@[a-zA-Z]+\.{1}[a-zA-Z]+(\.{0,1}[a-zA-Z]+)$')
        .hasMatch(value)) {
      return S.current.emailError;
    }
    return null;
  }

  // Password validation
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return S.current.passwordRequiredError;
    } else if (value.length < 6) {
      return S.current.passwordError;
    }
    return null;
  }

  // Confirm password validation
  String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return S.current.confirmRequiredError;
    } else if (value != password) {
      return S.current.confirmPasswordError;
    }
    return null;
  }

  // Name validation
  String? validateIsEmpty(String? value, String type) {
    // print("$type : $value");
    if (value == null || value.isEmpty) {
      return '$type is required';
    }
    return null;
  }

  // Name validation
  String? validateGender(Gender? value, String type) {
    if (value == null || value == Gender.empty) {
      return '$type is required';
    }
    return null;
  }

  // Name validation
  String? validateGrade(Grade? value, String type) {
    if (value == null) {
      return '$type is required';
    }
    return null;
  }

  // validate Relationship
  String? validateRelationship(Relationship? value, String type) {
    if (value == null || value == Relationship.empty) {
      return '$type is required';
    }
    return null;
  }

  // Name validation
  String? validateLastName(String? value) {
    if (value == null || value.isEmpty) {
      return S.current.lastNameError;
    }
    return null;
  }

  // Address validation
  String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return S.current.addressError;
    }
    return null;
  }

  // City validation
  String? validateCity(String? value) {
    if (value == null || value.isEmpty) {
      return S.current.cityError;
    }
    return null;
  }

  // Name validation
  String? validateIsEmptyandWithRegex(
      String? value, String type, RegExp regex) {
    // print("$type : $value");
    if (value == null || value.isEmpty) {
      return '$type is required';
    } else if (!regex.hasMatch(value)) {
      return 'Invalid $type format';
    }
    return null;
  }

  final RegExp firstNameRegex = RegExp(r"^[a-zA-Z]+$");
  final RegExp lastNameRegex = RegExp(r"^[a-zA-Z]+$");
  final RegExp fullNameRegex = RegExp(r"^[a-zA-Z ]+$");
  final RegExp phoneNumberRegex = RegExp(r"^\+?[0-9]{10,15}$");
  final RegExp emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
  final RegExp onlyNumberRegex = RegExp(r"^[0-9]+$");
  final RegExp birthDateRegex = RegExp(r"^\d{4}-\d{2}-\d{2}$");
  final RegExp pinCodeRegex = RegExp(r"^\d{6}$");
  final RegExp alphaNumeric = RegExp(r"^[a-zA-Z0-9]+$");
}
