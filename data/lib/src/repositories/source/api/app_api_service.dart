import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:file_selector/file_selector.dart';
import '../../../../../data.dart';
import '../../model/file/bulk_upload_response.dart';

@LazySingleton()
class AppApiService with LogMixin {
  AppApiService(
    this._noneAuthAppServerApiClient,
    this._authAppServerApiClient,
    this._randomUserApiClient,
  );

  final NoneAuthAppServerApiClient _noneAuthAppServerApiClient;
  final AuthAppServerApiClient _authAppServerApiClient;
  final RandomUserApiClient _randomUserApiClient;

  Map<String, dynamic> removeNullValues(Map<String, dynamic> originalMap) {
    return Map.fromEntries(
        originalMap.entries.where((entry) => entry.value != null));
  }

  Future<DataResponse<AuthResponseData>> login(
      String emailOrPhone, String password) async {
    return _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/auth/login',
      body: {'email': emailOrPhone, 'password': password, 'remember_me': false},
      decoder: AuthResponseData.fromJson,
    );
  }

  Future<DataResponse<AuthResponseData>> loginWithEmail(
      String emailOrPhone) async {
    return _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/auth/send_otp',
      body: {"phone_number_or_email": emailOrPhone},
      decoder: AuthResponseData.fromJson,
    );
  }

  Future<DataResponse<AuthResponseData>> loginWithPhoneNumber(
      String phoneNumber) async {
    return _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/auth/send_otp',
      body: {"phone_number_or_email": phoneNumber},
      decoder: AuthResponseData.fromJson,
    );
  }

  Future<DataResponse<ServerUserData>> forgot_password(String email) async {
    return _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/auth/forgot_password',
      body: {'email': email},
      decoder: ServerUserData.fromJson,
    );
  }

  Future<DataResponse<AuthResponseData>> verificationCode(
      String phoneNumber, String otpCode) async {
    return _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/auth/verify_otp',
      body: {'phone_number_or_email': phoneNumber, 'otp': otpCode},
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: AuthResponseData.fromJson,
    );
  }

  Future<DataResponse<ServerUserData>> reset_password(String email) async {
    return _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/auth/reset_password',
      body: {'email': email},
      decoder: ServerUserData.fromJson,
    );
  }

  // TODO: impletement API integration
  // Future<DataResponse<ServerUserData>> profile(
  //     String name, String email, String phoneNumber) async {
  //   return _noneAuthAppServerApiClient.request(
  //     method: RestMethod.post,
  //     path: '/user/profile',
  //     body: {'name': name, 'email': email, 'phoneNumber': phoneNumber},
  //     decoder: ServerUserData.fromJson,
  //   );
  // }

  Future<void> logout() async {
    await _authAppServerApiClient.request(
      method: RestMethod.delete,
      path: '/auth/logout',
    );
  }

  Future<DataResponse<ServerUserData>> register({
    required String name,
    required String email,
    required String password,
    //required int gender,
  }) async {
    return _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/users/register',
      body: {
        'fullName': name,
        //'gender': gender,
        'email': email,
        'password': password,
        // 'password_confirmation': password,
      },
      decoder: ServerUserData.fromJson,
    );
  }

  Future<void> forgotPassword(String email) async {
    await _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/auth/password',
      body: {
        'email': email,
      },
    );
  }

  Future<void> resetPassword({
    required String token,
    required String email,
    required String password,
  }) async {
    await _noneAuthAppServerApiClient.request(
      method: RestMethod.post,
      path: '/v1/auth/reset-password',
      body: {
        'token': token,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  Future<DataResponse<StudentInfo>> addStudent(
      int? schoolId, StudentInfo student) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/students',
      body: student.toFilteredJson(ignoreId: true),
      queryParameters: {
        "school_id": schoolId,
      },
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: StudentInfo.fromJson,
    );
  }

  Future<DataListResponse<StudentInfo>> fetchAllStudents(
      int? schoolId, String? search, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/students',
      queryParameters: removeNullValues({
        "school_id": schoolId,
        "search": search,
        //"without_route": true,
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: StudentInfo.fromJson,
    );
  }

  Future<DataListResponse<Child>> fetchParentChild(
      List<Status> status, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/students/me/trips',
      queryParameters: removeNullValues({
        "status": status.map((e) => e.serverValue).join(','),
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Child.fromJson,
    );
  }

  Future<DataResponse> submitAbsence(int studentId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/trips/$studentId/mark_absent_students',
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      // decoder: Child.fromJson,
    );
  }

  Future<DataListResponse<Child>> fetchStudentTrips(
      int studentId, Status status, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/students/$studentId/trips',
      queryParameters: removeNullValues(
          {"status": status.serverValue, "page": page, "per_page": perPage}),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Child.fromJson,
    );
  }

  // /students/{id} delete
  // /students/{id} //put
  // /students/{id} //get
  Future<DataResponse<StudentInfo>> fetchStudent(int studentId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/students/$studentId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: StudentInfo.fromJson,
    );
  }

  Future<DataResponse<StudentInfo>> updateStudent(
      int? schoolId, StudentInfo student) async {
    return _authAppServerApiClient.request(
      method: RestMethod.put,
      path: '/students/${student.id}',
      body: student.toFilteredJson(ignoreId: false),
      // body: removeNullValues({
      //   "first_name": student.firstName,
      //   "last_name": student.lastName,
      //   "date_of_birth": student.dateOfBirth,
      //   "admission_number": student.admissionNumber,
      //   "gender": student.gender.serverValue,
      //   "latitude": student.latitude,
      //   "longitude": student.longitude,
      //   "profile_image": student.profileImage,
      //   "grade_section_id": student.gradeSection?.id,
      //   "address": student.address?.toJson(),
      //   "parents": student.parents
      //       .map((parent) => parent?.toFilteredJson(ignoreId: false))
      //       .toList(),
      // }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: StudentInfo.fromJson,
    );
  }

  Future<void> deleteStudent(int studentId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.delete,
      path: '/students/$studentId',
      successResponseMapperType: SuccessResponseMapperType.empty,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataListResponse<Grade>> fetchAllGrades(
      int? schoolId, String? scheduleId, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/grade_sections',
      queryParameters: removeNullValues({
        "school_id": schoolId,
        "schedule_id": scheduleId,
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Grade.fromJson,
    );
  }

  Future<DataResponse<PreferenceUserData>> updateProfile(
      PreferenceUserData user) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/v1/profile',
      body: user.toJson(),
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: PreferenceUserData.fromJson,
    );
  }

  Future<DataResponse<PreferenceUserData>> getUserProfile() async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/v1/profile',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: PreferenceUserData.fromJson,
    );
  }

  Future<DataListResponse<Vehicle>> fetchAllVehicles(
      int? schoolId,
      String? search,
      bool withoutRoute,
      bool withDriverAttendee,
      int page,
      int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/vehicles',
      queryParameters: removeNullValues({
        "school_id": schoolId,
        "search": search,
        "without_route": withoutRoute,
        "with_driver_attendee": withDriverAttendee,
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Vehicle.fromJson,
    );
  }

  Future<DataResponse<Vehicle>> addVehicle({
    required int? schoolId,
    required Vehicle vehicle,
    List<XFile>? documents,
    Function(int, int)? onProgress,
  }) async {
    final Map<String, dynamic> formDataMap = {};

    // Add vehicle data as JSON
    final vehicleData =
        removeNullValues(vehicle.addNewVehicle(createVehicle: true));
    vehicleData.forEach((key, value) {
      if (value is Map || value is List) {
        formDataMap[key] = jsonEncode(value);
      } else {
        formDataMap[key] = value.toString();
      }
    });

    // Add documents as list of MultipartFile
    if (documents != null && documents.isNotEmpty) {
      List<MultipartFile> documentFiles = [];
      for (XFile document in documents) {
        documentFiles.add(MultipartFile.fromBytes(
          await document.readAsBytes(),
          filename: document.name,
        ));
      }
      formDataMap['documents'] = documentFiles;
    }

    final formData = FormData.fromMap(formDataMap);

    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/vehicles',
      body: formData,
      queryParameters: schoolId != null
          ? {
              "school_id": schoolId,
            }
          : null,
      onSendProgress: onProgress,
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Vehicle.fromJson,
    );
  }

  Future<DataResponse<Vehicle>> fetchVehicle(int vehicleId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/vehicles/$vehicleId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Vehicle.fromJson,
    );
  }

  Future<DataResponse<Vehicle>> updateVehicle(Vehicle vehicle) async {
    return _authAppServerApiClient.request(
      method: RestMethod.put,
      path: '/vehicles/${vehicle.id}',
      body: removeNullValues(vehicle.addNewVehicle(createVehicle: false)),
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Vehicle.fromJson,
    );
  }

  Future<void> deleteVehicle(int vehicleId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.delete,
      path: '/vehicles/$vehicleId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataResponse> markAbsentStudentsForDay(List<int> studentIds) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/trips/mark_absent_students_for_day',
      queryParameters: {
        "student_ids": studentIds,
      },
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataResponse> endTrip(int tripId, Location endLocation) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/trips/$tripId/end',
      body: {
        "latitude": endLocation.latitude,
        "longitude": endLocation.longitude,
      },
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataResponse> startTrip(int tripId, Location startLocation) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/trips/$tripId/start',
      body: {
        "latitude": startLocation.latitude,
        "longitude": startLocation.longitude,
      },
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataListResponse<Trip>> fetchAllRides(int? schoolId, Status? status,
      int? routeId, int? vehicleId, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/trips',
      queryParameters: removeNullValues({
        "school_id": schoolId,
        "route_id": routeId,
        "vehicle_id": vehicleId,
        "status": status?.serverValue,
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Trip.fromJson,
    );
  }

  Future<DataResponse<RideDetail>> fetchRide(String rideId) async {
    logD("rideId: $rideId");
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/trips/$rideId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: RideDetail.fromJson,
    );
  }

  Future<DataResponse<RideRoutes>> fetchAllStop(String rideId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/trips/$rideId/route',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: RideRoutes.fromJson,
    );
  }

  Future<DataListResponse<Driver>> fetchAllDrivers(
      int? schoolId, String? search, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/drivers',
      queryParameters: removeNullValues({
        "school_id": schoolId,
        "search": search,
        "without_route": false,
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Driver.fromJson,
    );
  }

  Future<DataResponse<Driver>> addDriver(int? schoolId, Driver student) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/drivers',
      body: student.toFilteredJson(ignoreId: true),
      queryParameters: {
        "school_id": schoolId,
      },
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Driver.fromJson,
    );
  }

  Future<DataResponse<Driver>> fetchDriver(int driverId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/drivers/$driverId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Driver.fromJson,
    );
  }

  Future<DataResponse<Driver>> updateDriver(
      int? schoolId, Driver driver) async {
    Map<String, dynamic> request = driver.toFilteredJson(ignoreId: false);
    request.remove("vehicle");
    request.remove("routes");
    return _authAppServerApiClient.request(
      method: RestMethod.patch,
      path: '/drivers/${driver.id}',
      body: request,
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Driver.fromJson,
    );
  }

  Future<void> deleteDriver(int driverId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.delete,
      path: '/drivers/$driverId',
      successResponseMapperType: SuccessResponseMapperType.empty,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataListResponse<Trip>> fetchCurrentDriverTrips(
      List<Status>? filterStatus, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/drivers/me/trips',
      queryParameters: removeNullValues({
        "status": filterStatus?.map((e) => e.serverValue).join(','),
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Trip.fromJson,
    );
  }

  Future<DataListResponse<RideDetail>> fetchAllTripForDriver(
      int? driverId, List<Status>? filterStatus, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/drivers/$driverId/trips',
      queryParameters: removeNullValues({
        "status": filterStatus?.map((e) => e.serverValue).join(','),
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: RideDetail.fromJson,
    );
  }

  Future<DataListResponse<Routes>> fetchAllRoutes(
      int? schoolId, String? search, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/routes',
      queryParameters: removeNullValues({
        "school_id": schoolId,
        "search": search,
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Routes.fromJson,
    );
  }

  Future<DataResponse<Routes>> autoGenerateRoutes(int? schoolId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/routes/auto_generate',
      //body: student.toFilteredJson(ignoreId: true),
      queryParameters: removeNullValues({
        "school_id": schoolId,
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Routes.fromJson,
    );
  }

  Future<DataResponse<Map<String, String>>> autAssignRoutesToStudents(
      int? schoolId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/routes/auto_assign_students',
      //body: student.toFilteredJson(ignoreId: true),
      queryParameters: removeNullValues({
        "school_id": schoolId,
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataResponse<Routes>> fetchRoute(int routeId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/routes/$routeId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Routes.fromJson,
    );
  }

  Future<DataResponse<Routes>> updateRoute(int routeId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.patch,
      path: '/routes/$routeId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Routes.fromJson,
    );
  }

  Future<DataResponse<Routes>> deleteRoute(int routeId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.delete,
      path: '/routes/$routeId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataListResponse<Attendee>> fetchAllAttendees(int? schoolId,
      String? search, bool withoutVehicle, int page, int perPage) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/attendees',
      queryParameters: removeNullValues({
        "school_id": schoolId,
        "search": search,
        "without_vehicle": withoutVehicle,
        "page": page,
        "per_page": perPage
      }),
      successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Attendee.fromJson,
    );
  }

  Future<DataResponse<Attendee>> addAttendee(
      int? schoolId, Attendee attendee) async {
    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/attendees',
      body: removeNullValues(attendee.toFilteredJson(ignoreId: true)),
      queryParameters: {
        "school_id": schoolId,
      },
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Attendee.fromJson,
    );
  }

  Future<DataResponse<Attendee>> fetchAttendee(int attendeeId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/attendees/$attendeeId',
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Attendee.fromJson,
    );
  }

  Future<DataResponse<Attendee>> updateAttendee(Attendee attendee) async {
    return _authAppServerApiClient.request(
      method: RestMethod.put,
      path: '/attendees/${attendee.id}',
      body: removeNullValues(attendee.toFilteredJson(ignoreId: false)),
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: Attendee.fromJson,
    );
  }

  Future<void> deleteAttendee(int attendeeId) async {
    return _authAppServerApiClient.request(
      method: RestMethod.delete,
      path: '/attendees/$attendeeId',
      successResponseMapperType: SuccessResponseMapperType.empty,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

  Future<DataResponse<BulkUploadResponse>> bulkUpload(
      {required String method,
      int? schoolId,
      required XFile file,
      Function(int, int)? onProgress}) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        await file.readAsBytes(),
        filename: file.name,
      ),
    });

    return _authAppServerApiClient.request(
      method: RestMethod.post,
      path: '/bulk_uploads/$method',
      queryParameters: removeNullValues({
        "school_id": schoolId,
      }),
      body: formData,
      onSendProgress: onProgress,
      successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
      decoder: BulkUploadResponse.fromJson,
    );
  }

  Future<DataResponse<XFile>> downloadSampleFile({
    required String method,
    int? schoolId,
    Function(int, int)? onProgress,
  }) async {
    return _authAppServerApiClient.request(
      method: RestMethod.get,
      path: '/bulk_uploads/$method/sample',
      queryParameters: removeNullValues({
        "school_id": schoolId,
      }),
      onSendProgress: onProgress,
      successResponseMapperType: SuccessResponseMapperType.downloadFile,
      errorResponseMapperType: ErrorResponseMapperType.jsonObject,
    );
  }

//
// Future<DataResponse> sendOTP(String phoneNumber) async {
//   return _authAppServerApiClient.request(
//     method: RestMethod.post,
//     path: '/v1/sms',
//     body: {"phone_number": phoneNumber},
//     successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
//     errorResponseMapperType: ErrorResponseMapperType.jsonObject,
//     //decoder: ProfileInfoData.fromJson,
//   );
// }
//
// Future<DataResponse> verifyOTP(
//     {required String phoneNumber, required String code}) async {
//   return _authAppServerApiClient.request(
//     method: RestMethod.post,
//     path: '/v1/sms/verify',
//     body: {"phone_number": phoneNumber, "otp": code},
//     successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
//     errorResponseMapperType: ErrorResponseMapperType.jsonObject,
//     //decoder: ProfileInfoData.fromJson,
//   );
// }
//
// Future<DataListResponse<ImagingCenterData>> searchImagingCenter(
//     {String? keyword,
//     required int skip,
//     required int limit,
//     String? stateId,
//     String? zipcode}) async {
//   return _authAppServerApiClient.request(
//     method: RestMethod.get,
//     path: '/v1/imaging_centers',
//     queryParameters: {
//       'skip': skip,
//       'limit': limit,
//       'keywords': keyword,
//       'state_ids': stateId,
//       'zipcode': zipcode
//     },
//     successResponseMapperType: SuccessResponseMapperType.dataJsonArray,
//     errorResponseMapperType: ErrorResponseMapperType.jsonObject,
//     decoder: ImagingCenterData.fromJson,
//   );
// }
//
// Future<DataResponse> updatePreferredImagingCenter({
//   required centerId,
//   required bool isPreferred,
// }) async {
//   return _authAppServerApiClient.request(
//     method: RestMethod.post,
//     path: '/v1/patient/imaging_center/update_preference',
//     body: {
//       "is_preferred": isPreferred,
//       "center_id": centerId
//     },
//     successResponseMapperType: SuccessResponseMapperType.dataJsonObject,
//     errorResponseMapperType: ErrorResponseMapperType.jsonObject,
//     //decoder: ImagingCenterData.fromJson,
//   );
// }
}
