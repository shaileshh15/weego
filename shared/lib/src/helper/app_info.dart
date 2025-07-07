import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../shared.dart';

@LazySingleton()
class AppInfo {
  PackageInfo? _packageInfo;
  DeviceInfoPlugin? _deviceInfoPlugin;

  String get appName => _packageInfo?.appName ?? '';
  String get applicationId => _packageInfo?.packageName ?? '';
  String get versionCode => _packageInfo?.buildNumber ?? '';
  String get versionName => _packageInfo?.version ?? '';
  BaseDeviceInfo? webBrowser;

  Future<void> init() async {
    _packageInfo = await PackageInfo.fromPlatform();
    _deviceInfoPlugin = DeviceInfoPlugin();
    webBrowser = await _deviceInfoPlugin?.deviceInfo;
    // String name = webBrowser?.data.getOrElse("browserName", () => "");
    _deviceInfoPlugin?.deviceInfo.then((value) => Log.d(value.data.getOrElse('browserName', () {}), name: 'APPLICATION_ID'));
    // Log.d(name, name: 'Platform');
    Log.d(_packageInfo!.packageName, name: 'APPLICATION_ID');
    Log.d(_packageInfo!.appName, name: 'APP_NAME');
    Log.d(_packageInfo!.version, name: 'VERSION_NAME');
    Log.d(_packageInfo!.buildNumber, name: 'VERSION_CODE');
  }
}
