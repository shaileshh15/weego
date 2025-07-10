import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:admin/src/modules/students/parent/parent_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

// import 'package:intl_phone_field/country_picker_dialog.dart';
// import 'package:intl_phone_field/intl_phone_field.dart';
// import 'package:intl_phone_field/phone_number.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../common/phone_number/phone_number_text_field.dart';

class ParentWidget extends StatelessWidget
    with Validator, LogMixin
    implements AutoRouteWrapper {
  ParentWidget({super.key, required this.parentLabel, this.isOptional = true});

  final double intrinsicWidth = 300;
  final String parentLabel;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParentBloc, ParentState>(
      builder: (context, state) {
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.start,
          alignment: WrapAlignment.start,
          verticalDirection: VerticalDirection.down,
          direction: Axis.horizontal,
          runAlignment: WrapAlignment.start,
          runSpacing: 20,
          spacing: 20,
          children: [
            TextFieldWithLabel(
                label: "$parentLabel First Name",
                placeholder: "Enter $parentLabel's First Name",
                onChanged: (value) {
                  logD("Value: $value");
                  state.validationManager.clearFieldError('firstName');
                  context.read<ParentBloc>().add(
                        ParentEvent.firstNameChanged(value ?? ""),
                      );
                },
                controller: state.controllers['firstName'],
                // value: state.parentInfo.firstName,
                validator: (value) => isOptional
                    ? null
                    : state.validationManager.validateField('firstName', value)),
            TextFieldWithLabel(
                label: "$parentLabel Last Name",
                placeholder: "Enter $parentLabel's Last Name",
                onChanged: (value) {
                  state.validationManager.clearFieldError('lastName');
                  context.read<ParentBloc>().add(
                        ParentEvent.lastNameChanged(value ?? ""),
                      );
                },
                // value: state.parentInfo.lastName,
                controller: state.controllers['lastName'],
                validator: (value) => isOptional
                    ? null
                    : state.validationManager.validateField('lastName', value)),
            PhoneNumberTextField(
              label: "$parentLabel Phone",
              placeholder: "Enter $parentLabel's Phone",
              errorMsg: null,
              // value: state.parentInfo.phoneNumber,
              controller: state.phoneController,
              validator: (value) => isOptional
                  ? null
                  : state.validationManager.validateField('phoneNumber', value?.nsn),
              onChanged: (value) {
                state.validationManager.clearFieldError('phoneNumber');
                state.phoneController.value = value ??
                    PhoneNumber(isoCode: IsoCode.IN, nsn: "");
                context.read<ParentBloc>().add(
                      ParentEvent.phoneNumberChanged(value),
                    );
              },
              onTap: null,
            ),
            TextFieldWithLabel(
                label: S.current.emailLabel,
                placeholder: S.current.emailPlaceholder,
                onChanged: (value) {
                  state.validationManager.clearFieldError('email');
                  context.read<ParentBloc>().add(
                        ParentEvent.emailChanged(value ?? ""),
                      );
                },
                textInputFormatter: [ LowerCaseTextFormatter(),],
                // value: state.parentInfo.email,
                controller: state.controllers['email'],
                validator: (value) => isOptional
                    ? null
                    : state.validationManager.validateField('email', value)),
            IntrinsicWidth(
              stepWidth: intrinsicWidth,
              child: DropdownButtonFormField2<Relationship>(
                value: state.parentInfo.relationship,
                validator: (value) => isOptional
                    ? null
                    : state.validationManager.validateField('relationship', value?.name),
                items: [
                  DropdownMenuItem(
                      value: Relationship.empty,
                      child: Text(
                          "${S.current.select} ${S.current.relationship}")),
                  DropdownMenuItem(
                      value: Relationship.father,
                      child: Text(Relationship.father.name.toTitleCase)),
                  DropdownMenuItem(
                      value: Relationship.mother,
                      child: Text(Relationship.mother.name.toTitleCase)),
                  DropdownMenuItem(
                      value: Relationship.guardian,
                      child: Text(Relationship.guardian.name.toTitleCase)),
                ],
                dropdownStyleData: DropdownStyleData(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                menuItemStyleData: const MenuItemStyleData(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                ),
                onChanged: (value) {
                  state.validationManager.clearFieldError('relationship');
                  context.read<ParentBloc>().add(
                        ParentEvent.relationshipChanged(
                            value ?? Relationship.empty),
                      );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildLabeledPhoneField(
    BuildContext context,
    String label,
    String placeholder, {
    String? errorMsg,
    required String value,
    String? Function(PhoneNumber?)? validator,
    required Function(PhoneNumber?)? onChanged,
    Function()? onTap,
    required PhoneController controller, // Add validator parameter
  }) {
    return PhoneNumberTextField(
      label: label,
      placeholder: placeholder,
      errorMsg: errorMsg,
      value: value,
      validator: validator,
      onChanged: onChanged,
      controller: controller,
      onTap: onTap,
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<ParentBloc>(),
      child: this, // this as the child Important!
    );
  }
}
