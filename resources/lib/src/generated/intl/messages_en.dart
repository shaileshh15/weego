// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(time) => "${time} min.";

  static String m1(stopName) => "You have arrived at ${stopName}";

  static String m2(phoneNumber) => "Calling ${phoneNumber}...";

  static String m3(picked, total) => "Complete Stop (${picked}/${total})";

  static String m4(message) => "Error: ${message}";

  static String m5(error) => "Failed to get navigation route: ${error}";

  static String m6(error) => "Failed to start navigation: ${error}";

  static String m7(fieldName) => "${fieldName} is required";

  static String m8(progress) => "Journey Progress: ${progress}%";

  static String m9(phoneNumber) => "Parent: ${phoneNumber}";

  static String m10(name) => "Name: ${name}";

  static String m11(id) => "Route ID ${id}";

  static String m12(number) => "Stop ${number}";

  static String m13(grade) => "Class: ${grade}";

  static String m14(grade) => "Grade: ${grade}";

  static String m15(rollNumber) => "Roll: ${rollNumber}";

  static String m16(count) => "Students: ${count}";

  static String m17(count) => "${count} Trips";

  static String m18(errorCode) => "UnknownException (${errorCode})";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "_comment_debug": MessageLookupByLibrary.simpleMessage("Debug & Testing"),
    "_comment_file_upload": MessageLookupByLibrary.simpleMessage("File Upload"),
    "_comment_form_validation": MessageLookupByLibrary.simpleMessage(
      "Form Validation",
    ),
    "_comment_gender_selection": MessageLookupByLibrary.simpleMessage(
      "Gender Selection",
    ),
    "_comment_location_errors": MessageLookupByLibrary.simpleMessage(
      "Location & Navigation Errors",
    ),
    "_comment_navigation": MessageLookupByLibrary.simpleMessage(
      "Navigation & Trip Management",
    ),
    "_comment_profile": MessageLookupByLibrary.simpleMessage(
      "Profile & Student Info",
    ),
    "_comment_progress": MessageLookupByLibrary.simpleMessage(
      "Progress & Navigation",
    ),
    "_comment_route_management": MessageLookupByLibrary.simpleMessage(
      "Route Management",
    ),
    "_comment_search_inputs": MessageLookupByLibrary.simpleMessage(
      "Search & Input Fields",
    ),
    "_comment_student_management": MessageLookupByLibrary.simpleMessage(
      "Student Management",
    ),
    "_comment_table_headers": MessageLookupByLibrary.simpleMessage(
      "Data Table Headers & Actions",
    ),
    "_comment_trip_details": MessageLookupByLibrary.simpleMessage(
      "Trip Details",
    ),
    "_comment_ui_labels": MessageLookupByLibrary.simpleMessage(
      "Common UI Labels",
    ),
    "aadharCard": MessageLookupByLibrary.simpleMessage("Aadhar Card"),
    "absenceSubmittedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Absence notification submitted successfully",
    ),
    "actions": MessageLookupByLibrary.simpleMessage("Actions"),
    "addAttendee": MessageLookupByLibrary.simpleMessage("+ Add Attendee"),
    "addDriver": MessageLookupByLibrary.simpleMessage("Add Driver"),
    "addGrade": MessageLookupByLibrary.simpleMessage("+ Add Grade"),
    "addRoute": MessageLookupByLibrary.simpleMessage("Add Route"),
    "addVehicle": MessageLookupByLibrary.simpleMessage("+ Add Vehicle"),
    "add_route": MessageLookupByLibrary.simpleMessage("Add Route"),
    "add_student": MessageLookupByLibrary.simpleMessage("Add Student"),
    "addharError": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid Aadhaar No.",
    ),
    "addharNo": MessageLookupByLibrary.simpleMessage("Aadhaar No."),
    "addharNoPlaceHolder": MessageLookupByLibrary.simpleMessage(
      "Enter Aadhaar No.",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressError": MessageLookupByLibrary.simpleMessage("Address is required"),
    "addressPlaceHolder": MessageLookupByLibrary.simpleMessage("Enter Address"),
    "address_line1": MessageLookupByLibrary.simpleMessage("Address Line 1"),
    "address_line2": MessageLookupByLibrary.simpleMessage("Address Line 2"),
    "admin_app_name": MessageLookupByLibrary.simpleMessage("Admin"),
    "area": MessageLookupByLibrary.simpleMessage("Area"),
    "areaError": MessageLookupByLibrary.simpleMessage("Area is required"),
    "arrivalTime": m0,
    "arriveToYou": MessageLookupByLibrary.simpleMessage("Arrive to you"),
    "arrivedAtStop": MessageLookupByLibrary.simpleMessage("Arrived at Stop"),
    "arrivedAtStopMessage": m1,
    "assignRoute": MessageLookupByLibrary.simpleMessage("Assign Route"),
    "assign_bus": MessageLookupByLibrary.simpleMessage("Assign Bus"),
    "attendee": MessageLookupByLibrary.simpleMessage("Attendee"),
    "badCertificateException": MessageLookupByLibrary.simpleMessage(
      "badCertificateException",
    ),
    "browseDataFile": MessageLookupByLibrary.simpleMessage("Browse Data File"),
    "browseDocuments": MessageLookupByLibrary.simpleMessage("Browse Documents"),
    "bulkImport": MessageLookupByLibrary.simpleMessage("Bulk Import"),
    "busId": MessageLookupByLibrary.simpleMessage("Bus ID"),
    "buses": MessageLookupByLibrary.simpleMessage("Buses"),
    "calculatingNewRoute": MessageLookupByLibrary.simpleMessage(
      "Calculating new route...",
    ),
    "calendar": MessageLookupByLibrary.simpleMessage("Calendar"),
    "calendarTab": MessageLookupByLibrary.simpleMessage("Calendar Tab"),
    "calling": m2,
    "canNotConnectToHost": MessageLookupByLibrary.simpleMessage(
      "Can not connect to this host",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancellationException": MessageLookupByLibrary.simpleMessage(
      "cancellationException",
    ),
    "chat": MessageLookupByLibrary.simpleMessage("Chat"),
    "city": MessageLookupByLibrary.simpleMessage("City"),
    "cityError": MessageLookupByLibrary.simpleMessage("City is required"),
    "cityPlaceHolder": MessageLookupByLibrary.simpleMessage("Enter City"),
    "completeStop": m3,
    "configuration": MessageLookupByLibrary.simpleMessage("Configuration"),
    "confirmPasswordError": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "confirmRequiredError": MessageLookupByLibrary.simpleMessage(
      "Confirm password is required",
    ),
    "contact_support": MessageLookupByLibrary.simpleMessage("Contact Support"),
    "country": MessageLookupByLibrary.simpleMessage("Country"),
    "countryError": MessageLookupByLibrary.simpleMessage("Country is required"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "dob": MessageLookupByLibrary.simpleMessage("Date of Birth"),
    "dobError": MessageLookupByLibrary.simpleMessage(
      "Date of Birth is required",
    ),
    "dobLabel": MessageLookupByLibrary.simpleMessage("Date of Birth"),
    "dragDropDataFile": MessageLookupByLibrary.simpleMessage(
      "📁 Drag and drop your data file here",
    ),
    "dragDropDocuments": MessageLookupByLibrary.simpleMessage(
      "📁 Drag and drop documents here",
    ),
    "driver": MessageLookupByLibrary.simpleMessage("Driver"),
    "driverId": MessageLookupByLibrary.simpleMessage("Driver ID"),
    "driverName": MessageLookupByLibrary.simpleMessage("Driver Name"),
    "driver_app_name": MessageLookupByLibrary.simpleMessage("Driver"),
    "drivers": MessageLookupByLibrary.simpleMessage("Drivers"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emailError": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email address"),
    "emailPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Enter Email address",
    ),
    "emailRequired": MessageLookupByLibrary.simpleMessage("Email is required"),
    "emergencyStop": MessageLookupByLibrary.simpleMessage("Emergency Stop"),
    "emergencyStopMessage": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to perform an emergency stop? This will immediately end the trip and notify dispatch.",
    ),
    "emptyEmail": MessageLookupByLibrary.simpleMessage("emptyEmail"),
    "enableLocationPermissions": MessageLookupByLibrary.simpleMessage(
      "Please enable location permissions in your device settings",
    ),
    "endTrip": MessageLookupByLibrary.simpleMessage("End Trip?"),
    "endTripMessage": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to end this trip? This will stop navigation and close the WebSocket connection.",
    ),
    "enterAddress": MessageLookupByLibrary.simpleMessage("Enter address"),
    "enterPhoneNumber": MessageLookupByLibrary.simpleMessage(
      "Enter your phone number",
    ),
    "enterValid6DigitPincode": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid 6-digit pincode",
    ),
    "enterValidEmail": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email address",
    ),
    "errBus": MessageLookupByLibrary.simpleMessage("Please select bus."),
    "errDriver": MessageLookupByLibrary.simpleMessage("Please select driver."),
    "errRoute": MessageLookupByLibrary.simpleMessage("Please select route."),
    "errRouteId": MessageLookupByLibrary.simpleMessage(
      "Please enter route ID.",
    ),
    "errRouteName": MessageLookupByLibrary.simpleMessage(
      "Please add route name.",
    ),
    "errStop": MessageLookupByLibrary.simpleMessage("Please select stops."),
    "errTravelTime": MessageLookupByLibrary.simpleMessage(
      "Please add travel time.",
    ),
    "error": m4,
    "failedToGetNavigationRoute": m5,
    "failedToStartNavigation": m6,
    "father": MessageLookupByLibrary.simpleMessage("Father"),
    "fieldRequired": m7,
    "fileUpload": MessageLookupByLibrary.simpleMessage("File Upload"),
    "firstName": MessageLookupByLibrary.simpleMessage("First Name"),
    "forgot_password": MessageLookupByLibrary.simpleMessage(
      "Forgot your password?",
    ),
    "fromStop": MessageLookupByLibrary.simpleMessage("From Stop"),
    "gender": MessageLookupByLibrary.simpleMessage("Gender"),
    "genderError": MessageLookupByLibrary.simpleMessage("Gender is required"),
    "genericError": MessageLookupByLibrary.simpleMessage(
      "Something went wrong please try again after sometime.",
    ),
    "googleMapsTest": MessageLookupByLibrary.simpleMessage("Google Maps Test"),
    "grade": MessageLookupByLibrary.simpleMessage("Grade"),
    "gradeError": MessageLookupByLibrary.simpleMessage("Grade is required"),
    "guardian": MessageLookupByLibrary.simpleMessage("Guardian"),
    "hintPassword": MessageLookupByLibrary.simpleMessage("Password"),
    "hintUserName": MessageLookupByLibrary.simpleMessage("Username"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "id": MessageLookupByLibrary.simpleMessage("ID"),
    "invalidDateTime": MessageLookupByLibrary.simpleMessage("invalidDateTime"),
    "invalidEmail": MessageLookupByLibrary.simpleMessage("invalidEmail"),
    "invalidPassword": MessageLookupByLibrary.simpleMessage("invalidPassword"),
    "invalidPhoneNumber": MessageLookupByLibrary.simpleMessage(
      "invalidPhoneNumber",
    ),
    "invalidUserName": MessageLookupByLibrary.simpleMessage("invalidUserName"),
    "journeyProgress": m8,
    "lastName": MessageLookupByLibrary.simpleMessage("Last Name"),
    "lastNameError": MessageLookupByLibrary.simpleMessage(
      "Last Name is required",
    ),
    "latitude": MessageLookupByLibrary.simpleMessage("Latitude"),
    "licenceExpDate": MessageLookupByLibrary.simpleMessage("Licence Exp. Date"),
    "licenceExpDatePlaceHolder": MessageLookupByLibrary.simpleMessage(
      "Enter Licence Exp. Date",
    ),
    "licenceNo": MessageLookupByLibrary.simpleMessage("Licence No"),
    "licenceNoPlaceHolder": MessageLookupByLibrary.simpleMessage(
      "Enter Licence No.",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Loading..."),
    "locationPermissionsDenied": MessageLookupByLibrary.simpleMessage(
      "Location permissions are denied. Please grant location permission and try again.",
    ),
    "locationPermissionsPermanentlyDenied": MessageLookupByLibrary.simpleMessage(
      "Location permissions are permanently denied. Please enable location permission in settings.",
    ),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "Location services are disabled. Please enable location services and try again.",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Login to Continue"),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "longitude": MessageLookupByLibrary.simpleMessage("Longitude"),
    "manageRoute": MessageLookupByLibrary.simpleMessage("Manage Route"),
    "mapUnavailable": MessageLookupByLibrary.simpleMessage(
      "Map unavailable - invalid coordinates",
    ),
    "map_instructions": MessageLookupByLibrary.simpleMessage(
      "Map to select Stops - and route planning using google maps",
    ),
    "mother": MessageLookupByLibrary.simpleMessage("Mother"),
    "moveToLondon": MessageLookupByLibrary.simpleMessage("Move to London"),
    "moveToNYC": MessageLookupByLibrary.simpleMessage("Move to NYC"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameError": MessageLookupByLibrary.simpleMessage("Name is required"),
    "nextButtonLabel": MessageLookupByLibrary.simpleMessage("Next"),
    "noDataAvailable": MessageLookupByLibrary.simpleMessage(
      "No data available",
    ),
    "noDriverDataAvailable": MessageLookupByLibrary.simpleMessage(
      "No driver data available",
    ),
    "noFilesSelected": MessageLookupByLibrary.simpleMessage(
      "No files selected for upload",
    ),
    "noInternetException": MessageLookupByLibrary.simpleMessage(
      "noInternetException",
    ),
    "noOfStops": MessageLookupByLibrary.simpleMessage("No. of stops"),
    "noStudentsAtStop": MessageLookupByLibrary.simpleMessage(
      "No students at this stop",
    ),
    "or": MessageLookupByLibrary.simpleMessage("or"),
    "panCard": MessageLookupByLibrary.simpleMessage("Pan Card"),
    "panCardNo": MessageLookupByLibrary.simpleMessage("Pancard No."),
    "panCardNoPlaceHolder": MessageLookupByLibrary.simpleMessage(
      "Enter Pancard No.",
    ),
    "parentPhone": m9,
    "parent_app_name": MessageLookupByLibrary.simpleMessage("Parent"),
    "parent_mobile_no": MessageLookupByLibrary.simpleMessage("Parent Mobile"),
    "parent_name": MessageLookupByLibrary.simpleMessage("Parent Name"),
    "parseException": MessageLookupByLibrary.simpleMessage("parseException"),
    "password": MessageLookupByLibrary.simpleMessage("Password*"),
    "passwordError": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 6 characters",
    ),
    "passwordRequiredError": MessageLookupByLibrary.simpleMessage(
      "Password is required",
    ),
    "passwordsAreNotMatch": MessageLookupByLibrary.simpleMessage(
      "passwordsAreNotMatch",
    ),
    "phoneError": MessageLookupByLibrary.simpleMessage("Phone is required"),
    "phoneLabel": MessageLookupByLibrary.simpleMessage("Phone number"),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("Phone Number"),
    "phoneNumberMinDigits": MessageLookupByLibrary.simpleMessage(
      "Phone number must be at least 10 digits",
    ),
    "phoneNumberRequired": MessageLookupByLibrary.simpleMessage(
      "Phone number is required",
    ),
    "pinCode": MessageLookupByLibrary.simpleMessage("Pin Code"),
    "pinCodeError": MessageLookupByLibrary.simpleMessage(
      "Pin Code is required",
    ),
    "pinCodePlaceHolder": MessageLookupByLibrary.simpleMessage(
      "Enter Pin Code",
    ),
    "pincodeRequired": MessageLookupByLibrary.simpleMessage(
      "Pincode is required",
    ),
    "placeName": m10,
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "progress": MessageLookupByLibrary.simpleMessage("Progress"),
    "qa": MessageLookupByLibrary.simpleMessage("Q&A"),
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "relationship": MessageLookupByLibrary.simpleMessage("Relationship"),
    "reports": MessageLookupByLibrary.simpleMessage("Reports"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rides": MessageLookupByLibrary.simpleMessage("Rides"),
    "ridesTab": MessageLookupByLibrary.simpleMessage("Rides Tab"),
    "roleError": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid Role No.",
    ),
    "rollNo": MessageLookupByLibrary.simpleMessage("Admission No."),
    "rollNoPlaceHolder": MessageLookupByLibrary.simpleMessage(
      "Enter Admission No.",
    ),
    "route": MessageLookupByLibrary.simpleMessage("Route"),
    "routeDetails": MessageLookupByLibrary.simpleMessage("Route Details"),
    "routeId": MessageLookupByLibrary.simpleMessage("Route ID"),
    "routeIdLabel": m11,
    "routeName": MessageLookupByLibrary.simpleMessage("Route Name"),
    "route_id": MessageLookupByLibrary.simpleMessage("Route ID"),
    "routes": MessageLookupByLibrary.simpleMessage("Routes"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "school": MessageLookupByLibrary.simpleMessage("School"),
    "searchAnything": MessageLookupByLibrary.simpleMessage("Search anything"),
    "searchForItems": MessageLookupByLibrary.simpleMessage(
      "Search for items...",
    ),
    "searchForPlace": MessageLookupByLibrary.simpleMessage(
      "Search for a place...",
    ),
    "search_add_route": MessageLookupByLibrary.simpleMessage(
      "Search/Add route",
    ),
    "seatCapacity": MessageLookupByLibrary.simpleMessage("Seat Capacity"),
    "seatingCapacity": MessageLookupByLibrary.simpleMessage("Seating Capacity"),
    "select": MessageLookupByLibrary.simpleMessage("Select"),
    "selectBus": MessageLookupByLibrary.simpleMessage("Select Driver to Track"),
    "selectYourGender": MessageLookupByLibrary.simpleMessage(
      "Select Your Gender",
    ),
    "select_route": MessageLookupByLibrary.simpleMessage("Select Route"),
    "signInButtonLoadingLabel": MessageLookupByLibrary.simpleMessage(
      "Signing in...",
    ),
    "signInButtonLoadingLabelOtp": MessageLookupByLibrary.simpleMessage(
      "Sending OTP...",
    ),
    "sign_in": MessageLookupByLibrary.simpleMessage("Sign in"),
    "state": MessageLookupByLibrary.simpleMessage("State"),
    "stateError": MessageLookupByLibrary.simpleMessage("State is required"),
    "stopCompletedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Stop completed successfully!",
    ),
    "stopNumber": m12,
    "stop_name": MessageLookupByLibrary.simpleMessage("Stop Name"),
    "stops": MessageLookupByLibrary.simpleMessage("Stops"),
    "studentClass": m13,
    "studentDOBPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Enter Date of Birth",
    ),
    "studentFirstNameLabel": MessageLookupByLibrary.simpleMessage(
      "Student First name",
    ),
    "studentFirstNamePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Enter Student First name",
    ),
    "studentGrade": m14,
    "studentLastNameLabel": MessageLookupByLibrary.simpleMessage(
      "Student Last name",
    ),
    "studentLastNamePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Enter Student Last name",
    ),
    "studentName": MessageLookupByLibrary.simpleMessage("Student Name"),
    "studentProfile": MessageLookupByLibrary.simpleMessage("Profile"),
    "studentRoll": m15,
    "studentRollNoLabel": MessageLookupByLibrary.simpleMessage("Admission No."),
    "student_id": MessageLookupByLibrary.simpleMessage("Student ID"),
    "student_name": MessageLookupByLibrary.simpleMessage("Student Name"),
    "students": MessageLookupByLibrary.simpleMessage("Students"),
    "studentsCount": m16,
    "studentsTab": MessageLookupByLibrary.simpleMessage("Students Tab"),
    "support": MessageLookupByLibrary.simpleMessage("Support"),
    "supportSection": MessageLookupByLibrary.simpleMessage("Support"),
    "tagged_route_no": MessageLookupByLibrary.simpleMessage("Tagged Route No"),
    "testMapFeatures": MessageLookupByLibrary.simpleMessage(
      "Test Map Features",
    ),
    "timeoutException": MessageLookupByLibrary.simpleMessage(
      "timeoutException",
    ),
    "tokenExpired": MessageLookupByLibrary.simpleMessage("tokenExpired"),
    "totalTripsCompleted": MessageLookupByLibrary.simpleMessage(
      "Total trips completed",
    ),
    "travelTime": MessageLookupByLibrary.simpleMessage("Travel time"),
    "travel_time": MessageLookupByLibrary.simpleMessage("Travel Time"),
    "tripsCount": m17,
    "unaccountedStudents": MessageLookupByLibrary.simpleMessage(
      "Unaccounted Students",
    ),
    "unaccountedStudentsMessage": MessageLookupByLibrary.simpleMessage(
      "The following students have not been marked as present:",
    ),
    "unknownException": m18,
    "uploadDocuments": MessageLookupByLibrary.simpleMessage("Upload Documents"),
    "uploadDriverData": MessageLookupByLibrary.simpleMessage(
      "Upload Driver Data",
    ),
    "uploadRouteData": MessageLookupByLibrary.simpleMessage(
      "Upload Route Data",
    ),
    "uploadVehiclesData": MessageLookupByLibrary.simpleMessage(
      "Upload Vehicles Data",
    ),
    "upload_students_data": MessageLookupByLibrary.simpleMessage(
      "Upload Students Data",
    ),
    "vehicle": MessageLookupByLibrary.simpleMessage("Vehicle"),
    "vehicleDescription": MessageLookupByLibrary.simpleMessage(
      "Vehicle Description",
    ),
    "vehicleNo": MessageLookupByLibrary.simpleMessage("Vehicle No."),
    "vehicleTracking": MessageLookupByLibrary.simpleMessage("VehicleTracking"),
    "vehicleType": MessageLookupByLibrary.simpleMessage("Vehicle Type"),
    "vehicleTypes": MessageLookupByLibrary.simpleMessage("Vehicle Types"),
  };
}
