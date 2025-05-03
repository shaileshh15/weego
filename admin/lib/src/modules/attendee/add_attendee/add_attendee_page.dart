import 'package:admin/src/modules/common/address/address_fields_widget.dart';
import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:date_format_field/date_format_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';
import 'package:phone_form_field/phone_form_field.dart';

import 'add_attendee_bloc.dart';

@RoutePage()
class AddAttendeePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const AddAttendeePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AddAttendeeBloc, AddAttendeeState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image and title section
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(75),
                      child: Assets.images.bus.image(
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Attendee Information',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Start of form fields in responsive layout
                          AttendeeFormFieldsSection(),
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
                                        context.read<AddAttendeeBloc>().add(
                                            const AddAttendeeEvent.submitted());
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
                                    : const Text(
                                        'Save',
                                        style: TextStyle(color: Colors.white),
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (state.errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      state.errorMessage,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<AddAttendeeBloc>(param1: null)
        ..add(AddAttendeeEvent.started()),
      child: this, // this as the child Important!
    );
  }
}

class AttendeeFormFieldsSection extends StatelessWidget with LogMixin {
  AttendeeFormFieldsSection({super.key});

  //final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final SearchController searchController = SearchController();
  final DateTime currentDate = DateTime.now();

  Future<DateTime?> _selectDate(BuildContext context) async {
    DateTime? selectedDate = await showDatePicker(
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
    if (context.mounted) {
      logD("mounted date $selectedDate");
    }
    return selectedDate;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddAttendeeBloc, AddAttendeeState>(
      listener: (context, state) {
        if (state.isSuccess) {
          successToast(context,
              title: "",
              description: "Attendee information saved successfully");
          context.router.back();
        }
      },
      builder: (context, state) {
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            // Vehicle Number
            TextFieldWithLabel(
              label: 'First Name',
              placeholder: 'Enter Attendee First Name',
              errorText: state.validationErrors['firstName'],
              onChanged: (value) {
                context.read<AddAttendeeBloc>().add(
                    AddAttendeeEvent.attendeeFirstNameChanged(value ?? ""));
              },
              value: state.attendee.fullName,
              // validator: (value) => validateIsEmpty(value, "Vehicle Number"),
            ),
            TextFieldWithLabel(
              label: 'Last Name',
              placeholder: 'Enter Attendee Last Name',
              errorText: state.validationErrors['lastName'],
              onChanged: (value) {
                context
                    .read<AddAttendeeBloc>()
                    .add(AddAttendeeEvent.attendeeLastNameChanged(value ?? ""));
              },
              value: state.attendee.fullName,
              // validator: (value) => validateIsEmpty(value, "Vehicle Number"),
            ),

            SizedBox(
              width: 300,
              child: DateFormatField(
                type: DateFormatType.type4,
                decoration: InputDecoration(
                  labelText: S.current.dobLabel,
                  errorText: state.validationErrors['dateOfBirth'],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onComplete: (date) {
                  context.read<AddAttendeeBloc>().add(
                      AddAttendeeEvent.dateOfBirthChanged(
                          date ?? DateTime.now()));
                },
              ),
            ),
            // License Plate (Number Plate)
            SizedBox(
              width: 300,
              child: PhoneFormField(
                initialValue: PhoneNumber.parse('+91'),
                style: TextStyle().descriptionStyle(
                  context,
                ),
                countrySelectorNavigator:
                    CountrySelectorNavigator.draggableBottomSheet(
                  backgroundColor: context.theme.colorScheme.surface,
                  searchBoxTextStyle: TextStyle().descriptionStyle(context),
                ),
                onChanged: (phoneNumber) => context
                    .read<AddAttendeeBloc>()
                    .add(AddAttendeeEvent.phoneNumberChanged(phoneNumber)),
                enabled: true,
                isCountrySelectionEnabled: true,
                isCountryButtonPersistent: true,
                decoration: InputDecoration(
                  hintText: "Enter your phone number",
                  hintStyle:
                      TextStyle().descriptionStyle(context, fontSize: 12),
                  errorText: state.validationErrors['phoneNumber'],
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
            ),
            // Vehicle Type
            TextFieldWithLabel(
              label: 'Email Address',
              errorText: state.validationErrors['email'],
              keyboardType: TextInputType.text,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddAttendeeBloc>()
                      .add(AddAttendeeEvent.emailAddressChanged(value));
                }
              },
              value: state.attendee.email,
            ),
            // Seating Capacity
            TextFieldWithLabel(
              label: 'Pan Car Number',
              errorText: state.validationErrors['panNumber'],
              keyboardType: TextInputType.text,
              value: state.attendee.panNumber,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddAttendeeBloc>()
                      .add(AddAttendeeEvent.panCardChanged(value));
                }
              },
            ),
            // Parking Location
            TextFieldWithLabel(
              label: 'Aadhar Number',
              errorText: state.validationErrors['aadharNumber'],
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddAttendeeBloc>()
                      .add(AddAttendeeEvent.aadharChanged(value));
                }
              },
              value: state.attendee.aadharNumber,
            ),
            // Note
            TextFieldWithLabel(
              label: "Emergency Contact Name",
              errorText: state.validationErrors['emergencyContactName'],
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddAttendeeBloc>()
                      .add(AddAttendeeEvent.emergencyContactNameChanged(value));
                }
              },
              value: state.attendee.emergencyContactName,
            ),
            SizedBox(
              width: 300,
              child: PhoneFormField(
                initialValue: PhoneNumber.parse('+91'),
                style: TextStyle().descriptionStyle(
                  context,
                ),
                countrySelectorNavigator:
                    CountrySelectorNavigator.draggableBottomSheet(
                  backgroundColor: context.theme.colorScheme.surface,
                  searchBoxTextStyle: TextStyle().descriptionStyle(context),
                ),
                onChanged: (phoneNumber) => context.read<AddAttendeeBloc>().add(
                    AddAttendeeEvent.emergencyContactPhoneNumberChanged(
                        phoneNumber)),
                enabled: true,
                isCountrySelectionEnabled: true,
                isCountryButtonPersistent: true,
                decoration: InputDecoration(
                  hintText: "Enter your phone number",
                  hintStyle:
                      TextStyle().descriptionStyle(context, fontSize: 12),
                  errorText:
                      state.validationErrors['emergencyContactPhoneNumber'],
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
            ),
            // Driver Address
            AddressFieldsWidget<AddAttendeeBloc, AddAttendeeState>(
              state: state,
              addressLine1Value: state.attendee.address?.addressLine1 ?? '',
              addressLine2Value: state.attendee.address?.addressLine2 ?? '',
              areaValue: state.attendee.address?.area ?? '',
              cityValue: state.attendee.address?.city ?? '',
              stateValue: state.attendee.address?.state ?? '',
              countryValue: state.attendee.address?.country ?? '',
              pinCodeValue: state.attendee.address?.pinCode ?? '',
              onAddressChanged: (tuple) {
                if (tuple != null) {
                  context
                      .read<AddAttendeeBloc>()
                      .add(AddAttendeeEvent.addressChanged(tuple.item0));
                }
              },
            ),
          ],
        );
      },
    );
  }
}
