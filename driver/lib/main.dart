import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:initializer/initializer.dart';
import 'package:driver/src/app/app.dart';
import 'package:driver/src/config/app_config.dart';
import 'package:shared/shared.dart';



void main() => runZonedGuarded(_runMyApp, _reportError);

Future<void> _runMyApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitializer(AppConfig.getInstance()).init();
  // preloadSVGs([
  //   Assets.icons.logoWithNameIcon.path,
  // ]);
  // await _configureAmplify();
  runApp(App());
}

void _reportError(Object error, StackTrace stackTrace) {
  Log.e(error, stackTrace: stackTrace, name: 'Uncaught exception');
  // report by Firebase Crashlytics here
}