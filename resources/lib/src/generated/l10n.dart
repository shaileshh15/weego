// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name =
        (locale.countryCode?.isEmpty ?? false)
            ? locale.languageCode
            : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Admin`
  String get admin_app_name {
    return Intl.message('Admin', name: 'admin_app_name', desc: '', args: []);
  }

  /// `Driver`
  String get driver_app_name {
    return Intl.message('Driver', name: 'driver_app_name', desc: '', args: []);
  }

  /// `Parent`
  String get parent_app_name {
    return Intl.message('Parent', name: 'parent_app_name', desc: '', args: []);
  }

  /// `UnknownException ({errorCode})`
  String unknownException(Object errorCode) {
    return Intl.message(
      'UnknownException ($errorCode)',
      name: 'unknownException',
      desc: '',
      args: [errorCode],
    );
  }

  /// `parseException`
  String get parseException {
    return Intl.message(
      'parseException',
      name: 'parseException',
      desc: '',
      args: [],
    );
  }

  /// `cancellationException`
  String get cancellationException {
    return Intl.message(
      'cancellationException',
      name: 'cancellationException',
      desc: '',
      args: [],
    );
  }

  /// `noInternetException`
  String get noInternetException {
    return Intl.message(
      'noInternetException',
      name: 'noInternetException',
      desc: '',
      args: [],
    );
  }

  /// `timeoutException`
  String get timeoutException {
    return Intl.message(
      'timeoutException',
      name: 'timeoutException',
      desc: '',
      args: [],
    );
  }

  /// `badCertificateException`
  String get badCertificateException {
    return Intl.message(
      'badCertificateException',
      name: 'badCertificateException',
      desc: '',
      args: [],
    );
  }

  /// `Can not connect to this host`
  String get canNotConnectToHost {
    return Intl.message(
      'Can not connect to this host',
      name: 'canNotConnectToHost',
      desc: '',
      args: [],
    );
  }

  /// `tokenExpired`
  String get tokenExpired {
    return Intl.message(
      'tokenExpired',
      name: 'tokenExpired',
      desc: '',
      args: [],
    );
  }

  /// `emptyEmail`
  String get emptyEmail {
    return Intl.message('emptyEmail', name: 'emptyEmail', desc: '', args: []);
  }

  /// `invalidEmail`
  String get invalidEmail {
    return Intl.message(
      'invalidEmail',
      name: 'invalidEmail',
      desc: '',
      args: [],
    );
  }

  /// `invalidPassword`
  String get invalidPassword {
    return Intl.message(
      'invalidPassword',
      name: 'invalidPassword',
      desc: '',
      args: [],
    );
  }

  /// `invalidUserName`
  String get invalidUserName {
    return Intl.message(
      'invalidUserName',
      name: 'invalidUserName',
      desc: '',
      args: [],
    );
  }

  /// `invalidPhoneNumber`
  String get invalidPhoneNumber {
    return Intl.message(
      'invalidPhoneNumber',
      name: 'invalidPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `invalidDateTime`
  String get invalidDateTime {
    return Intl.message(
      'invalidDateTime',
      name: 'invalidDateTime',
      desc: '',
      args: [],
    );
  }

  /// `passwordsAreNotMatch`
  String get passwordsAreNotMatch {
    return Intl.message(
      'passwordsAreNotMatch',
      name: 'passwordsAreNotMatch',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong please try again after sometime.`
  String get genericError {
    return Intl.message(
      'Something went wrong please try again after sometime.',
      name: 'genericError',
      desc: '',
      args: [],
    );
  }

  /// `Sign in`
  String get sign_in {
    return Intl.message('Sign in', name: 'sign_in', desc: '', args: []);
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Password*`
  String get password {
    return Intl.message('Password*', name: 'password', desc: '', args: []);
  }

  /// `Username`
  String get hintUserName {
    return Intl.message('Username', name: 'hintUserName', desc: '', args: []);
  }

  /// `Password`
  String get hintPassword {
    return Intl.message('Password', name: 'hintPassword', desc: '', args: []);
  }

  /// `Login to Continue`
  String get login {
    return Intl.message('Login to Continue', name: 'login', desc: '', args: []);
  }

  /// `Signing in...`
  String get signInButtonLoadingLabel {
    return Intl.message(
      'Signing in...',
      name: 'signInButtonLoadingLabel',
      desc: '',
      args: [],
    );
  }

  /// `Sending OTP...`
  String get signInButtonLoadingLabelOtp {
    return Intl.message(
      'Sending OTP...',
      name: 'signInButtonLoadingLabelOtp',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get nextButtonLabel {
    return Intl.message('Next', name: 'nextButtonLabel', desc: '', args: []);
  }

  /// `Forgot your password?`
  String get forgot_password {
    return Intl.message(
      'Forgot your password?',
      name: 'forgot_password',
      desc: '',
      args: [],
    );
  }

  /// `Contact Support`
  String get contact_support {
    return Intl.message(
      'Contact Support',
      name: 'contact_support',
      desc: '',
      args: [],
    );
  }

  /// `or`
  String get or {
    return Intl.message('or', name: 'or', desc: '', args: []);
  }

  /// `Dashboard`
  String get dashboard {
    return Intl.message('Dashboard', name: 'dashboard', desc: '', args: []);
  }

  /// `School`
  String get school {
    return Intl.message('School', name: 'school', desc: '', args: []);
  }

  /// `VehicleTracking`
  String get vehicleTracking {
    return Intl.message(
      'VehicleTracking',
      name: 'vehicleTracking',
      desc: '',
      args: [],
    );
  }

  /// `Vehicle`
  String get vehicle {
    return Intl.message('Vehicle', name: 'vehicle', desc: '', args: []);
  }

  /// `Students`
  String get students {
    return Intl.message('Students', name: 'students', desc: '', args: []);
  }

  /// `Rides`
  String get rides {
    return Intl.message('Rides', name: 'rides', desc: '', args: []);
  }

  /// `Buses`
  String get buses {
    return Intl.message('Buses', name: 'buses', desc: '', args: []);
  }

  /// `Drivers`
  String get drivers {
    return Intl.message('Drivers', name: 'drivers', desc: '', args: []);
  }

  /// `Routes`
  String get routes {
    return Intl.message('Routes', name: 'routes', desc: '', args: []);
  }

  /// `Reports`
  String get reports {
    return Intl.message('Reports', name: 'reports', desc: '', args: []);
  }

  /// `Attendee`
  String get attendee {
    return Intl.message('Attendee', name: 'attendee', desc: '', args: []);
  }

  /// `Configuration`
  String get configuration {
    return Intl.message(
      'Configuration',
      name: 'configuration',
      desc: '',
      args: [],
    );
  }

  /// `Support`
  String get support {
    return Intl.message('Support', name: 'support', desc: '', args: []);
  }

  /// `Q&A`
  String get qa {
    return Intl.message('Q&A', name: 'qa', desc: '', args: []);
  }

  /// `Support`
  String get supportSection {
    return Intl.message('Support', name: 'supportSection', desc: '', args: []);
  }

  /// `Student Name`
  String get student_name {
    return Intl.message(
      'Student Name',
      name: 'student_name',
      desc: '',
      args: [],
    );
  }

  /// `Student ID`
  String get student_id {
    return Intl.message('Student ID', name: 'student_id', desc: '', args: []);
  }

  /// `Parent Name`
  String get parent_name {
    return Intl.message('Parent Name', name: 'parent_name', desc: '', args: []);
  }

  /// `Parent Mobile`
  String get parent_mobile_no {
    return Intl.message(
      'Parent Mobile',
      name: 'parent_mobile_no',
      desc: '',
      args: [],
    );
  }

  /// `Area`
  String get area {
    return Intl.message('Area', name: 'area', desc: '', args: []);
  }

  /// `Tagged Route No`
  String get tagged_route_no {
    return Intl.message(
      'Tagged Route No',
      name: 'tagged_route_no',
      desc: '',
      args: [],
    );
  }

  /// `Add Student`
  String get add_student {
    return Intl.message('Add Student', name: 'add_student', desc: '', args: []);
  }

  /// `Upload Students Data`
  String get upload_students_data {
    return Intl.message(
      'Upload Students Data',
      name: 'upload_students_data',
      desc: '',
      args: [],
    );
  }

  /// `Vehicle Description`
  String get vehicleDescription {
    return Intl.message(
      'Vehicle Description',
      name: 'vehicleDescription',
      desc: '',
      args: [],
    );
  }

  /// `Vehicle No.`
  String get vehicleNo {
    return Intl.message('Vehicle No.', name: 'vehicleNo', desc: '', args: []);
  }

  /// `Vehicle Type`
  String get vehicleType {
    return Intl.message(
      'Vehicle Type',
      name: 'vehicleType',
      desc: '',
      args: [],
    );
  }

  /// `Seating Capacity`
  String get seatingCapacity {
    return Intl.message(
      'Seating Capacity',
      name: 'seatingCapacity',
      desc: '',
      args: [],
    );
  }

  /// `Route`
  String get route {
    return Intl.message('Route', name: 'route', desc: '', args: []);
  }

  /// `Add Vehicle`
  String get addVehicle {
    return Intl.message('Add Vehicle', name: 'addVehicle', desc: '', args: []);
  }

  /// `Upload Vehicles Data`
  String get uploadVehiclesData {
    return Intl.message(
      'Upload Vehicles Data',
      name: 'uploadVehiclesData',
      desc: '',
      args: [],
    );
  }

  /// `Driver Name`
  String get driverName {
    return Intl.message('Driver Name', name: 'driverName', desc: '', args: []);
  }

  /// `Driver ID`
  String get driverId {
    return Intl.message('Driver ID', name: 'driverId', desc: '', args: []);
  }

  /// `Bus ID`
  String get busId {
    return Intl.message('Bus ID', name: 'busId', desc: '', args: []);
  }

  /// `Add Driver`
  String get addDriver {
    return Intl.message('Add Driver', name: 'addDriver', desc: '', args: []);
  }

  /// `Upload Driver Data`
  String get uploadDriverData {
    return Intl.message(
      'Upload Driver Data',
      name: 'uploadDriverData',
      desc: '',
      args: [],
    );
  }

  /// `Route Name`
  String get routeName {
    return Intl.message('Route Name', name: 'routeName', desc: '', args: []);
  }

  /// `Route ID`
  String get routeId {
    return Intl.message('Route ID', name: 'routeId', desc: '', args: []);
  }

  /// `From Stop`
  String get fromStop {
    return Intl.message('From Stop', name: 'fromStop', desc: '', args: []);
  }

  /// `No. of stops`
  String get noOfStops {
    return Intl.message('No. of stops', name: 'noOfStops', desc: '', args: []);
  }

  /// `Travel time`
  String get travelTime {
    return Intl.message('Travel time', name: 'travelTime', desc: '', args: []);
  }

  /// `Add Route`
  String get addRoute {
    return Intl.message('Add Route', name: 'addRoute', desc: '', args: []);
  }

  /// `Upload Route Data`
  String get uploadRouteData {
    return Intl.message(
      'Upload Route Data',
      name: 'uploadRouteData',
      desc: '',
      args: [],
    );
  }

  /// `Search for anything...`
  String get searchAnything {
    return Intl.message(
      'Search for anything...',
      name: 'searchAnything',
      desc: '',
      args: [],
    );
  }

  /// `Add Route`
  String get add_route {
    return Intl.message('Add Route', name: 'add_route', desc: '', args: []);
  }

  /// `Search/Add route`
  String get search_add_route {
    return Intl.message(
      'Search/Add route',
      name: 'search_add_route',
      desc: '',
      args: [],
    );
  }

  /// `Route ID`
  String get route_id {
    return Intl.message('Route ID', name: 'route_id', desc: '', args: []);
  }

  /// `Travel Time`
  String get travel_time {
    return Intl.message('Travel Time', name: 'travel_time', desc: '', args: []);
  }

  /// `Map to select Stops - and route planning using google maps`
  String get map_instructions {
    return Intl.message(
      'Map to select Stops - and route planning using google maps',
      name: 'map_instructions',
      desc: '',
      args: [],
    );
  }

  /// `Select Route`
  String get select_route {
    return Intl.message(
      'Select Route',
      name: 'select_route',
      desc: '',
      args: [],
    );
  }

  /// `Assign Bus`
  String get assign_bus {
    return Intl.message('Assign Bus', name: 'assign_bus', desc: '', args: []);
  }

  /// `Driver`
  String get driver {
    return Intl.message('Driver', name: 'driver', desc: '', args: []);
  }

  /// `Stop Name`
  String get stop_name {
    return Intl.message('Stop Name', name: 'stop_name', desc: '', args: []);
  }

  /// `Latitude`
  String get latitude {
    return Intl.message('Latitude', name: 'latitude', desc: '', args: []);
  }

  /// `Longitude`
  String get longitude {
    return Intl.message('Longitude', name: 'longitude', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Please add route name.`
  String get errRouteName {
    return Intl.message(
      'Please add route name.',
      name: 'errRouteName',
      desc: '',
      args: [],
    );
  }

  /// `Please enter route ID.`
  String get errRouteId {
    return Intl.message(
      'Please enter route ID.',
      name: 'errRouteId',
      desc: '',
      args: [],
    );
  }

  /// `Please add travel time.`
  String get errTravelTime {
    return Intl.message(
      'Please add travel time.',
      name: 'errTravelTime',
      desc: '',
      args: [],
    );
  }

  /// `Please select bus.`
  String get errBus {
    return Intl.message(
      'Please select bus.',
      name: 'errBus',
      desc: '',
      args: [],
    );
  }

  /// `Please select driver.`
  String get errDriver {
    return Intl.message(
      'Please select driver.',
      name: 'errDriver',
      desc: '',
      args: [],
    );
  }

  /// `Please select stops.`
  String get errStop {
    return Intl.message(
      'Please select stops.',
      name: 'errStop',
      desc: '',
      args: [],
    );
  }

  /// `Please select route.`
  String get errRoute {
    return Intl.message(
      'Please select route.',
      name: 'errRoute',
      desc: '',
      args: [],
    );
  }

  /// `Assign Route`
  String get assignRoute {
    return Intl.message(
      'Assign Route',
      name: 'assignRoute',
      desc: '',
      args: [],
    );
  }

  /// `Logout`
  String get logout {
    return Intl.message('Logout', name: 'logout', desc: '', args: []);
  }

  /// `Select Driver to Track`
  String get selectBus {
    return Intl.message(
      'Select Driver to Track',
      name: 'selectBus',
      desc: '',
      args: [],
    );
  }

  /// `Licence No`
  String get licenceNo {
    return Intl.message('Licence No', name: 'licenceNo', desc: '', args: []);
  }

  /// `Licence Exp. Date`
  String get licenceExpDate {
    return Intl.message(
      'Licence Exp. Date',
      name: 'licenceExpDate',
      desc: '',
      args: [],
    );
  }

  /// `Select`
  String get select {
    return Intl.message('Select', name: 'select', desc: '', args: []);
  }

  /// `Relationship`
  String get relationship {
    return Intl.message(
      'Relationship',
      name: 'relationship',
      desc: '',
      args: [],
    );
  }

  /// `Email address`
  String get emailLabel {
    return Intl.message(
      'Email address',
      name: 'emailLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter Email address`
  String get emailPlaceholder {
    return Intl.message(
      'Enter Email address',
      name: 'emailPlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Phone number`
  String get phoneLabel {
    return Intl.message('Phone number', name: 'phoneLabel', desc: '', args: []);
  }

  /// `Gender`
  String get gender {
    return Intl.message('Gender', name: 'gender', desc: '', args: []);
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `Address Line 1`
  String get address_line1 {
    return Intl.message(
      'Address Line 1',
      name: 'address_line1',
      desc: '',
      args: [],
    );
  }

  /// `Address Line 2`
  String get address_line2 {
    return Intl.message(
      'Address Line 2',
      name: 'address_line2',
      desc: '',
      args: [],
    );
  }

  /// `Enter Address`
  String get addressPlaceHolder {
    return Intl.message(
      'Enter Address',
      name: 'addressPlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `City`
  String get city {
    return Intl.message('City', name: 'city', desc: '', args: []);
  }

  /// `State`
  String get state {
    return Intl.message('State', name: 'state', desc: '', args: []);
  }

  /// `Country`
  String get country {
    return Intl.message('Country', name: 'country', desc: '', args: []);
  }

  /// `Pin Code`
  String get pinCode {
    return Intl.message('Pin Code', name: 'pinCode', desc: '', args: []);
  }

  /// `Enter Pin Code`
  String get pinCodePlaceHolder {
    return Intl.message(
      'Enter Pin Code',
      name: 'pinCodePlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `Enter City`
  String get cityPlaceHolder {
    return Intl.message(
      'Enter City',
      name: 'cityPlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `Enter Admission No.`
  String get rollNoPlaceHolder {
    return Intl.message(
      'Enter Admission No.',
      name: 'rollNoPlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `Date of Birth`
  String get dob {
    return Intl.message('Date of Birth', name: 'dob', desc: '', args: []);
  }

  /// `Grade`
  String get grade {
    return Intl.message('Grade', name: 'grade', desc: '', args: []);
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Last Name`
  String get lastName {
    return Intl.message('Last Name', name: 'lastName', desc: '', args: []);
  }

  /// `Father`
  String get father {
    return Intl.message('Father', name: 'father', desc: '', args: []);
  }

  /// `Mother`
  String get mother {
    return Intl.message('Mother', name: 'mother', desc: '', args: []);
  }

  /// `Guardian`
  String get guardian {
    return Intl.message('Guardian', name: 'guardian', desc: '', args: []);
  }

  /// `Admission No.`
  String get rollNo {
    return Intl.message('Admission No.', name: 'rollNo', desc: '', args: []);
  }

  /// `First Name`
  String get firstName {
    return Intl.message('First Name', name: 'firstName', desc: '', args: []);
  }

  /// `Student First name`
  String get studentFirstNameLabel {
    return Intl.message(
      'Student First name',
      name: 'studentFirstNameLabel',
      desc: '',
      args: [],
    );
  }

  /// `Admission No.`
  String get studentRollNoLabel {
    return Intl.message(
      'Admission No.',
      name: 'studentRollNoLabel',
      desc: '',
      args: [],
    );
  }

  /// `Student Last name`
  String get studentLastNameLabel {
    return Intl.message(
      'Student Last name',
      name: 'studentLastNameLabel',
      desc: '',
      args: [],
    );
  }

  /// `Date of Birth`
  String get dobLabel {
    return Intl.message('Date of Birth', name: 'dobLabel', desc: '', args: []);
  }

  /// `Enter Student First name`
  String get studentFirstNamePlaceholder {
    return Intl.message(
      'Enter Student First name',
      name: 'studentFirstNamePlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Enter Student Last name`
  String get studentLastNamePlaceholder {
    return Intl.message(
      'Enter Student Last name',
      name: 'studentLastNamePlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Enter Date of Birth`
  String get studentDOBPlaceholder {
    return Intl.message(
      'Enter Date of Birth',
      name: 'studentDOBPlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Aadhaar No.`
  String get addharNo {
    return Intl.message('Aadhaar No.', name: 'addharNo', desc: '', args: []);
  }

  /// `Enter Aadhaar No.`
  String get addharNoPlaceHolder {
    return Intl.message(
      'Enter Aadhaar No.',
      name: 'addharNoPlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid Aadhaar No.`
  String get addharError {
    return Intl.message(
      'Please enter a valid Aadhaar No.',
      name: 'addharError',
      desc: '',
      args: [],
    );
  }

  /// `Enter Licence No.`
  String get licenceNoPlaceHolder {
    return Intl.message(
      'Enter Licence No.',
      name: 'licenceNoPlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `Enter Licence Exp. Date`
  String get licenceExpDatePlaceHolder {
    return Intl.message(
      'Enter Licence Exp. Date',
      name: 'licenceExpDatePlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `Pancard No.`
  String get panCardNo {
    return Intl.message('Pancard No.', name: 'panCardNo', desc: '', args: []);
  }

  /// `Enter Pancard No.`
  String get panCardNoPlaceHolder {
    return Intl.message(
      'Enter Pancard No.',
      name: 'panCardNoPlaceHolder',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email`
  String get emailError {
    return Intl.message(
      'Please enter a valid email',
      name: 'emailError',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid Role No.`
  String get roleError {
    return Intl.message(
      'Please enter a valid Role No.',
      name: 'roleError',
      desc: '',
      args: [],
    );
  }

  /// `Password is required`
  String get passwordRequiredError {
    return Intl.message(
      'Password is required',
      name: 'passwordRequiredError',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 6 characters`
  String get passwordError {
    return Intl.message(
      'Password must be at least 6 characters',
      name: 'passwordError',
      desc: '',
      args: [],
    );
  }

  /// `Confirm password is required`
  String get confirmRequiredError {
    return Intl.message(
      'Confirm password is required',
      name: 'confirmRequiredError',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get confirmPasswordError {
    return Intl.message(
      'Passwords do not match',
      name: 'confirmPasswordError',
      desc: '',
      args: [],
    );
  }

  /// `Name is required`
  String get nameError {
    return Intl.message(
      'Name is required',
      name: 'nameError',
      desc: '',
      args: [],
    );
  }

  /// `Last Name is required`
  String get lastNameError {
    return Intl.message(
      'Last Name is required',
      name: 'lastNameError',
      desc: '',
      args: [],
    );
  }

  /// `Address is required`
  String get addressError {
    return Intl.message(
      'Address is required',
      name: 'addressError',
      desc: '',
      args: [],
    );
  }

  /// `City is required`
  String get cityError {
    return Intl.message(
      'City is required',
      name: 'cityError',
      desc: '',
      args: [],
    );
  }

  /// `Phone is required`
  String get phoneError {
    return Intl.message(
      'Phone is required',
      name: 'phoneError',
      desc: '',
      args: [],
    );
  }

  /// `Pin Code is required`
  String get pinCodeError {
    return Intl.message(
      'Pin Code is required',
      name: 'pinCodeError',
      desc: '',
      args: [],
    );
  }

  /// `Area is required`
  String get areaError {
    return Intl.message(
      'Area is required',
      name: 'areaError',
      desc: '',
      args: [],
    );
  }

  /// `State is required`
  String get stateError {
    return Intl.message(
      'State is required',
      name: 'stateError',
      desc: '',
      args: [],
    );
  }

  /// `Country is required`
  String get countryError {
    return Intl.message(
      'Country is required',
      name: 'countryError',
      desc: '',
      args: [],
    );
  }

  /// `Gender is required`
  String get genderError {
    return Intl.message(
      'Gender is required',
      name: 'genderError',
      desc: '',
      args: [],
    );
  }

  /// `Date of Birth is required`
  String get dobError {
    return Intl.message(
      'Date of Birth is required',
      name: 'dobError',
      desc: '',
      args: [],
    );
  }

  /// `Grade is required`
  String get gradeError {
    return Intl.message(
      'Grade is required',
      name: 'gradeError',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[Locale.fromSubtags(languageCode: 'en')];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
