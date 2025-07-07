import '../style/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

extension ThemeDataExtensions on ThemeData {
  static final Map<AppThemeType, AppColorsExtension> _appColorMap = {};

  void addAppColor(AppThemeType type, AppColorsExtension appColor) {
    _appColorMap[type] = appColor;
  }

  AppColorsExtension get appColors =>
      extension<AppColorsExtension>() ?? lightAppColors;

  // AppColorsExtension get appColor {
  //   return _appColorMap[AppThemeSetting.currentAppThemeType] ?? lightAppColors;
  // }
}
