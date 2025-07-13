import 'dart:io';

import 'package:admin/src/app_pages.dart';
import 'package:admin/src/modules/common/address/address_fields_widget.dart';
import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:auto_route/auto_route.dart';
import 'package:date_format_field/date_format_field.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../common/image_module/file_upload_module.dart';
import '../../common/image_module/file_upload_mode.dart';
import 'package:file_selector/file_selector.dart';
import 'add_driver_form_bloc.dart';

@RoutePage()
class AddDriverPage extends StatelessWidget
    with Validator, LogMixin
    implements AutoRouteWrapper {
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

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  File? _image;
  Driver? driver; // Optional parameter for edit mode
  final bool isOptional;

  AddDriverPage({super.key, this.driver, this.isOptional = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AddDriverFormBloc, AddDriverFormState>(
        listener: (context, state) {
          // if (state.driverInfo.dateOfBirth.isNotEmpty) {
          //   _controller.text = state.controllers['dateOfBirth'].t;
          // } else {
          //   _controller.clear();
          // }
          if (state.errorMessage != null &&
              state.errorMessage?.isNotEmpty == true) {
            errorToast(context,
                errorTitle: "Error", errorDescription: state.errorMessage);
          }
          if (state.isSuccess) {
            successToast(context,
                title: "",
                description: driver != null
                    ? "Driver information updated successfully"
                    : "Driver information saved successfully");
            context.router.back();
          }
        },
        buildWhen: (previous, current) =>
        previous.isSubmitting != current.isSubmitting ||
            previous.isLoading != current.isLoading ||
            previous.isSuccess != current.isSuccess ||
            previous.driverInfo != current.driverInfo ||
            previous.driverInfo.id != current.driverInfo.id ||
            previous.vehicles != current.vehicles,
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Row(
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
                        borderRadius:
                        const BorderRadius.all(Radius.circular(10.0)),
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
                          "Driver Information",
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
                            // Driver Name
                            TextFieldWithLabel(
                                label: S.current.firstName,
                                placeholder: S.current.firstName,
                                // value: state.driverInfo.firstName,
                                controller: state.controllers['firstName'],
                                autoValidateMode:
                                AutovalidateMode.onUserInteraction,
                                validator: (value) =>
                                    state.validationManager
                                        .validateField('firstName', value),
                                onChanged: (value) {
                                  state.validationManager.clearFieldError(
                                      'firstName');
                                  context
                                      .read<AddDriverFormBloc>()
                                      .add(
                                      AddDriverFormEvent.driverFirstNameChanged(
                                          value ?? ""));
                                }
                            ),
                            // Last Name
                            TextFieldWithLabel(
                                label: S.current.lastName,
                                placeholder: S.current.lastName,
                                // value: state.driverInfo.lastName,
                                controller: state.controllers['lastName'],
                                autoValidateMode:
                                AutovalidateMode.onUserInteraction,
                                validator: (value) =>
                                    state.validationManager.validateField(
                                        'lastName', value),
                                onChanged: (value) {
                                  state.validationManager.clearFieldError(
                                      'lastName');
                                  context
                                      .read<AddDriverFormBloc>()
                                      .add(
                                      AddDriverFormEvent.driverLastNameChanged(
                                          value ?? ""));
                                }
                            ),
                            PhoneNumberTextField(
                              label: "Driver Phone",
                              placeholder: "Enter Driver's Phone",
                              errorMsg: null,
                              // value: state.parentInfo.phoneNumber,
                              controller: state.phoneController,
                              validator: (value) =>
                                  state.validationManager.validateField(
                                      'phoneNumber', value?.nsn),
                              onChanged: (value) {
                                state.validationManager.clearFieldError(
                                    'phoneNumber');
                                state.phoneController.value = value ??
                                    PhoneNumber(isoCode: IsoCode.IN, nsn: "");
                                context.read<AddDriverFormBloc>().add(
                                  AddDriverFormEvent.contactNumberChanged(
                                      value ??
                                          PhoneNumber(
                                              isoCode: IsoCode.IN,
                                              nsn: "")),
                                );
                              },
                              onTap: null,
                            ),
                            // Email Address
                            TextFieldWithLabel(
                              label: S.current.email,
                              placeholder: S.current.emailPlaceholder,
                              // value: state.driverInfo.email,
                              controller: state.controllers['email'],
                              autoValidateMode:
                              AutovalidateMode.onUserInteraction,
                              textInputFormatter: [
                                LowerCaseTextFormatter(),
                              ],
                              validator: (value) =>
                                  state.validationManager.validateField(
                                      'email', value),
                              onChanged: (value) {
                                state.validationManager.clearFieldError(
                                    'email');
                                context
                                    .read<AddDriverFormBloc>()
                                    .add(AddDriverFormEvent.emailChanged(
                                    value ?? ""));
                              },
                              keyboardType: TextInputType.emailAddress,
                            ),
                            // Date of Birth
                            DateFieldWithLabel(
                              label: S.current.dobLabel,
                              placeholder: S.current.dobLabel,
                              controller: state.controllers['dateOfBirth'],
                              validator: (value) =>
                                  state.validationManager.validateField(
                                      'dateOfBirth', value),
                              onDateChanged: (date) {
                                state.validationManager.clearFieldError(
                                    'dateOfBirth');
                                // final formattedDate = date != null
                                //     ? "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}"
                                //     : "";
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.dateOfBirthChanged(
                                        date ?? DateTime.now()));
                              },
                            ),
                            // aadhar Number
                            TextFieldWithLabel(
                              label: S.current.addharNo,
                              placeholder: S.current.addharNoPlaceHolder,
                              // value: state.driverInfo.aadharNumber,
                              controller: state.controllers['aadharNumber'],
                              autoValidateMode:
                              AutovalidateMode.onUserInteraction,
                              validator: (value) =>
                                  state.validationManager.validateField(
                                      'aadharNumber', value),
                              onChanged: (value) {
                                state.validationManager.clearFieldError(
                                    'aadharNumber');
                                context
                                    .read<AddDriverFormBloc>()
                                    .add(AddDriverFormEvent.aadharNumberChanged(
                                value ?? ""));
                              },
                            ),
                            // pan Number
                            TextFieldWithLabel(
                              label: S.current.panCardNo,
                              placeholder: S.current.panCardNoPlaceHolder,
                              // value: state.driverInfo.panNumber,
                              controller: state.controllers['panNumber'],
                              autoValidateMode:
                              AutovalidateMode.onUserInteraction,
                              validator: (value) =>
                                  state.validationManager.validateField(
                                      'panNumber', value),
                              // validateIsEmpty(value, S.current.panCardNo),
                              textInputFormatter: [
                                UpperCaseTextFormatter(),
                              ],
                              onChanged: (value) {
                                state.validationManager.clearFieldError(
                                    'panNumber');
                                context
                                    .read<AddDriverFormBloc>()
                                    .add(AddDriverFormEvent.panNumberChanged(
                                    value ?? ""));
                              },
                            ),
                            // License Number
                            TextFieldWithLabel(
                              label: S.current.licenceNo,
                              placeholder: S.current.licenceNoPlaceHolder,
                              // value: state.driverInfo.licenseNumber,
                              controller: state.controllers['licenseNumber'],
                              autoValidateMode:
                              AutovalidateMode.onUserInteraction,
                              validator: (value) =>
                                  state.validationManager.validateField(
                                      'licenseNumber', value),
                              onChanged: (value) {
                                state.validationManager.clearFieldError(
                                    'licenseNumber');
                                context
                                    .read<AddDriverFormBloc>()
                                    .add(
                                    AddDriverFormEvent.licenseNumberChanged(
                                        value ?? ""));
                              },
                            ),
                            // License Expiry Date
                            DateFieldWithLabel(
                              label: S.current.licenceExpDate,
                              placeholder: S.current.licenceExpDatePlaceHolder,
                              controller: state
                                  .controllers['licenseValidityUpto'],
                              validator: (value) =>
                                  state.validationManager.validateField(
                                      'licenseValidityUpto', value),
                              onDateChanged: (date) {
                                state.validationManager.clearFieldError(
                                    'licenseValidityUpto');
                                // final formattedDate = date != null
                                //     ? "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}"
                                //     : "";
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent
                                        .licenseValidityUptoChanged(
                                        date ?? DateTime.now()));
                              },
                            ),

                            // Emergency Contact Name
                            TextFieldWithLabel(
                              label: "Emergency Contact Name",
                              placeholder: 'Emergency Contact Name',
                              // value: state.driverInfo.firstName,
                              controller: state
                                  .controllers['emergencyContactName'],
                              autoValidateMode:
                              AutovalidateMode.onUserInteraction,
                              validator: (value) =>
                                  state.validationManager
                                      .validateField(
                                      'emergencyContactName', value),
                              onChanged: (value) {
                                state.validationManager.clearFieldError(
                                    'emergencyContactName');
                                context
                                    .read<AddDriverFormBloc>()
                                    .add(
                                    AddDriverFormEvent.emergencyContactName(
                                        value ?? ""));
                              },
                            ),
                            PhoneNumberTextField(
                              label: "Emergency Contact Phone",
                              placeholder: "Enter Emergency Contact Phone Number",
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
                                state.emergencyPhoneController.value = value ??
                                    PhoneNumber(isoCode: IsoCode.IN, nsn: "");
                                context.read<AddDriverFormBloc>().add(
                                  AddDriverFormEvent
                                      .emergencyContactNumberChanged(
                                      value ??
                                          PhoneNumber(
                                              isoCode: IsoCode.IN,
                                              nsn: "")),
                                );
                              },
                              onTap: null,
                            ),
                          ],
                        ),
                        Text(
                          "Driver Address",
                          style: TextStyle().titleFontStyle(context,
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        // Driver Address
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.start,
                          alignment: WrapAlignment.start,
                          verticalDirection: VerticalDirection.down,
                          direction: Axis.horizontal,
                          runAlignment: WrapAlignment.start,
                          runSpacing: 20,
                          spacing: 20,
                          children: [
                            // Address Fields
                            // Driver Address
                            AddressFieldsWidget<AddDriverFormBloc,
                                AddDriverFormState>(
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
                                  context.read<AddDriverFormBloc>().add(
                                      AddDriverFormEvent.addressChanged(
                                          tuple.item0));
                                }
                              },
                              onAddressLine1Changed: (value) {
                                state.validationManager.clearFieldError('addressLine1');
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.addressLine1Changed(
                                        value ?? ''));
                              },
                              onAddressLine2Changed: (value) {
                                state.validationManager.clearFieldError('addressLine2');
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.addressLine2Changed(
                                        value ?? ''));
                              },
                              onAreaChanged: (value) {
                                state.validationManager.clearFieldError('area');
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.areaChanged(
                                        value ?? ''));
                              },
                              onCityChanged: (value) {
                                state.validationManager.clearFieldError('city');
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.cityChanged(
                                        value ?? ''));
                              },
                              onStateChanged: (value) {
                                state.validationManager.clearFieldError('state');
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.stateChanged(
                                        value ?? ''));
                              },
                              onCountryChanged: (value) {
                                state.validationManager.clearFieldError('country');
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.countryChanged(
                                        value ?? ''));
                              },
                              onPinCodeChanged: (value) {
                                state.validationManager.clearFieldError('pinCode');
                                context.read<AddDriverFormBloc>().add(
                                    AddDriverFormEvent.pinCodeChanged(
                                        value ?? ''));
                              },
                            ),
                          ],
                        ),
                        FileUploadModule(
                          mode: FileUploadMode.documentUpload,
                          title: 'Driver Documents',
                          allowedExtensions: const [
                            'jpg',
                            'jpeg',
                            'png',
                            'pdf',
                            'doc',
                            'docx'
                          ],
                          maxFileSizeInMB: 10,
                          allowMultiple: true,
                          maxFiles: 5,
                          onFilesSelected: (List<XFile> files) {
                            // Handle selected XFile objects for document mode
                            // You can add an event to handle driver documents here
                            // context.read<AddDriverFormBloc>().add(
                            //     AddDriverFormEvent.documentsSelected(files));
                          },
                        ),
                        _buildSubmitButton(context, state),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, AddDriverFormState state) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: () => context.router.back(),
            child: Text('Cancel'),
          ),
          const SizedBox(width: 20),
          Flexible(
            child: ElevatedButton(
              onPressed: state.isSubmitting
                  ? null
                  : () {
                logD("Driver Info: ${state.driverInfo.toJson()}");
                if (_formKey.currentState?.validate() ?? false) {
                  context.read<AddDriverFormBloc>().add(
                    driver != null
                        ? AddDriverFormEvent.updateDriver(
                        state.driverInfo)
                        : AddDriverFormEvent.submitted(
                        state.driverInfo),
                  );
                } else {
                  errorToast(context,
                      errorTitle: "Error",
                      errorDescription:
                      "Please fill all required fields.");
                }
              },
              child: state.isSubmitting
                  ? CircularProgressIndicator(
                color: context.theme.colorScheme.onPrimary,
              )
                  : Text(driver != null ? 'Update' : S.current.save),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      GetIt.instance<AddDriverFormBloc>()
        ..add(driver != null
            ? AddDriverFormEvent.loadDriver(driver!)
            : AddDriverFormEvent.started()),
      child: this,
    );
  }
}
