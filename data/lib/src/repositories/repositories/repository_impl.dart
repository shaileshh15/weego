import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../data.dart';
import '../mapper/preference_user_data_mapper.dart';

@LazySingleton(as: Repository)
class RepositoryImpl with LogMixin implements Repository {
  RepositoryImpl(
    this._appApiService,
    this._appPreferences,
    // this._firebaseService,
    // this._profileDataMapper,
    this._preferenceUserDataMapper,
    // this._userDataMapper,
    this._languageCodeDataMapper,
  );

  final AppApiService _appApiService;
  final AppPreferences _appPreferences;

  //final FirebaseService _firebaseService;
  final PreferenceUserDataMapper _preferenceUserDataMapper;

  //final UserDataMapper _userDataMapper;

  // final ProfileInfoDataMapper _profileDataMapper;
  final LanguageCodeDataMapper _languageCodeDataMapper;

  //final GenderDataMapper _genderDataMapper;
  //final LocalUserDataMapper _localUserDataMapper;

  @override
  bool get isLoggedIn => _appPreferences.isLoggedIn;

  @override
  bool get isFirstLogin => _appPreferences.isFirstLogin;

  @override
  bool get isFirstLaunchApp => _appPreferences.isFirstLaunchApp;

  @override
  Future<String> get token => _appPreferences.accessToken;

  @override
  String get jwtToken => _appPreferences.token;

  @override
  UserRole get currentUserRole {
    logD("Role is ${_appPreferences.currentUserRole}");
    return _appPreferences.currentUserRole;
  }

  @override
  Stream<bool> get onConnectivityChanged => Connectivity()
      .onConnectivityChanged
      .map((event) => event != ConnectivityResult.none);

  @override
  ThemeMode get themeMode => _appPreferences.themeMode;

  @override
  LanguageCode get languageCode =>
      _languageCodeDataMapper.mapToEntity(_appPreferences.languageCode);

  @override
  Future<bool> saveIsFirstLogin(bool isFirstLogin) {
    return _appPreferences.saveIsFirstLogin(isFirstLogin);
  }

  @override
  Future<bool> saveIsFirstLaunchApp(bool isFirstLaunchApp) {
    return _appPreferences.saveIsFirsLaunchApp(isFirstLaunchApp);
  }

  @override
  Future<void> confirmSignUp(String email, String answer) async {
    //  await Amplify.Auth.confirmSignUp(
    //   username: email, confirmationCode: answer,
    // );
  }

  @override
  Future<void> forgot_password(String email) async {
    logD("Start Forgot Password API");
    // final response = await _appApiService.forgotPassword(email);
    // logD("Response received ${{}}");
    // if (response.data != null) {
    //   await _saveTokenAndUser(response.data!);
    // }
    // logD("isLoggedIn $isLoggedIn");
  }

  @override
  Future<void> verificationCode(String phoneNumber, String otpCode) async {
     final output = await _appApiService.verificationCode(phoneNumber, otpCode);
     if (output.data != null) {
       await _saveUserRole(output.data?.role);
     }
  }

  @override
  Future<void> reset_password(String email) async {
    logD("Start Reset Password API");
  }

  @override
  Future<void> saveProfileData(PreferenceUserData profileData) async {
    DataResponse<PreferenceUserData> response;
    try {
      response = await _appApiService.updateProfile(profileData);
      print('API response: $response');
    } catch (e) {
      response = await Future(() => DataResponse<PreferenceUserData>());
      print('API error: $e');
    }

    // TODO: Based on the above API response, update the user data in the storage and UI accordingly
    _appPreferences.saveCurrentUser(profileData).then((value) {
      print('User saved: $value');
    });

    // bool isSaved = false;
    // return isSaved;
  }

  //
  // @override
  // Future<String> getIdToken() {
  //   return _firebaseService.getUserIdToken();
  // }

  @override
  Future<void> logout() async {
    await _appApiService.logout();
    await _appPreferences.clearCurrentUserData();
  }

  //
  // @override
  // Future<void> resetPassword({
  //   required String token,
  //   required String email,
  //   required String password,
  //   required String confirmPassword,
  // }) =>
  //     _appApiService.resetPassword(
  //       token: token,
  //       email: email,
  //       password: password,
  //     );

  // @override
  // Future<void> forgotPassword(String email) =>
  // //     _appApiService.forgotPassword(email);
  //
  // @override
  // Future<SignUpStep> register({
  //   required String name,
  //   required String email,
  //   required String password,
  // }) async {
  //   final result = await Amplify.Auth.signUp(
  //     username: email,
  //     password: password,
  //   );
  //   switch (result.nextStep.signUpStep) {
  //     case AuthSignUpStep.confirmSignUp:
  //       return SignUpStep.confirmSignUp;
  //     case AuthSignUpStep.done:
  //       return SignUpStep.done;
  //   }
  // }

  // @override
  // Future<void> sendEmailVerification() async {
  //   await _firebaseService.sendEmailVerification();
  // }
  //
  // @override
  // bool checkEmailAddressIsVerified() {
  //   return _firebaseService.checkEmailAddressIsVerified();
  // }

  // Future<firebase.UserCredential?> reAuthenticateUser(firebase.AuthCredential authCredential) async {
  //    final userCredential = await _firebaseService.reAuthenticateUser(authCredential);
  //    await _saveTokenAndUser(userCredential);
  //    return userCredential;
  // }
  // @override
  // Future<DataResponse> sendOtpToPhoneNumber(String phoneNumber) async {
  //   return await _appApiService.sendOTP(phoneNumber); //_firebaseService.sendOtpToPhoneNumber(phoneNumber);
  // }
  //
  // @override
  // Future<DataResponse> verifyPhoneNumberWithOTP({required String smsCode, required String number}) async {
  //   return await _appApiService.verifyOTP(phoneNumber: number, code: smsCode);
  // }
  //
  // @override
  // User getUserPreference() =>
  //     _preferenceUserDataMapper.mapToEntity(_appPreferences.currentUser);
  //
  // @override
  // Future<DataResponse<List<dynamic>>> fetchAllForms() {
  //   print('......repo impl .....');
  //   return _appApiService.fetchAllForms();
  // }
  //
  // @override
  // Future<Map<String, dynamic>> fetchForm(String id) async {
  //   var response = await _appApiService.fetchForm(id);
  //   return await Future(() => response.FormContent ?? {});
  // }

  @override
  User getUserPreference() {
    DataResponse<PreferenceUserData> response;
    try {
      _appApiService.getUserProfile().then((value) {
        print('API response: $value');
      });
    } catch (e) {
      print('API error: $e');
    }

    // TODO: Based on the above API response, update the user data in the storage and UI accordingly
    // Temp user data for testing purpose
    PreferenceUserData profileData = const PreferenceUserData(
      uid: '1',
      displayName: 'Fname Lname',
      email: 'myemail@example.com',
      phoneNumber: '+1234567890',
      photoUrl: '',
    );

    _appPreferences.saveCurrentUser(profileData).then((value) {
      print('User updated: $value');
    });

    return _preferenceUserDataMapper.mapToEntity(profileData);
  }

  @override
  Future<void> clearCurrentUserData() async {
    //_firebaseService.signOut();
    _appPreferences.clearCurrentUserData();
  }

  @override
  Future<bool> saveDeviceToken(String deviceToken) =>
      _appPreferences.saveDeviceToken(deviceToken);

  // @override
  // Future<PagedList<User>> getUsers({
  //   required int page,
  //   required int? limit,
  // }) async {
  //   final response = await _appApiService.getUsers(page: page, limit: limit);
  //
  //   return PagedList(data: _userDataMapper.mapToListEntity(response.results));
  // }

  // @override
  // Future<User> updateUserProfileInfo({
  //   required User user
  // }) async {
  //   _firebaseService.updateUserInfo(user);
  //   final response = await _appApiService.updateProfile(_profileDataMapper.mapToData(user));
  //   return _profileDataMapper.mapToEntity(response.data);
  // }

  @override
  Future<bool> saveLanguageCode(LanguageCode languageCode) {
    return _appPreferences
        .saveLanguageCode(_languageCodeDataMapper.mapToData(languageCode));
  }

  @override
  Future<bool> saveIsDarkMode(AppThemeType mode) =>
      _appPreferences.saveIsDarkMode(mode);

  // @override
  // Future<User> getMe() async {
  //   final response = await _firebaseService.getMe();
  //
  //   return _userDataMapper.mapToEntity(response);
  // }

  // @override
  // int deleteAllUsersAndImageUrls() {
  //   return _appDatabase.deleteAllUsersAndImageUrls();
  // }
  //
  // @override
  // bool deleteImageUrl(int id) {
  //   return _appDatabase.deleteImageUrl(id);
  // }
  //
  // @override
  // User? getLocalUser(int id) {
  //   return _localUserDataMapper.mapToEntity(_appDatabase.getUser(id));
  // }
  //
  // @override
  // List<User> getLocalUsers() {
  //   return _localUserDataMapper.mapToListEntity(_appDatabase.getUsers());
  // }
  //
  // @override
  // Stream<List<User>> getLocalUsersStream() {
  //   return _appDatabase
  //       .getUsersStream()
  //       .map((event) => _localUserDataMapper.mapToListEntity(event));
  // }
  //
  // @override
  // int putLocalUser(User user) {
  //   final userData = _localUserDataMapper.mapToData(user);
  //
  //   return _appDatabase.putUser(userData);
  // }
  //

  Future<void> extractUserSession() async {
    // final cognitoPlugin = Amplify.Auth.getPlugin(AmplifyAuthCognito.pluginKey);
    // final result = await cognitoPlugin.fetchAuthSession();
    // final authResult = result.userPoolTokensResult;
    // // final user = await Amplify.Auth.fetchUserAttributes();
    // await _saveTokenAndUser(authResult.value.idToken.raw);
    // final ServerUserData userModel = AuthResponseData.fromJson(user);
    // await _appPreferences.saveCurrentUser(userModel);
    // return await _appPreferences
    //     .saveAccessToken(authResult.value.idToken.raw);
  }

  Future<void> _saveTokenAndUser(String idToken, UserRole? role) async {
    Future.wait([
      if (idToken.isNotEmpty) _appPreferences.saveAccessToken(idToken),
    ]);
  }

  @override
  Future<bool> saveIdToken(String idToken) {
    return _appPreferences.saveAccessToken(idToken);
  }

  @override
  Future<void> loginWithEmailAndPassword(String email, String password) async {
    final output = await _appApiService.login(email, password);
    if (output.data != null) {
      await _saveUserRole(output.data?.role);
    }
  }

  @override
  Future<void> loginWithEmailAddress(String email) async {
    final output = await _appApiService.loginWithEmail(email);
    if (output.data != null) {
      await _saveUserRole(output.data?.role);
    }
  }

  @override
  Future<void> loginWithPhoneNumber(String phoneNumber) async {
    final output = await _appApiService.loginWithPhoneNumber(phoneNumber);
    if (output.data != null) {
      await _saveUserRole(output.data?.role);
    }
  }

  Future<void> _saveUserRole(UserRole? role) async {
    logD("Role is $role");
    Future.wait([
      if (role != null) _appPreferences.saveCurrentUserRole(role),
    ]);
  }
//
// @override
// User currentUserInfo() {
//   return _userDataMapper.mapToEntity(_firebaseService.getMe());
// }
}
