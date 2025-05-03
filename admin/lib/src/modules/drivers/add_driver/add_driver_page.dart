import 'package:admin/src/modules/common/address/address_fields_widget.dart';
import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:auto_route/auto_route.dart';
import 'package:date_format_field/date_format_field.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';
import 'package:phone_form_field/phone_form_field.dart';

import 'add_driver_form_bloc.dart';

@RoutePage()
class AddDriverPage extends StatelessWidget
    with Validator
    implements AutoRouteWrapper {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AddDriverFormBloc, AddDriverFormState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              spacing: 20,
              children: [
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    // Driver Name
                    TextFieldWithLabel(
                      label: S.current.firstName,
                      placeholder: S.current.firstName,
                      value: state.driverInfo.firstName,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) =>
                          validateIsEmpty(value, S.current.firstName),
                      onChanged: (value) => context
                          .read<AddDriverFormBloc>()
                          .add(AddDriverFormEvent.driverFirstNameChanged(
                              value ?? "")),
                    ),
                    TextFieldWithLabel(
                      label: S.current.lastName,
                      placeholder: S.current.lastName,
                      value: state.driverInfo.lastName,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) =>
                          validateIsEmpty(value, S.current.lastName),
                      onChanged: (value) => context
                          .read<AddDriverFormBloc>()
                          .add(AddDriverFormEvent.driverLastNameChanged(
                          value ?? "")),
                    ),
                    // Contact Number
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
                          searchBoxTextStyle:
                              TextStyle().descriptionStyle(context),
                        ),
                        onChanged: (phoneNumber) => context
                            .read<AddDriverFormBloc>()
                            .add(AddDriverFormEvent.contactNumberChanged(
                                phoneNumber)),
                        enabled: true,
                        isCountrySelectionEnabled: true,
                        isCountryButtonPersistent: true,
                        decoration: InputDecoration(
                          hintText: "Enter your phone number",
                          hintStyle: TextStyle()
                              .descriptionStyle(context, fontSize: 12),
                          // errorText: state.validationErrors['phoneNumber'],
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

                    // Emergency Contact Number
                    // SizedBox(
                    //   width: 300,
                    //   child: PhoneFormField(
                    //     initialValue: PhoneNumber.parse('+91'),
                    //     style: TextStyle().descriptionStyle(
                    //       context,
                    //     ),
                    //     countrySelectorNavigator:
                    //         CountrySelectorNavigator.draggableBottomSheet(
                    //       backgroundColor: context.theme.colorScheme.surface,
                    //       searchBoxTextStyle:
                    //           TextStyle().descriptionStyle(context),
                    //     ),
                    //     onChanged: (phoneNumber) => context
                    //         .read<AddDriverFormBloc>()
                    //         .add(AddDriverFormEvent
                    //             .emergencyContactNumberChanged(phoneNumber)),
                    //     enabled: true,
                    //     isCountrySelectionEnabled: true,
                    //     isCountryButtonPersistent: true,
                    //     decoration: InputDecoration(
                    //       hintText: "Enter your phone number",
                    //       hintStyle: TextStyle()
                    //           .descriptionStyle(context, fontSize: 12),
                    //       // errorText: state.validationErrors['phoneNumber'],
                    //       border: const OutlineInputBorder(),
                    //     ),
                    //     countryButtonStyle: CountryButtonStyle(
                    //         textStyle: TextStyle().descriptionStyle(context),
                    //         showDialCode: true,
                    //         showIsoCode: false,
                    //         showFlag: true,
                    //         flagSize: 16),
                    //     autovalidateMode: AutovalidateMode.onUserInteraction,
                    //   ),
                    // ),
                    // Email Address
                    TextFieldWithLabel(
                      label: S.current.email,
                      placeholder: S.current.emailPlaceholder,
                      value: state.driverInfo.email,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) => validateEmail(value),
                      onChanged: (value) => context
                          .read<AddDriverFormBloc>()
                          .add(AddDriverFormEvent.emailChanged(value ?? "")),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    // Date of Birth
                    SizedBox(
                      width: 300,
                      child: DateFormatField(
                        type: DateFormatType.type4,
                        decoration: InputDecoration(
                          labelText: S.current.dobLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onComplete: (date) {
                          context.read<AddDriverFormBloc>().add(
                              AddDriverFormEvent.dateOfBirthChanged(
                                  date ?? DateTime.now()));
                        },
                      ),
                    ),
                    // aadhar Number
                    TextFieldWithLabel(
                      label: S.current.addharNo,
                      placeholder: S.current.addharNoPlaceHolder,
                      value: state.driverInfo.aadharNumber,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) =>
                          validateIsEmpty(value, S.current.addharNo),
                      onChanged: (value) => context
                          .read<AddDriverFormBloc>()
                          .add(AddDriverFormEvent.aadharNumberChanged(
                              value ?? "")),
                    ),
                    // pan Number
                    TextFieldWithLabel(
                      label: S.current.panCardNo,
                      placeholder: S.current.panCardNoPlaceHolder,
                      value: state.driverInfo.panNumber,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) =>
                          validateIsEmpty(value, S.current.panCardNo),
                      onChanged: (value) => context
                          .read<AddDriverFormBloc>()
                          .add(
                              AddDriverFormEvent.panNumberChanged(value ?? "")),
                    ),
                    // License Number
                    TextFieldWithLabel(
                      label: S.current.licenceNo,
                      placeholder: S.current.licenceNoPlaceHolder,
                      value: state.driverInfo.licenseNumber,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) =>
                          validateIsEmpty(value, S.current.licenceNo),
                      onChanged: (value) => context
                          .read<AddDriverFormBloc>()
                          .add(AddDriverFormEvent.licenseNumberChanged(
                          value ?? "")),
                    ),
                    // License Expiry Date
                    TextFieldWithLabel(
                      label: S.current.licenceExpDate,
                      placeholder: S.current.licenceExpDatePlaceHolder,
                      value: state.driverInfo.licenseValidityUpto,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) =>
                          validateIsEmpty(value, S.current.licenceExpDate),
                      onChanged: (value) => context
                          .read<AddDriverFormBloc>()
                          .add(AddDriverFormEvent.licenseValidityUptoChanged(
                              value ?? "")),
                    ),
                    SizedBox(
                      width: 300,
                      child: DateFormatField(
                        type: DateFormatType.type2,
                        decoration: InputDecoration(
                          labelText: S.current.dobLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onComplete: (date) {
                          context.read<AddDriverFormBloc>().add(
                              AddDriverFormEvent.dateOfBirthChanged(
                                  date ?? DateTime.now()));
                        },
                      ),
                    ),
                    // Driver Address
                    AddressFieldsWidget<AddDriverFormBloc, AddDriverFormState>(
                      state: state,
                      addressLine1Value:
                          state.driverInfo.address?.addressLine1 ?? '',
                      addressLine2Value:
                          state.driverInfo.address?.addressLine2 ?? '',
                      areaValue: state.driverInfo.address?.area ?? '',
                      cityValue: state.driverInfo.address?.city ?? '',
                      stateValue: state.driverInfo.address?.state ?? '',
                      countryValue: state.driverInfo.address?.country ?? '',
                      pinCodeValue: state.driverInfo.address?.pinCode ?? '',
                      onAddressChanged: (tuple) {
                        if (tuple != null) {
                          context.read<AddDriverFormBloc>().add(
                              AddDriverFormEvent.addressChanged(tuple.item0));
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
                ElevatedButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () => context
                          .read<AddDriverFormBloc>()
                          .add(AddDriverFormEvent.submitted()),
                  child: state.isSubmitting
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(S.current.save),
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
      create: (context) =>
          AddDriverFormBloc()..add(AddDriverFormEvent.started()),
      child: this,
    );
  }
}
