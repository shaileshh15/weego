// Create this file at admin/lib/src/utils/form_validation.dart

/// Enum for common validation regex patterns with error messages
enum ValidationPattern {
  email(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$', 'Please enter a valid email address'),
  phone(r'^\d{10}$', 'Phone number must be 10 digits'),
  aadhar(r'^\d{12}$', 'Aadhar number must be 12 digits'),
  pan(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$', 'Please enter a valid PAN number'),
  name(r'^[a-zA-Z\s]{2,30}$', 'Name must be 2-30 characters (letters only)'),
  pincode(r'^\d{6}$', 'PIN code must be 6 digits'),
  licenseNumber(r'^[A-Z0-9]{8,16}$', 'Please enter a valid license number');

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

/// Form validation manager with regex validation
class FormValidationManager {
  final Map<String, FormFieldConfig> fieldConfigs;

  const FormValidationManager({
    required this.fieldConfigs,
  });

  String? validateField(String fieldName, String? value) {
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
}