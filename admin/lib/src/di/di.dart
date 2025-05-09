import 'package:admin/src/utils/maps/network_util.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'di.config.dart';

final GetIt getIt = GetIt.instance;

@injectableInit
void configureInjection() async {
  getIt.init();
  //await NetworkUtil().initGoogleMapsApi(GoogleConstant.googleApiKey2);
}
