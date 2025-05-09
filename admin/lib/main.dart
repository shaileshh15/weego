import 'dart:async';

import 'package:admin/src/app/app.dart';
import 'package:admin/src/config/app_config.dart';
import 'package:admin/src/utils/maps/network_util.dart';
import 'package:flutter/material.dart';
import 'package:initializer/initializer.dart';
import 'package:shared/shared.dart';

// void main() {
//   runApp(const MyApp());
// }

void main() => runZonedGuarded(_runMyApp, _reportError);
Future<void> _runMyApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitializer(AppConfig.getInstance()).init();
  runApp(App());
}


void _reportError(Object error, StackTrace stackTrace) {
  Log.e(error, stackTrace: stackTrace, name: 'Uncaught exception');

  // report by Firebase Crashlytics here
}