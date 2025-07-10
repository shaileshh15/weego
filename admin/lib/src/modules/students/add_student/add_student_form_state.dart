part of 'add_student_form_bloc.dart';

@freezed
sealed class AddStudentFormState with _$AddStudentFormState {
  // const factory AddStudentFormState({
  //   required StudentInfo studentInfo,
  //   required bool isSubmitting,
  //   required bool isSuccess,
  //   required Option<String> errorMessage,
  // }) = _StudentFormState;
  //
  // factory AddStudentFormState.initial() => AddStudentFormState(
  //   studentInfo: StudentInfo.empty(),
  //   isSubmitting: false,
  //   isSuccess: false,
  //   errorMessage: none(),
  // );
  const factory AddStudentFormState({
    required StudentInfo studentInfo,
    required bool isSubmitting,
    required bool isLoading,
    required bool isSuccess,
    required List<Grade> listOfGrades,
    required Map<String, String?> fieldErrors,
    required Option<String> errorMessage,
    required bool isFormValid,
    required Map<String, TextEditingController> controllers,
    required Map<String, String?> validationErrors,
    required FormValidationManager validationManager,
  }) = _AddStudentFormState;

  factory AddStudentFormState.initial() => AddStudentFormState(
        studentInfo: StudentInfo(
          firstName: "",
          parents: [
            Parents(id: 1, guardianLabel: "Father/Guardian", iOptional: false),
            Parents(id: 2, guardianLabel: "Mother", iOptional: true)
          ],
        ),
        isSubmitting: false,
        isLoading: false,
        isSuccess: false,
        listOfGrades: [],
        fieldErrors: {},
        errorMessage: none(),
        isFormValid: false,
        controllers: {
          'firstName': TextEditingController(),
          'lastName': TextEditingController(),
          'admissionNo': TextEditingController(),
          'dateOfBirth': TextEditingController(),
          // Parent 1 (Father/Guardian) controllers
          'parent1FirstName': TextEditingController(),
          'parent1LastName': TextEditingController(),
          'parent1Email': TextEditingController(),
          'parent1PhoneNumber': TextEditingController(),
          // Parent 2 (Mother) controllers
          'parent2FirstName': TextEditingController(),
          'parent2LastName': TextEditingController(),
          'parent2Email': TextEditingController(),
          'parent2PhoneNumber': TextEditingController(),
          // Address controllers
          'addressLine1': TextEditingController(),
          'addressLine2': TextEditingController(),
          'area': TextEditingController(),
          'city': TextEditingController(),
          'state': TextEditingController(),
          'country': TextEditingController(),
          'pinCode': TextEditingController(),
        },
        validationErrors: {},
        validationManager: FormValidationManager(
          fieldConfigs: {
            // Student Information
            'firstName': FormFieldConfig(
              fieldName: S.current.firstName,
              isRequired: true,
              validationPattern: ValidationPattern.name,
            ),
            'lastName': FormFieldConfig(
              fieldName: S.current.lastName,
              isRequired: true,
              validationPattern: ValidationPattern.name,
            ),
            'admissionNo': FormFieldConfig(
              fieldName: "Admission Number",
              isRequired: true,
              validationPattern: ValidationPattern.alphaNumericWithSpecialCharacters,
            ),
            'dateOfBirth': FormFieldConfig(
              fieldName: "Date of Birth",
              isRequired: true,
            ),
            'gender': FormFieldConfig(
              fieldName: "Gender",
              isRequired: true,
            ),
            'grade': FormFieldConfig(
              fieldName: "Grade",
              isRequired: true,
            ),
            // Parent 1 (Father/Guardian) - Required
            'parent1FirstName': FormFieldConfig(
              fieldName: "Father/Guardian First Name",
              isRequired: true,
              validationPattern: ValidationPattern.name,
            ),
            'parent1LastName': FormFieldConfig(
              fieldName: "Father/Guardian Last Name",
              isRequired: true,
              validationPattern: ValidationPattern.name,
            ),
            'parent1Email': FormFieldConfig(
              fieldName: "Father/Guardian Email",
              isRequired: true,
              validationPattern: ValidationPattern.email,
            ),
            'parent1PhoneNumber': FormFieldConfig(
              fieldName: "Father/Guardian Phone",
              isRequired: true,
              validationPattern: ValidationPattern.phone,
            ),
            // Parent 2 (Mother) - Optional
            'parent2FirstName': FormFieldConfig(
              fieldName: "Mother First Name",
              isRequired: false,
              validationPattern: ValidationPattern.name,
            ),
            'parent2LastName': FormFieldConfig(
              fieldName: "Mother Last Name",
              isRequired: false,
              validationPattern: ValidationPattern.name,
            ),
            'parent2Email': FormFieldConfig(
              fieldName: "Mother Email",
              isRequired: false,
              validationPattern: ValidationPattern.email,
            ),
            'parent2PhoneNumber': FormFieldConfig(
              fieldName: "Mother Phone",
              isRequired: false,
              validationPattern: ValidationPattern.phone,
            ),
            // Address Fields
            'addressLine1': FormFieldConfig(
              fieldName: "Address Line 1",
              isRequired: true,
            ),
            'addressLine2': FormFieldConfig(
              fieldName: "Address Line 2",
              isRequired: false,
            ),
            'area': FormFieldConfig(
              fieldName: "Area",
              isRequired: true,
            ),
            'city': FormFieldConfig(
              fieldName: "City",
              isRequired: true,
              validationPattern: ValidationPattern.name,
            ),
            'state': FormFieldConfig(
              fieldName: "State",
              isRequired: true,
              validationPattern: ValidationPattern.name,
            ),
            'address.pinCode': FormFieldConfig(
              fieldName: "PIN Code",
              isRequired: true,
              validationPattern: ValidationPattern.pincode,
            ),
          },
        ),
      );
}
