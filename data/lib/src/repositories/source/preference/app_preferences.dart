import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data.dart';

@lazySingleton
class AppPreferences with LogMixin {
  AppPreferences(this._sharedPreference)
      : _encryptedSharedPreferences =
            EncryptedSharedPreferences(prefs: _sharedPreference);

  final SharedPreferences _sharedPreference;
  final EncryptedSharedPreferences _encryptedSharedPreferences;

  ThemeMode get themeMode {
    final themeValue =
        _sharedPreference.getString(SharedPreferenceKeys.themMode) ??
            ThemeMode.system.name;
    switch (themeValue) {
      case "system":
        return ThemeMode.light;
      case "light":
        return ThemeMode.light;
      case "dark":
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String get deviceToken {
    return _sharedPreference.getString(SharedPreferenceKeys.deviceToken) ?? '';
  }

  String get languageCode =>
      _sharedPreference.getString(SharedPreferenceKeys.languageCode) ?? '';

  bool get isFirstLogin =>
      _sharedPreference.getBool(SharedPreferenceKeys.isFirstLogin) ?? true;

  bool get isFirstLaunchApp =>
      _sharedPreference.getBool(SharedPreferenceKeys.isFirstLaunchApp) ?? true;

  Future<String> get accessToken {
    return _encryptedSharedPreferences
        .getString(SharedPreferenceKeys.accessToken);
  }

  String get token =>
      _sharedPreference.getString(SharedPreferenceKeys.jwtToken) ?? '';

  Future<String> get refreshToken {
    return _encryptedSharedPreferences
        .getString(SharedPreferenceKeys.refreshToken);
  }

  bool get isLoggedIn {
    final token =
        _sharedPreference.getString(SharedPreferenceKeys.accessToken) ?? '';
    return token.isNotEmpty;
  }

  AuthResponseData? get currentUser {
    final user = _sharedPreference.getString(SharedPreferenceKeys.currentUser);
    if (user == null) {
      return null;
    }

    return AuthResponseData.fromJson(json.decode(user));
  }

  Future<bool> saveLanguageCode(String languageCode) {
    return _sharedPreference.setString(
        SharedPreferenceKeys.languageCode, languageCode);
  }

  Future<bool> saveIsFirstLogin(bool isFirstLogin) {
    return _sharedPreference.setBool(
        SharedPreferenceKeys.isFirstLogin, isFirstLogin);
  }

  Future<bool> saveIsFirsLaunchApp(bool isFirstLaunchApp) {
    return _sharedPreference.setBool(
        SharedPreferenceKeys.isFirstLaunchApp, isFirstLaunchApp);
  }

  Future<bool> saveAccessToken(String token) async {
    _sharedPreference.setString(SharedPreferenceKeys.jwtToken, token);
    final success = await _encryptedSharedPreferences.setString(
      SharedPreferenceKeys.accessToken,
      token,
    );

    return success;
  }

  Future<bool> saveRefreshToken(String token) async {
    final success = await _encryptedSharedPreferences.setString(
      SharedPreferenceKeys.refreshToken,
      token,
    );

    return success;
  }

  Future<bool> saveCurrentUser({required AuthResponseData userData}) {
    return _sharedPreference.setString(
      SharedPreferenceKeys.currentUser,
      json.encode(userData),
    );
  }

  Future<bool> saveCurrentUserRole(UserRole userRole) {
    return _sharedPreference.setString(
      SharedPreferenceKeys.currentUserRole,
      userRole.name,
    );
  }

  UserRole get currentUserRole => UserRole.values.firstWhere((element) =>
      element.name ==
      _sharedPreference.getString(SharedPreferenceKeys.currentUserRole));

  Future<bool> saveIsDarkMode(AppThemeType mode) {
    return _sharedPreference.setString(
        SharedPreferenceKeys.themMode, mode.name);
  }

  Future<bool> saveDeviceToken(String token) {
    return _sharedPreference.setString(SharedPreferenceKeys.deviceToken, token);
  }

  Future<void> clearCurrentUserData() async {
    await Future.wait(
      [
        _encryptedSharedPreferences.remove(SharedPreferenceKeys.refreshToken),
        _encryptedSharedPreferences.remove(SharedPreferenceKeys.accessToken),
        _sharedPreference.remove(SharedPreferenceKeys.currentUser),
        _sharedPreference.remove(SharedPreferenceKeys.currentUserRole),
        _sharedPreference.remove(SharedPreferenceKeys.accessToken),
        _sharedPreference.remove(SharedPreferenceKeys.refreshToken),
        _sharedPreference.remove(SharedPreferenceKeys.currentUserRole),
        _sharedPreference.remove(SharedPreferenceKeys.jwtToken),
      ],
    );
  }
}
