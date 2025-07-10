// student_form_screen.dart
import 'dart:io';
import 'package:admin/src/modules/common/address/address_fields_widget.dart';
import 'package:admin/src/modules/students/add_student/add_student_form_bloc.dart';
import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:admin/src/modules/students/parent/parent_bloc.dart';
import 'package:admin/src/modules/students/parent/parent_bloc_repository.dart';
import 'package:admin/src/modules/students/parent/parent_widget.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import '../../common/address/address_dialog_manager.dart';
import '../../common/address/places_search_widget.dart';
import '../../common/google_places/models/place_suggestion.dart';
import '../../common/google_places/widgets/places_autocomplete_dialog.dart';
import '../../common/google_places/widgets/simple_places_dialog.dart';

@RoutePage()
class AddStudentFormPage extends StatelessWidget
    with Validator, LogMixin
    implements AutoRouteWrapper {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  AddStudentFormPage({super.key, this.student});

  final StudentInfo? student; // Optional parameter for edit mode

  final double intrinsicWidth = 300;

  Future<void> _pickImage() async {
    // FilePickerResult? result = await FilePicker.platform.pickFiles(
    //   type: FileType.image,
    // );
    //
    // if (result != null) {
    //   setState(() {
    //     _image = File(result.files.single.path!);
    //   });
    // }
  }

  File? _image;
  String? selectedRouteName;
  String? selectedStopName;
  final ParentBlocRepository _parentRepoBloc =
  GetIt.instance.get<ParentBlocRepository>();
  final DateTime currentDate = DateTime.now();

  Future<DateTime?> _selectDate(BuildContext context) async {
    return showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate.subtract(Duration(days: 25 * 365)),
      lastDate: DateTime(2050),
      builder: (context, child) {
        return Theme(
          data: context.theme.copyWith(
            colorScheme: context.theme.colorScheme,
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                  textStyle: TextStyle().descriptionStyle(
                    context,
                  )),
            ),
          ),
          child: child!,
        );
      },
    );
    // if (pickedDate != null && pickedDate != currentDate)
    // setState(() {
    //   currentDate = pickedDate;
    //   formattedDate = DateFormat('yyyy-MM-dd').format(currentDate);
    // });
  }

  FocusNode focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        child: BlocConsumer<AddStudentFormBloc, AddStudentFormState>(
          listener: (context, state) {
            if (state.studentInfo.dateOfBirth.isNotEmpty) {
              _controller.text = state.studentInfo.dateOfBirth;
            } else {
              _controller.clear();
            }
            state.errorMessage.fold(
                  () => null,
                  (error) =>
                  errorToast(context,
                      errorTitle: "Error", errorDescription: error),
            );
            if (state.isSuccess) {
              successToast(context,
                  title: "",
                  description: student != null
                      ? "Student information updated successfully"
                      : "Student information saved successfully");
              context.router.maybePop(true);
            }
          },
          buildWhen: (previous, current) =>
          previous.isSubmitting != current.isSubmitting ||
              previous.isLoading != current.isLoading ||
              previous.isSuccess != current.isSuccess ||
              previous.studentInfo != current.studentInfo ||
              previous.studentInfo.id != current.studentInfo.id ||
              previous.listOfGrades != current.listOfGrades ||
              previous.fieldErrors != current.fieldErrors,
          builder: (context, state) {
            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 20.h,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5.w,
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: 140,
                          height: 160,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            border: Border.all(color: Colors.black),
                            borderRadius:
                            const BorderRadius.all(Radius.circular(10.0)),
                          ),
                          child: _image == null
                              ? Icon(
                            Icons.person,
                            size: 70,
                            color: Colors.grey.shade400,
                          )
                              : ClipRRect(
                            borderRadius: const BorderRadius.all(
                                Radius.circular(10.0)),
                            child: Image.file(
                              _image!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 20.h,
                          children: [
                            Text(
                              "Student Information",
                              style: TextStyle().titleFontStyle(context,
                                  fontSize: 20, fontWeight: FontWeight.w600),
                            ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.start,
                              alignment: WrapAlignment.start,
                              verticalDirection: VerticalDirection.down,
                              direction: Axis.horizontal,
                              runAlignment: WrapAlignment.start,
                              runSpacing: 20,
                              spacing: 20,
                              children: [
                                // First Name
                                TextFieldWithLabel(
                                    label: S.current.studentFirstNameLabel,
                                    controller: state.controllers['firstName'],
                                    placeholder:
                                    S.current.studentFirstNamePlaceholder,
                                    onChanged: (value) {
                                      logD("First Name: $value");
                                      state.validationManager.clearFieldError('firstName');
                                      context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent
                                            .studentFirstNameChanged(
                                            value ?? ""),
                                      );
                                    },
                                    autoValidateMode:
                                    AutovalidateMode.onUserInteraction,
                                    validator: (value) =>
                                        state.validationManager.validateField('firstName', value),
                                ),
                                // Last Name
                                TextFieldWithLabel(
                                    label: S.current.studentLastNameLabel,
                                    controller: state.controllers['lastName'],
                                    placeholder:
                                    S.current.studentLastNamePlaceholder,
                                    onChanged: (value) {
                                      state.validationManager.clearFieldError('lastName');
                                      context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent
                                            .studentLastNameChanged(
                                            value ?? ""),
                                      );
                                    },
                                    // value: state.studentInfo.lastName,
                                    autoValidateMode:
                                    AutovalidateMode.onUserInteraction,
                                    validator: (value) =>
                                        state.validationManager.validateField('lastName', value)),
                                // Roll Number
                                TextFieldWithLabel(
                                    label: S.current.studentRollNoLabel,
                                    controller: state.controllers['admissionNo'],
                                    placeholder: S.current.rollNoPlaceHolder,
                                    onChanged: (value) {
                                      state.validationManager.clearFieldError('admissionNo');
                                      context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent
                                            .studentRollNoChanged(
                                            value ?? ""),
                                      );
                                    },
                                    keyboardType: TextInputType.none,
                                    // textInputFormatter: [
                                    //   FilteringTextInputFormatter.digitsOnly,
                                    // ],
                                    // value: state.studentInfo.admissionNumber,
                                    autoValidateMode:
                                    AutovalidateMode.onUserInteraction,
                                    validator: (value) =>
                                        state.validationManager.validateField('admissionNo', value)),
                                // Date Of Birth
                                GestureDetector(
                                  onTap: () async {
                                    final date = await _selectDate(context);
                                    if (context.mounted) {
                                      state.validationManager.clearFieldError('dateOfBirth');
                                      context.read<AddStudentFormBloc>().add(
                                          AddStudentFormEvent.dateOfBirthChanged(
                                              date ?? DateTime.now()));
                                    }
                                  },
                                  child: AbsorbPointer(
                                    child: TextFieldWithLabel(
                                      controller: _controller,
                                      enable: false,
                                      label: S.current.dobLabel,
                                      placeholder:
                                      S.current.studentDOBPlaceholder,
                                      autoValidateMode:
                                      AutovalidateMode.onUserInteraction,
                                      validator: (value) =>
                                          state.validationManager.validateField('dateOfBirth', value),
                                    ),
                                  ),
                                ),
                                // Gender DropDown
                                IntrinsicWidth(
                                  stepWidth: intrinsicWidth,
                                  child: DropdownButtonFormField2<Gender>(
                                    autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                    validator: (value) =>
                                        state.validationManager.validateField('gender', value?.name),
                                    value: state.studentInfo.gender,
                                    hint: const Text(
                                      'Select Your Gender',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                          value: Gender.empty,
                                          child: Text(
                                              "${S.current.select} ${S.current
                                                  .gender}")),
                                      DropdownMenuItem(
                                          value: Gender.male,
                                          child:
                                          Text(Gender.male.name.toTitleCase)),
                                      DropdownMenuItem(
                                          value: Gender.female,
                                          child: Text(
                                              Gender.female.name.toTitleCase)),
                                      DropdownMenuItem(
                                          value: Gender.unknown,
                                          child: Text(
                                              Gender.unknown.name.toTitleCase)),
                                    ],
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    menuItemStyleData: const MenuItemStyleData(
                                      padding:
                                      EdgeInsets.symmetric(horizontal: 16),
                                    ),
                                    onChanged: (value) {
                                      state.validationManager.clearFieldError('gender');
                                      context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.genderChanged(
                                            value ?? Gender.empty),
                                      );
                                    },
                                  ),
                                ),
                                // Grade DropDown
                                IntrinsicWidth(
                                  stepWidth: intrinsicWidth,
                                  child: DropdownButtonFormField2<Grade>(
                                    buttonStyleData: ButtonStyleData(),
                                    value: state.listOfGrades.isNotEmpty
                                        ? state.listOfGrades.firstWhere(
                                          (element) =>
                                      element.id ==
                                          (state.studentInfo.gradeId ??
                                              state.studentInfo.gradeSection
                                                  ?.id ??
                                              0),
                                    )
                                        : null,
                                    autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                    validator: (value) =>
                                        state.validationManager.validateField('grade', value?.label),
                                    items: state.listOfGrades
                                        .map((item) =>
                                        DropdownMenuItem<Grade>(
                                          value: item,
                                          child: Text(
                                            item.label,
                                          ),
                                        ))
                                        .toList(),
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    onChanged: (value) {
                                      if (value != null) {
                                        state.validationManager.clearFieldError('grade');
                                        context.read<AddStudentFormBloc>().add(
                                            AddStudentFormEvent.gradeChanged(
                                                value));
                                      }
                                    },
                                  ),
                                ),
                                // // Address
                              ],
                            ),
                            Text(
                              "Parent Information",
                              style: TextStyle().titleFontStyle(context, fontSize: 20, fontWeight: FontWeight.w600),
                            ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.start,
                              alignment: WrapAlignment.start,
                              verticalDirection: VerticalDirection.down,
                              direction: Axis.horizontal,
                              runAlignment: WrapAlignment.start,
                              runSpacing: 20,
                              spacing: 20,
                              children: [
                                // Parents
                                ...state.studentInfo.parents.nonNulls
                                    .toList()
                                    .map(
                                      (parent) =>
                                      BlocProvider.value(
                                        value:
                                        _parentRepoBloc.getOrCreate(parent),
                                        child: ParentWidget(
                                          parentLabel: parent.guardianLabel,
                                          isOptional: parent.iOptional,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                            Text(
                              "Address Information",
                              style: TextStyle().titleFontStyle(context, fontSize: 20, fontWeight: FontWeight.w600),
                            ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.start,
                              alignment: WrapAlignment.start,
                              verticalDirection: VerticalDirection.down,
                              direction: Axis.horizontal,
                              runAlignment: WrapAlignment.start,
                              runSpacing: 20,
                              spacing: 20,
                              children: [
                                // Driver Address
                                AddressFieldsWidget<AddStudentFormBloc,
                                    AddStudentFormState>(
                                  state: state,
                                  addressLine1Controller: state.controllers['addressLine1'],
                                  addressLine2Controller: state.controllers['addressLine2'],
                                  areaController: state.controllers['area'],
                                  cityController: state.controllers['city'],
                                  stateController: state.controllers['state'],
                                  countryController: state.controllers['country'],
                                  pinCodeController: state.controllers['pinCode'],
                                  onAddressChanged: (tuple) {
                                    if (tuple != null) {
                                      context.read<AddStudentFormBloc>().add(
                                          AddStudentFormEvent.addressChanged(
                                              tuple.item0));
                                      context.read<AddStudentFormBloc>().add(
                                          AddStudentFormEvent.latitudeChanged(
                                              tuple.item1.latitude));
                                      context.read<AddStudentFormBloc>().add(
                                          AddStudentFormEvent.longitudeChanged(
                                              tuple.item1.longitude));
                                    }
                                  },
                                  onAddressLine1Changed: (value) {
                                    state.validationManager.clearFieldError('addressLine1');
                                    context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.addressLine1Changed(
                                            value ?? ''));
                                  },
                                  onAddressLine2Changed: (value) {
                                    state.validationManager.clearFieldError('addressLine2');
                                    context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.addressLine2Changed(
                                            value ?? ''));
                                  },
                                  onAreaChanged: (value) {
                                    state.validationManager.clearFieldError('area');
                                    context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.areaChanged(
                                            value ?? ''));
                                  },
                                  onCityChanged: (value) {
                                    state.validationManager.clearFieldError('city');
                                    context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.cityChanged(
                                            value ?? ''));
                                  },
                                  onStateChanged: (value) {
                                    state.validationManager.clearFieldError('state');
                                    context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.stateChanged(
                                            value ?? ''));
                                  },
                                  onCountryChanged: (value) {
                                    state.validationManager.clearFieldError('country');
                                    context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.countryChanged(
                                            value ?? ''));
                                  },
                                  onPinCodeChanged: (value) {
                                    state.validationManager.clearFieldError('pinCode');
                                    context.read<AddStudentFormBloc>().add(
                                        AddStudentFormEvent.pincodeChanged(
                                            value ?? ''));
                                  },
                                ),
                              ],
                            ),
                            _buildSubmitButton(context, state)
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Future<void> _showPlacesDialog(BuildContext context) async {
  //   final result = await PlacesAutocompleteDialog.show(
  //     context: context,
  //     hintText: 'Enter a location...',
  //     initialValue: _selectedPlace?.description,
  //   );
  //
  //   if (result != null) {
  //     logD("result : $result");
  //     // setState(() {
  //     //_selectedPlace = result;
  //     //});
  //   }
  // }

  // Implement other section builders...

  Widget _buildSubmitButton(BuildContext context, AddStudentFormState state) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: () => context.router.maybePop(),
            child: Text('Cancel'),
          ),
          const SizedBox(width: 20),
          Flexible(
            child: ElevatedButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => onButtonPressed(state, context),
              child: state.isSubmitting
                  ? CircularProgressIndicator(
                color: context.theme.colorScheme.onPrimary,
              )
                  : Text(student != null ? 'Update' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }

  void onButtonPressed(AddStudentFormState state, BuildContext context) {
    final Map<Parents, ParentState> parentsData = {};
    if (_formKey.currentState?.validate() != true) {
      errorToast(context, errorTitle: "Error", errorDescription: "Please fill all required fields correctly.");
      return;
    }
    for (final parent in state.studentInfo.parents) {
      if (parent == null) continue;
      final parentState = _parentRepoBloc
          .getOrCreate(parent)
          .state;
      parentsData[parent] = parentState;

      //parent = parentState.parentInfo;
    }
    final updatedParents = state.studentInfo.parents.map((parent) {
      final parentState = parentsData[parent];
      if (parentState != null &&
          parentState.parentInfo.firstName.isNotEmpty &&
          parent != null) {
        return parent.copyWith(
          firstName: parentState.parentInfo.firstName,
          lastName: parentState.parentInfo.lastName,
          email: parentState.parentInfo.email,
          relationship: parentState.parentInfo.relationship,
          phoneNumber: parentState.parentInfo.phoneNumber,
        );
      }
      // } else {
      //   // Handle the case where no matching parentState is found (optional)
      //   // You might want to log an error, throw an exception, or keep the original parent
      //   // For now, I'll just return the original parent unchanged
      //   return parent;
      // }
    }).toList();
    student == null
        ? context.read<AddStudentFormBloc>().add(
      AddStudentFormEvent.submitted(
          state.studentInfo.copyWith(parents: updatedParents)),
    )
        : context.read<AddStudentFormBloc>().add(
      AddStudentFormEvent.updateStudent(
          state.studentInfo.copyWith(parents: updatedParents)),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      GetIt.instance.get<AddStudentFormBloc>()
        ..add(student != null
            ? AddStudentFormEvent.loadStudent(student!)
            : AddStudentFormEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
