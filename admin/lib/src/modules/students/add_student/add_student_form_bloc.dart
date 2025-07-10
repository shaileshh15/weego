import 'package:admin/src/helper/form_validator.dart';
import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:admin/src/modules/students/post.dart';
import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

part 'add_student_form_event.dart';

part 'add_student_form_state.dart';

part 'add_student_form_bloc.freezed.dart';

@Injectable()
class AddStudentFormBloc extends Bloc<AddStudentFormEvent, AddStudentFormState>
    with LogMixin, Validator {
  AddStudentFormBloc(this._getGradesUseCase, this._addStudentUseCase,
      this._getStudentUseCase, this._roleUseCase, this._getUpdateStudentUseCase)
      : super(AddStudentFormState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<AddStudentFormEvent>((event, emit) async {
      switch (event) {
        case _Started _:
          await _initial(event, emit);
        case _StudentFirstNameChanged _:
          await _onStudentFirstNameChanged(event, emit);
        case _StudentLastNameChanged _:
          await _onStudentLastNameChanged(event, emit);
        case _DateOfBirthChanged _:
          await _onDateOfBirthChanged(event, emit);
        case _GenderChanged _:
          await _onGenderChanged(event, emit);
        case _GradeChanged _:
          await _onGradeChanged(event, emit);
        case _AddressLine1Changed _:
          await _onAddressLine1Changed(event, emit);
        case _AddressLine2Changed _:
          await _onAddressLine2Changed(event, emit);
        case _PincodeChanged _:
          await _onPincodeChanged(event, emit);
        case _AreaChanged _:
          await _onAreaChanged(event, emit);
        case _CityChanged _:
          await _onCityChanged(event, emit);
        case _StateChanged _:
          await _onStateChanged(event, emit);
        case _CountryChanged _:
          await _onCountryChanged(event, emit);
        case _AddressChanged _:
          await _onAddressChanged(event, emit);
        case _StudentImageChanged _:
          await _onStudentImageChanged(event, emit);
        case _Submitted _:
          await _onSubmitted(event, emit);
        case _Clear _:
          await _clear(event, emit);
        case _StudentRollNoChanged _:
          await _studentRollNoChanged(event, emit);
        case _LatitudeChanged _:
          await _latituteChanged(event, emit);
        case _LongitudeChanged _:
          await _longitudeChanged(event, emit);
        case _LoadStudent _:
          await _loadStudent(event, emit);
        case _UpdateStudent _:
          await _updateStudent(event, emit);
        case _ErrorShown _:
          emit(state.copyWith(errorMessage: some('')));
      }
    });
  }

  final GetGradesUseCase _getGradesUseCase;
  final AddStudentUseCase _addStudentUseCase;
  final GetStudentUseCase _getStudentUseCase;
  final UpdateStudentUseCase _getUpdateStudentUseCase;
  final UserRoleUseCase _roleUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  // int? schoolId;

  _initial(_Started event, Emitter<AddStudentFormState> emit) async {
    // TODO check if user is admin the select the school first.
    emit(state.copyWith(listOfGrades: await fetchAllGrades()));
  }

  Future<List<Grade>> fetchAllGrades() async {
    final output = await _getGradesUseCase.execute(GetGradesInput(
        schoolId: getSchoolId(_roleUseCase),
        scheduleId: null,
        page: 1,
        perPage: 100));
    List<Grade> grades = [];
    grades.insert(0, Grade(id: 0, label: 'Select Grade'));
    grades.addAll(output.grades);
    return grades;
  }

  _onStudentFirstNameChanged(
    _StudentFirstNameChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    //state.controllers['firstName']?.text = state.controllers['firstName']?.text + event.value;
    final updateStudent = state.studentInfo.copyWith(firstName: event.value);
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onStudentLastNameChanged(
    _StudentLastNameChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    //state.controllers['lastName']?.text = event.value;
    final updateStudent = state.studentInfo.copyWith(lastName: event.value);
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  //  _onStudentIdChanged(
  //     _StudentIdChanged event,
  //     Emitter<AddStudentFormState> emit,
  //     ) {
  //   final error = FormValidators.validateRequired(event.value, 'Student ID');
  //   final errors = Map<String, String?>.from(state.fieldErrors);
  //   errors['studentId'] = error;
  //
  //   emit(state.copyWith(
  //     studentInfo: state.studentInfo.copyWith(studentId: event.value),
  //     fieldErrors: errors,
  //     isFormValid: _checkFormValidity(errors),
  //   ));
  // }

  _onDateOfBirthChanged(
    _DateOfBirthChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(
        dateOfBirth:
            event.value.format(DateTimeFormatConstants.appServerRequest));
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(studentInfo: updateStudent, fieldErrors: errors));
  }

  _onGenderChanged(
    _GenderChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(gender: event.value);
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onGradeChanged(
    _GradeChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo
        .copyWith(grade: event.value.label, gradeId: event.value.id);
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onAddressLine1Changed(
    _AddressLine1Changed event,
    Emitter<AddStudentFormState> emit,
  ) {
    logD("On Address line 1 Changed: ${event.value}");
    final updateStudent = state.studentInfo.copyWith(
        address: state.studentInfo.address?.copyWith(addressLine1: event.value) ??
            Address(addressLine1: event.value));
    final errors = _validateStudent(updateStudent);
    
    // Update controller without triggering onChange
    if (state.controllers['addressLine1']?.text != event.value) {
      state.controllers['addressLine1']?.value = TextEditingValue(
        text: event.value,
        selection: TextSelection.collapsed(offset: event.value.length),
      );
    }
    
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onAddressLine2Changed(
    _AddressLine2Changed event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(
        address: state.studentInfo.address?.copyWith(addressLine2: event.value) ??
            Address(addressLine2: event.value));
    final errors = _validateStudent(updateStudent);
    
    // Update controller without triggering onChange
    if (state.controllers['addressLine2']?.text != event.value) {
      state.controllers['addressLine2']?.value = TextEditingValue(
        text: event.value,
        selection: TextSelection.collapsed(offset: event.value.length),
      );
    }
    
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onPincodeChanged(
    _PincodeChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(
        address: state.studentInfo.address?.copyWith(pinCode: event.value) ??
            Address(pinCode: event.value));
    final errors = _validateStudent(updateStudent);
    
    // Update controller without triggering onChange
    if (state.controllers['pinCode']?.text != event.value) {
      state.controllers['pinCode']?.value = TextEditingValue(
        text: event.value,
        selection: TextSelection.collapsed(offset: event.value.length),
      );
    }
    
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onAreaChanged(
    _AreaChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(
        address: state.studentInfo.address?.copyWith(area: event.value) ??
            Address(area: event.value));
    final errors = _validateStudent(updateStudent);
    
    // Update controller without triggering onChange
    if (state.controllers['area']?.text != event.value) {
      state.controllers['area']?.value = TextEditingValue(
        text: event.value,
        selection: TextSelection.collapsed(offset: event.value.length),
      );
    }
    
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onCityChanged(
    _CityChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(
        address: state.studentInfo.address?.copyWith(city: event.value) ??
            Address(city: event.value));
    final errors = _validateStudent(updateStudent);
    
    // Update controller without triggering onChange
    if (state.controllers['city']?.text != event.value) {
      state.controllers['city']?.value = TextEditingValue(
        text: event.value,
        selection: TextSelection.collapsed(offset: event.value.length),
      );
    }
    
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onStateChanged(
    _StateChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(
        address: state.studentInfo.address?.copyWith(state: event.value) ??
            Address(state: event.value));
    final errors = _validateStudent(updateStudent);
    
    // Update controller without triggering onChange
    if (state.controllers['state']?.text != event.value) {
      state.controllers['state']?.value = TextEditingValue(
        text: event.value,
        selection: TextSelection.collapsed(offset: event.value.length),
      );
    }
    
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onCountryChanged(
    _CountryChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updateStudent = state.studentInfo.copyWith(
        address: state.studentInfo.address?.copyWith(country: event.value) ??
            Address(country: event.value));
    final errors = _validateStudent(updateStudent);
    
    // Update controller without triggering onChange
    if (state.controllers['country']?.text != event.value) {
      state.controllers['country']?.value = TextEditingValue(
        text: event.value,
        selection: TextSelection.collapsed(offset: event.value.length),
      );
    }
    
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _onAddressChanged(
    _AddressChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    final updatedStudent = state.studentInfo.copyWith(
      address: state.studentInfo.address?.copyWith(
        addressLine1: event.value.addressLine1,
        addressLine2: event.value.addressLine2,
        area: event.value.area,
        pinCode: event.value.pinCode,
        state: event.value.state,
        city: event.value.city,
        country: event.value.country,
      ) ?? Address(
        addressLine1: event.value.addressLine1,
        addressLine2: event.value.addressLine2,
        area: event.value.area,
        pinCode: event.value.pinCode,
        state: event.value.state,
        city: event.value.city,
        country: event.value.country,
      ),
    );

    // Update all address controllers
    state.controllers['addressLine1']?.text = event.value.addressLine1 ?? '';
    state.controllers['addressLine2']?.text = event.value.addressLine2 ?? '';
    state.controllers['area']?.text = event.value.area ?? '';
    state.controllers['city']?.text = event.value.city ?? '';
    state.controllers['state']?.text = event.value.state ?? '';
    state.controllers['country']?.text = event.value.country ?? '';
    state.controllers['pinCode']?.text = event.value.pinCode ?? '';

    emit(state.copyWith(
      studentInfo: updatedStudent,
    ));
  }

  _onStudentImageChanged(
    _StudentImageChanged event,
    Emitter<AddStudentFormState> emit,
  ) {
    // emit(state.copyWith(
    //   studentInfo: state.studentInfo.copyWith(studentImage: event.value),
    // ));
  }

  _clear(_Clear e, Emitter<AddStudentFormState> emit) {}

  _onSubmitted(_Submitted event, Emitter<AddStudentFormState> emit) async {
    emit(state.copyWith(isSubmitting: true));
    await runBlocCatching(
      action: () async {
        await _addStudentUseCase.execute(AddStudentInput(
            schoolId: getSchoolId(_roleUseCase), student: event.studentInfo));
        emit(state.copyWith(
          isSubmitting: false,
          isSuccess: true,
        ));
      },
      doOnError: (e) async {
        logE("Error in AddStudentFormBloc: ${e.toString()}");
        final serverError = exceptionMessageMapper.getErrorMap(e);
        logE("Error Map: $serverError");
        if (serverError != null && serverError.errorArray != null) {
          // Process server validation errors
          state.validationManager
              .updateServerErrors(serverError.errorArray ?? {});
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: some("Please correct the errors in the form"),
          ));
        } else {
          emit(state.copyWith(
              isSubmitting: false,
              errorMessage: some(exceptionMessageMapper.map(e))));
        }
      },
    );
  }

  _updateStudent(
      _UpdateStudent event, Emitter<AddStudentFormState> emit) async {
    emit(state.copyWith(isSubmitting: true));
    await runBlocCatching(
      action: () async {
        await _getUpdateStudentUseCase.execute(UpdateStudentInput(
            schoolId: getSchoolId(_roleUseCase), student: event.studentInfo));
        emit(state.copyWith(
          isSubmitting: false,
          isSuccess: true,
        ));
      },
      doOnError: (e) async {
        final serverError = exceptionMessageMapper.getErrorMap(e);
        if (serverError != null && serverError.errorArray != null) {
          // Process server validation errors
          state.validationManager
              .updateServerErrors(serverError.errorArray ?? {});
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: some("Please correct the errors in the form"),
          ));
        } else {
          emit(state.copyWith(
              isSubmitting: false,
              errorMessage: some(exceptionMessageMapper.map(e))));
        }
      },
    );
  }

  _studentRollNoChanged(
      _StudentRollNoChanged e, Emitter<AddStudentFormState> emit) {
    // state.controllers['rollNumber']?.text = e.value;
    final updateStudent = state.studentInfo.copyWith(admissionNumber: e.value);
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _latituteChanged(_LatitudeChanged e, Emitter<AddStudentFormState> emit) {
    final updateStudent =
        state.studentInfo.copyWith(latitude: e.value.toString());
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  _longitudeChanged(_LongitudeChanged e, Emitter<AddStudentFormState> emit) {
    final updateStudent =
        state.studentInfo.copyWith(longitude: e.value.toString());
    final errors = _validateStudent(state.studentInfo);
    emit(state.copyWith(
      studentInfo: updateStudent,
      fieldErrors: errors,
    ));
  }

  Map<String, String?> _validateStudent(StudentInfo student) {
    final errors = <String, String?>{};

    // Personal information validation
    errors['firstName'] = validateIsEmptyandWithRegex(
        student.firstName, S.current.studentFirstNameLabel, firstNameRegex);
    errors['lastName'] = validateIsEmptyandWithRegex(
        student.lastName, S.current.studentLastNameLabel, lastNameRegex);
    errors['dateOfBirth'] = validateIsEmptyandWithRegex(
        student.dateOfBirth, S.current.dobLabel, birthDateRegex);
    errors['rollNumber'] = validateIsEmpty(student.rollNumber, 'Roll number');

    // Address validation
    if (student.address == null) {
      errors['address'] = 'Address is required';
    } else {
      errors['addressLine1'] =
          validateIsEmpty(student.address?.addressLine1, 'Address line 1');
      errors['addressLine2'] =
          validateIsEmpty(student.address?.addressLine2, 'Address line 2');
      errors['city'] = validateIsEmpty(student.address?.city, 'City');
      errors['area'] = validateIsEmpty(student.address?.area, 'Area');
      errors['pinCode'] = validateIsEmptyandWithRegex(
          student.address?.pinCode, 'PIN code', pinCodeRegex);
      errors['state'] = validateIsEmpty(student.address?.landmark, 'Landmark');
      //errors['country'] = validateIsEmpty(student.address?.country, 'Country');
    }

    // School related validation
    errors['grade'] = validateIsEmpty(student.grade, S.current.grade);
    errors['gradeId'] = student.gradeId == 0 ? 'Please select a grade' : null;

    // Write an validation for parent object
    // Check if parents list exists and is not empty
    errors['parents'] = student.parents.isNullOrEmpty
        ? 'At least one parent is required'
        : null;
    // If parents list exists, validate each parent's fields
    if (!student.parents.isNullOrEmpty) {
      for (int i = 0; i < student.parents.length; i++) {
        final parent = student.parents[i];
        String parentType = "";
        if (i == 0) {
          parentType = "father_guardian";
        } else {
          parentType = "mother";
        }
        errors['parent_${parentType}_fullName'] = validateIsEmptyandWithRegex(
            parent?.fullName, 'Parent name', fullNameRegex);
        errors['parent_${parentType}_phoneNumber'] =
            validateIsEmptyandWithRegex(
                parent?.phoneNumber, 'Phone number', phoneNumberRegex);
        errors['parent_${parentType}_email'] = validateEmail(parent?.email);
        errors['parent_${parentType}_relationship'] =
            validateRelationship(parent?.relationship, 'Relationship');
      }
    }
    // Location validation
    errors['latitude'] = validateIsEmpty(student.latitude, 'Latitude');
    errors['longitude'] = validateIsEmpty(student.longitude, 'Longitude');

    // Remove null values before returning
    return Map<String, String>.fromEntries(errors.entries
        .where((entry) => entry.value != null)
        .map((entry) => MapEntry(entry.key, entry.value!)));
  }

  _loadStudent(_LoadStudent event, Emitter<AddStudentFormState> emit) async {
    await fetchStudentDetails(
        getSchoolId(_roleUseCase), event.studentInfo.id, emit);
  }

  Future<void> fetchStudentDetails(
      int? schoolId, int studentId, Emitter<AddStudentFormState> emit) async {
    try {
      logD("Fetch student details ");
      emit(state.copyWith(isLoading: true));
      final input = GetStudentInput(schoolId: schoolId, studentId: studentId);
      final output = await _getStudentUseCase.execute(input);
      final student = output.students.extractNamesFromFullName();
      logD(student.toString());

      emit(state.copyWith(
          studentInfo: student,
          isLoading: false,
          listOfGrades: await fetchAllGrades(),
          fieldErrors: _validateStudent(student),
          controllers: {
            'firstName': TextEditingController(text: student.firstName),
            'lastName': TextEditingController(text: student.lastName),
            'rollNumber': TextEditingController(text: student.admissionNumber),
            'addressLine1': TextEditingController(text: student.address?.addressLine1 ?? ''),
            'addressLine2': TextEditingController(text: student.address?.addressLine2 ?? ''),
            'area': TextEditingController(text: student.address?.area ?? ''),
            'city': TextEditingController(text: student.address?.city ?? ''),
            'state': TextEditingController(text: student.address?.state ?? ''),
            'country': TextEditingController(text: student.address?.country ?? ''),
            'pinCode': TextEditingController(text: student.address?.pinCode ?? ''),
          }));
    } catch (e) {
      // Handle errors
      print('Error fetching student details: $e');
    }
  }
}
