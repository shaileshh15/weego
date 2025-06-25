import 'package:admin/src/modules/common/address/address_fields_widget.dart';
import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:date_format_field/date_format_field.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../../app_pages.dart';
import 'add_attendee_bloc.dart';

@RoutePage()
class AddAttendeePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  AddAttendeePage({super.key, this.attendee});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  Attendee? attendee;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AddAttendeeBloc, AddAttendeeState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: BlocConsumer<AddAttendeeBloc, AddAttendeeState>(
                listener: (context, state) {
              if (state.errorMessage.isNotEmpty) {
                errorToast(context,
                    errorTitle: "Error", errorDescription: state.errorMessage);
                context
                    .read<AddAttendeeBloc>()
                    .add(const AddAttendeeEvent.errorShown());
              }
              if (state.isSuccess) {
                successToast(context,
                    title: "",
                    description: "Attendee information saved successfully");
                context.router.maybePop(true);
              }
            }, builder: (context, state) {
              logD("attendee address ${state.attendee.address}");
              return Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20.h,
                  children: [
                    // Image and title section
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(75),
                          child: Assets.images.bus.image(
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 20.h,
                            children: [
                              Text(
                                "Attendee Information",
                                style: TextStyle().titleFontStyle(context,
                                    fontSize: 20, fontWeight: FontWeight.w600),
                              ),
                              // Start of form fields in responsive layout
                              Wrap(
                                spacing: 16,
                                runSpacing: 16,
                                children: [
                                  // Vehicle Number
                                  TextFieldWithLabel(
                                    label: 'First Name',
                                    placeholder: 'Enter Attendee First Name',
                                    controller: state.controllers['firstName'],
                                    autoValidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    validator: (value) => state
                                        .validationManager
                                        .validateField('firstName', value),
                                    onChanged: (value) {
                                      context.read<AddAttendeeBloc>().add(
                                          AddAttendeeEvent
                                              .attendeeFirstNameChanged(
                                                  value ?? ""));
                                    },
                                    // value: state.attendee.fullName,
                                    // validator: (value) => validateIsEmpty(value, "Vehicle Number"),
                                  ),
                                  TextFieldWithLabel(
                                    label: 'Last Name',
                                    placeholder: 'Enter Attendee Last Name',
                                    controller: state.controllers['lastName'],
                                    // errorText: state.validationErrors['lastName'],
                                    autoValidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    validator: (value) => state
                                        .validationManager
                                        .validateField('lastName', value),
                                    onChanged: (value) {
                                      context.read<AddAttendeeBloc>().add(
                                          AddAttendeeEvent
                                              .attendeeLastNameChanged(
                                                  value ?? ""));
                                    },
                                    // value: state.attendee.fullName,
                                    // validator: (value) => validateIsEmpty(value, "Vehicle Number"),
                                  ),
                                  DateFieldWithLabel(
                                    label: S.current.dobLabel,
                                    placeholder: S.current.dobLabel,
                                    controller:
                                        state.controllers['dateOfBirth'],
                                    validator: (value) => state
                                        .validationManager
                                        .validateField('dateOfBirth', value),
                                    onDateChanged: (date) {
                                      state.validationManager
                                          .clearFieldError('dateOfBirth');
                                      context.read<AddAttendeeBloc>().add(
                                          AddAttendeeEvent.dateOfBirthChanged(
                                              date ?? DateTime.now()));
                                    },
                                  ),

                                  PhoneNumberTextField(
                                    label: "Attendee Phone",
                                    placeholder: "Enter Attendee's Phone",
                                    errorMsg: null,
                                    // value: state.parentInfo.phoneNumber,
                                    controller: state.phoneController,
                                    validator: (value) =>
                                        state.validationManager.validateField(
                                            'phoneNumber', value?.nsn),
                                    onChanged: (value) {
                                      state.validationManager
                                          .clearFieldError('phoneNumber');
                                      state.phoneController.value = value ??
                                          PhoneNumber(
                                              isoCode: IsoCode.IN, nsn: "");
                                      context.read<AddAttendeeBloc>().add(
                                            AddAttendeeEvent.phoneNumberChanged(
                                                value ??
                                                    PhoneNumber(
                                                        isoCode: IsoCode.IN,
                                                        nsn: "")),
                                          );
                                    },
                                    onTap: null,
                                  ),
                                  // Vehicle Type
                                  TextFieldWithLabel(
                                    label: 'Email Address',
                                    controller: state.controllers['email'],
                                    // errorText: state.validationErrors['email'],
                                    keyboardType: TextInputType.text,
                                    autoValidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    validator: (value) => state
                                        .validationManager
                                        .validateField('email', value),
                                    onChanged: (value) {
                                      if (value != null) {
                                        context.read<AddAttendeeBloc>().add(
                                            AddAttendeeEvent
                                                .emailAddressChanged(value));
                                      }
                                    },
                                    // value: state.attendee.email,
                                  ),
                                  // Seating Capacity
                                  TextFieldWithLabel(
                                    label: 'Pan Card Number',
                                    // errorText: state.validationErrors['panNumber'],
                                    controller: state.controllers['panNumber'],
                                    autoValidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    textInputFormatter: [
                                      UpperCaseTextFormatter()
                                    ],
                                    validator: (value) => state
                                        .validationManager
                                        .validateField('panNumber', value),
                                    keyboardType: TextInputType.text,
                                    // value: state.attendee.panNumber,
                                    onChanged: (value) {
                                      if (value != null) {
                                        context.read<AddAttendeeBloc>().add(
                                            AddAttendeeEvent.panCardChanged(
                                                value));
                                      }
                                    },
                                  ),
                                  // Parking Location
                                  TextFieldWithLabel(
                                    label: 'Aadhar Number',
                                    // errorText: state.validationErrors['aadharNumber'],
                                    controller:
                                        state.controllers['aadharNumber'],
                                    autoValidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    validator: (value) => state
                                        .validationManager
                                        .validateField('aadharNumber', value),
                                    onChanged: (value) {
                                      if (value != null) {
                                        context.read<AddAttendeeBloc>().add(
                                            AddAttendeeEvent.aadharChanged(
                                                value));
                                      }
                                    },
                                    // value: state.attendee.aadharNumber,
                                  ),
                                  // Note
                                  TextFieldWithLabel(
                                    label: "Emergency Contact Name",
                                    // errorText: state.validationErrors['emergencyContactName'],
                                    controller: state
                                        .controllers['emergencyContactName'],
                                    autoValidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    validator: (value) =>
                                        state.validationManager.validateField(
                                            'emergencyContactName', value),
                                    onChanged: (value) {
                                      if (value != null) {
                                        context.read<AddAttendeeBloc>().add(
                                            AddAttendeeEvent
                                                .emergencyContactNameChanged(
                                                    value));
                                      }
                                    },
                                    // value: state.attendee.emergencyContactName,
                                  ),
                                  PhoneNumberTextField(
                                    label: "Attendee Phone",
                                    placeholder: "Enter Attendee's Phone",
                                    errorMsg: null,
                                    // value: state.parentInfo.phoneNumber,
                                    controller: state.emergencyPhoneController,
                                    validator: (value) =>
                                        state.validationManager.validateField(
                                            'emergencyContactPhoneNumber',
                                            value?.nsn),
                                    onChanged: (value) {
                                      state.validationManager.clearFieldError(
                                          'emergencyContactPhoneNumber');
                                      state.emergencyPhoneController.value =
                                          value ??
                                              PhoneNumber(
                                                  isoCode: IsoCode.IN, nsn: "");
                                      context.read<AddAttendeeBloc>().add(
                                            AddAttendeeEvent
                                                .emergencyContactPhoneNumberChanged(
                                                    value ??
                                                        PhoneNumber(
                                                            isoCode: IsoCode.IN,
                                                            nsn: "")),
                                          );
                                    },
                                    onTap: null,
                                  ),
                                  // Driver Address
                                ],
                              ),
                              Text(
                                'Attendee Address',
                                style: TextStyle().titleFontStyle(context,
                                    fontSize: 20, fontWeight: FontWeight.w600),
                              ),
                              AddressFieldsWidget<AddAttendeeBloc,
                                  AddAttendeeState>(
                                state: state,
                                addressLine1Value:
                                    state.attendee.address?.addressLine1 ?? '',
                                addressLine2Value:
                                    state.attendee.address?.addressLine2 ?? '',
                                areaValue: state.attendee.address?.area ?? '',
                                cityValue: state.attendee.address?.city ?? '',
                                stateValue: state.attendee.address?.state ?? '',
                                countryValue:
                                    state.attendee.address?.country ?? '',
                                pinCodeValue:
                                    state.attendee.address?.pinCode ?? '',
                                onAddressChanged: (tuple) {
                                  if (tuple != null) {
                                    context.read<AddAttendeeBloc>().add(
                                        AddAttendeeEvent.addressChanged(
                                            tuple.item0));
                                  }
                                },
                                keyPrefix: 'attendee_',
                              ),
                              const SizedBox(height: 24),
                              // Buttons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      // Handle cancel
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('Cancel'),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton(
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () {
                                            if (_formKey.currentState
                                                    ?.validate() ??
                                                false) {
                                              attendee == null
                                                  ? context
                                                      .read<AddAttendeeBloc>()
                                                      .add(
                                                          const AddAttendeeEvent
                                                              .submitted())
                                                  : context
                                                      .read<AddAttendeeBloc>()
                                                      .add(AddAttendeeEvent
                                                          .updateAttendee(
                                                              state.attendee));
                                            } else {
                                              errorToast(context,
                                                  errorTitle: "Error",
                                                  errorDescription:
                                                      "Please fill all required fields.");
                                            }
                                          },
                                    child: state.isSubmitting
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      Colors.white),
                                            ),
                                          )
                                        : Text(
                                            attendee == null
                                                ? 'Save'
                                                : 'Update',
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          );
        },
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<AddAttendeeBloc>(param1: null)
        ..add(attendee == null
            ? AddAttendeeEvent.started()
            : AddAttendeeEvent.loadAttendee(attendee)),
      child: this, // this as the child Important!
    );
  }
}
