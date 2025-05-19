import 'package:data/data.dart';
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

import '../../domain.dart';

abstract class Repository {
  bool get isLoggedIn;

  bool get isFirstLaunchApp;

  bool get isFirstLogin;

  ThemeMode get themeMode;

  LanguageCode get languageCode;

  Stream<bool> get onConnectivityChanged;

  Future<String> get token;

  String get jwtToken;

  UserRole get currentUserRole;

  Future<void> loginWithEmailAndPassword(String email, String password);

  Future<void> loginWithEmailAddress(String email);

  Future<void> loginWithPhoneNumber(String phoneNumber);

  Future<void> confirmSignUp(String email, String answer);

  Future<void> forgot_password(String email);

  Future<void> verificationCode(String phoneNumber, String otpCode);

  Future<void> reset_password(String vcode);

  // Future<DataResponse<List<dynamic>>> fetchAllForms();
  //
  // Future<Map<String, dynamic>> fetchForm(String id);

  //
  Future<void> logout();
  //
  // Future<void> resetPassword({
  //   required String token,
  //   required String email,
  //   required String password,
  //   required String confirmPassword,
  // });
  //
  // Future<void> forgotPassword(String email);
  //
  // Future<String> getIdToken();

  // User currentUserInfo();

  // Future<SignUpStep> register({
  //   required String name,
  //   required String email,
  //   required String password,
  // });
  //
  // Future<void> sendEmailVerification();
  //
  // bool checkEmailAddressIsVerified();

  //Future<DataResponse> sendOtpToPhoneNumber(String phoneNumber);

  //Future<DataResponse> verifyPhoneNumberWithOTP(
  // { required String smsCode, required String number });

  User getUserPreference();

  Future<void> saveProfileData(PreferenceUserData profileData);

  Future<void> clearCurrentUserData();

  Future<bool> saveDeviceToken(String deviceToken);

  Future<bool> saveIsFirstLogin(bool isFirstLogin);

  Future<bool> saveIsFirstLaunchApp(bool isFirstLaunchApp);

  // Future<PagedList<User>> getUsers({
  //   required int page,
  //   required int? limit,
  // });

  // Future<User> updateUserProfileInfo({
  //   required User user
  // });
  User currentUserInfo();

  Future<bool> saveIdToken(String idToken);

  Future<bool> saveIsDarkMode(AppThemeType mode);

  Future<bool> saveLanguageCode(LanguageCode languageCode);

  // Future<User> getMe();

  // int putLocalUser(User user);
  //
  // Stream<List<User>> getLocalUsersStream();
  //
  // List<User> getLocalUsers();
  //
  // User? getLocalUser(int id);
  //
  // bool deleteImageUrl(int id);
  //
  // int deleteAllUsersAndImageUrls();
}
