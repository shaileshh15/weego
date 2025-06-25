import 'dart:convert';

import 'package:darq/darq.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../google_places/widgets/simple_places_dialog.dart';
import 'address_search_content.dart' as sdk;
import 'address_dialog_manager.dart';

class AddressFieldsWidget<B extends BlocBase<S>, S> extends StatelessWidget
    with LogMixin {
  final S state;
  final Function(Tuple2<Address, LatLng>?)? onAddressChanged;
  final Function(String?)? onAreaChanged;
  final Function(String?)? onCityChanged;
  final Function(String?)? onStateChanged;
  final Function(String?)? onCountryChanged;
  final Function(String?)? onPinCodeChanged;
  final String addressLine1Value;
  final String addressLine2Value;
  final String areaValue;
  final String cityValue;
  final String stateValue;
  final String countryValue;
  final String pinCodeValue;
  final String keyPrefix;

  AddressFieldsWidget({
    super.key,
    required this.state,
    required this.onAddressChanged,
    this.onAreaChanged,
    this.onCityChanged,
    this.onStateChanged,
    this.onCountryChanged,
    this.onPinCodeChanged,
    this.addressLine1Value = '',
    this.addressLine2Value = '',
    this.areaValue = '',
    this.cityValue = '',
    this.stateValue = '',
    this.countryValue = '',
    this.pinCodeValue = '',
    this.keyPrefix = '',
  });

  // Define your validation configuration
  late final FormValidationManager _validationManager = FormValidationManager(
    fieldConfigs: {
      'addressLine1': FormFieldConfig(
        fieldName: 'Address Line 1',
        isRequired: true,
      ),
      'addressLine2': FormFieldConfig(
        fieldName: 'Address Line 2',
        isRequired: false,
      ),
      'area': FormFieldConfig(
        fieldName: 'area',
        isRequired: false,
      ),
      'city': FormFieldConfig(
        fieldName: 'City',
        isRequired: true,
        validationPattern: ValidationPattern.name,
      ),
      'state': FormFieldConfig(
        fieldName: 'State',
        isRequired: false,
        validationPattern: ValidationPattern.name,
      ),
      'country': FormFieldConfig(
        fieldName: 'Country',
        isRequired: false,
        validationPattern: ValidationPattern.name,
      ),
      'pinCode': FormFieldConfig(
        fieldName: 'PIN Code',
        isRequired: true,
        validationPattern: ValidationPattern.pincode,
      ),
    },
  );

  @override
  Widget build(BuildContext context) {
    logD("state : $addressLine1Value $addressLine2Value $areaValue $cityValue $stateValue $countryValue $pinCodeValue");
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        TextFieldWithLabel(
          postfixIcon: Icon(Icons.location_on),
          onPostfixIconTap: () async => selectAddress(context),
          label: 'Address',
          placeholder: 'Enter Address',
          value: addressLine1Value,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) =>
              _validationManager.validateField('addressLine1', value),
          // Add the keyPrefix to make each key unique across widget instances
          key: ValueKey('${keyPrefix}addressLine1${addressLine1Value.isEmpty ? '' : '_$addressLine1Value'}'),
        ),
        TextFieldWithLabel(
          label: 'Address Line 2',
          placeholder: 'Enter Address Line 2',
          value: addressLine2Value,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) =>
              _validationManager.validateField('addressLine2', value),
          key: ValueKey('${keyPrefix}addressLine2${addressLine2Value.isEmpty ? '' : '_$addressLine2Value'}'),
        ),
        // Update all other TextFieldWithLabel widgets similarly
        TextFieldWithLabel(
          label: 'Area',
          placeholder: 'Enter Area',
          value: areaValue,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => _validationManager.validateField('area', value),
          key: ValueKey('${keyPrefix}area${areaValue.isEmpty ? '' : '_$areaValue'}'),
        ),
        TextFieldWithLabel(
          label: 'City',
          placeholder: 'Enter City',
          value: cityValue,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => _validationManager.validateField('city', value),
          key: ValueKey('${keyPrefix}city${cityValue.isEmpty ? '' : '_$cityValue'}'),
        ),
        TextFieldWithLabel(
          label: 'State',
          placeholder: 'Enter State',
          value: stateValue,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => _validationManager.validateField('state', value),
          key: ValueKey('${keyPrefix}state${stateValue.isEmpty ? '' : '_$stateValue'}'),
        ),
        TextFieldWithLabel(
          label: 'Country',
          placeholder: 'Enter Country',
          value: countryValue,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => _validationManager.validateField('country', value),
          key: ValueKey('${keyPrefix}country${countryValue.isEmpty ? '' : '_$countryValue'}'),
        ),
        TextFieldWithLabel(
          label: 'Pin Code',
          placeholder: 'Enter Pin Code',
          value: pinCodeValue,
          autoValidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => _validationManager.validateField('pinCode', value),
          key: ValueKey('${keyPrefix}pinCode${pinCodeValue.isEmpty ? '' : '_$pinCodeValue'}'),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  // Future<void> _showPlacesDialog(BuildContext context) async {
  //   final result = await SimplePlacesDialog.show(context);
  //   if (result != null) {
  //     logD("result : $result");
  //     // setState(() {
  //     //   _selectedPlace = result;
  //     // });
  //   }
  // }

  Future<sdk.Place?> showAddressSelectionDialog(BuildContext context) async {
    return showDialog<sdk.Place>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: sdk.AddressSearchContent(),
        );
      },
    );
  }

  void selectAddress(BuildContext context) async {
    final sdk.Place? selectedPlace = await showAddressSelectionDialog(context);
    if (selectedPlace != null) {
      // print all the field values of selectedPlace
      logD("fullAddress ${selectedPlace.fullAddress}");

      // final streetAddress = [
      //   selectedPlace.streetNumber,
      //   selectedPlace.street,
      // ].where((element) => element != null && element.isNotEmpty).join(' ');
      final address = Address(
        fullAddress: selectedPlace.fullAddress ?? "",
        addressLine1: "${selectedPlace.name}, ${selectedPlace.address}",
        addressLine2: selectedPlace.address2,
        area: selectedPlace.area,
        city: selectedPlace.city ?? "",
        pinCode: selectedPlace.zipCode ?? "",
        //area: selectedPlace. ?? "",
        state: selectedPlace.state ?? "",
        country: selectedPlace.country ?? "",
      );
      // Update the entire address object in one event
      if (context.mounted && onAddressChanged != null) {
        // Debug log
        Tuple2<Address, LatLng> tuple = Tuple2(
          address,
          LatLng(selectedPlace.latitude, selectedPlace.longitude),
        );
        onAddressChanged!(tuple);
      }
    }
  }

  Future<void> _showAddressDialog(BuildContext context) async {
    final apiKey = 'YOUR_GOOGLE_PLACES_API_KEY';

    final selectedPlace =
        await getIt<AddressDialogManager>().showAddressDialog(context, apiKey);

    if (selectedPlace != null) {
      // Format street address
      final streetAddress = [
        selectedPlace.streetNumber,
        selectedPlace.street,
      ].where((element) => element != null && element.isNotEmpty).join(' ');
      final address = Address(
        addressLine1: selectedPlace.name,
        addressLine2: streetAddress.removeSameSubString(selectedPlace.name),
        city: selectedPlace.city ?? "",
        pinCode: selectedPlace.zipCode ?? "",
        //area: selectedPlace. ?? "",
        state: selectedPlace.state ?? "",
        country: selectedPlace.country ?? "",
      );
      // Update the entire address object in one event
      if (context.mounted && onAddressChanged != null) {
        // Debug log
        Tuple2<Address, LatLng> tuple = Tuple2(
          address,
          LatLng(selectedPlace.latitude, selectedPlace.longitude),
        );
        onAddressChanged!(tuple);
      }
    }
  }

  String? validateIsEmpty(String? value, String errorMessage) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }
    return null;
  }

  String? validatePinCode(String? value, String errorMessage) {
    final regex = RegExp(r'^[1-9][0-9]{5}$');
    if (value == null || !regex.hasMatch(value)) {
      return errorMessage;
    }
    return null;
  }
}
