// Create this in admin/lib/src/utils/form_validation.dart

/// Enum for common validation regex patterns
enum ValidationPattern {
  email(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$', 'Please enter a valid email address'),
  phone(r'^\d{10}$', 'Phone number must be 10 digits'),
  aadhar(r'^\d{12}$', 'Aadhar number must be 12 digits'),
  pan(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$', 'Please enter a valid PAN number'),
  name(r'^[a-zA-Z\s]{2,30}$', 'Name must be 2-30 characters (letters only)'),
  pincode(r'^\d{6}$', 'PIN code must be 6 digits'),
  licenseNumber(r'^[A-Z0-9\s\-\.\/]{8,16}$', 'Please enter a valid license number'),
  alphaNumeric(r'^[a-zA-Z0-9]+$', 'Only alphanumeric characters are allowed'),
  // indian vehicle number plate format with spaces.
  // Example : KA 01 AB 1234
  numberPlate(r'^[A-Z]{2}\s?\d{2}\s?[A-Z]{1,2}\s?\d{4}$', 'Please enter a valid number plate'),
 // numberPlate(r'^[A-Z]{2}\d{2}[A-Z]{1,2}\d{4}$', 'Please enter a valid number plate'),
  number(r'^\d+$', 'Only numeric values are allowed'),
  general(r'^[a-zA-Z0-9\s\-\.]+$', 'Only alphanumeric characters, spaces, dashes, and dots are allowed'),
  //Can you allow the /  \ as well

  alphaNumericWithSpecialCharacters(r'^[a-zA-Z0-9\s\-\.\/]+$', 'Only alphanumeric characters, spaces, dashes, and dots are allowed');

  final String pattern;
  final String errorMessage;

  const ValidationPattern(this.pattern, this.errorMessage);
}

/// Definition for custom validation functions
typedef ValidationFunction = String? Function(String? value);

/// Form field configuration class
class FormFieldConfig {
  final String fieldName;
  final bool isRequired;
  final ValidationFunction? customValidator;
  final ValidationPattern? validationPattern;
  final String? regexPattern;
  final String? regexErrorMessage;

  const FormFieldConfig({
    required this.fieldName,
    this.isRequired = true,
    this.customValidator,
    this.validationPattern,
    this.regexPattern,
    this.regexErrorMessage,
  });
}

/// Form validation manager with regex validation and server error handling
class FormValidationManager {
  final Map<String, FormFieldConfig> fieldConfigs;
  Map<String, String> serverErrors = {};

  FormValidationManager({
    required this.fieldConfigs,
    Map<String, String>? initialServerErrors,
  }) {
    if (initialServerErrors != null) {
      serverErrors = initialServerErrors;
    }
  }

  /// Updates server errors from API response
  void updateServerErrors(Map<String, dynamic> errorMap) {
    serverErrors.clear();

    errorMap.forEach((key, value) {
      // Convert snake_case to camelCase for field matching
      final camelCaseKey = _snakeToCamelCase(key);

      // Handle errors that come as lists of strings
      if (value is List) {
        serverErrors[camelCaseKey] = value.join(", ");
      } else if (value is String) {
        serverErrors[camelCaseKey] = value;
      }
    });
  }

  /// Clears all server errors
  void clearServerErrors() {
    serverErrors.clear();
  }

  /// Clears server error for a specific field
  void clearFieldError(String fieldName) {
    serverErrors.remove(fieldName);
  }

  /// Validates a field considering both client and server validations
  String? validateField(String fieldName, String? value, {bool clearErrorOnValidation = false}) {
    // Clear server error if the field is being validated again
    // This means user has changed the field
    if (clearErrorOnValidation && serverErrors.containsKey(fieldName)) {
      serverErrors.remove(fieldName);
    }

    // Check if there's a server error for this field
    if (serverErrors.containsKey(fieldName)) {
      return serverErrors[fieldName];
    }

    final config = fieldConfigs[fieldName];
    if (config == null) return null;

    // If field is not required and empty, skip validation
    if (!config.isRequired && (value == null || value.isEmpty)) {
      return null;
    }

    // Default validation for required fields
    if (config.isRequired && (value == null || value.isEmpty)) {
      return 'Please enter ${config.fieldName}';
    }

    // If field has a custom validator, use it
    if (config.customValidator != null) {
      final customValidation = config.customValidator!(value);
      if (customValidation != null) return customValidation;
    }

    // If using predefined validation pattern from enum
    if (config.validationPattern != null && value != null && value.isNotEmpty) {
      final regex = RegExp(config.validationPattern!.pattern);
      if (!regex.hasMatch(value)) {
        return config.regexErrorMessage ?? config.validationPattern!.errorMessage;
      }
    }

    // If using custom regex pattern
    else if (config.regexPattern != null && value != null && value.isNotEmpty) {
      final regex = RegExp(config.regexPattern!);
      if (!regex.hasMatch(value)) {
        return config.regexErrorMessage ?? 'Invalid ${config.fieldName} format';
      }
    }

    return null;
  }

  /// Converts snake_case to camelCase
  String _snakeToCamelCase(String input) {
    return input.replaceAllMapped(
        RegExp(r'_([a-z])'),
            (match) => match.group(1)!.toUpperCase()
    );
  }
}