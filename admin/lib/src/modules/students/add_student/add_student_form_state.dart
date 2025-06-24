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
          firstName: "State Name",
          parents: [
            Parents(id: 1, guardianLabel: "Father/Guardian", iOptional: false),
            Parents(id: 2, guardianLabel: "Mother", iOptional: true)
          ],
        ),
        //createdAt: DateTime.now()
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
        },
        validationErrors: {},
        validationManager: FormValidationManager(
          fieldConfigs: {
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
            'phoneNumber': FormFieldConfig(
              fieldName: 'Driver Phone',
              isRequired: true,
              validationPattern: ValidationPattern.phone,
            ),
            'admissionNo': FormFieldConfig(
              fieldName: "admissionNo",
              isRequired: true,
              validationPattern: ValidationPattern.alphaNumericWithSpecialCharacters,
            ),
          },
        ),
      );
}
