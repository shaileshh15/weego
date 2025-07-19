import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'di.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: false,
  asExtension: true,
)
Future<void> configureInjection() async {
  getIt.init();
  //await NetworkUtil().initGoogleMapsApi(GoogleConstant.googleApiKey2);
}
