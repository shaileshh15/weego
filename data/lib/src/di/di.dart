import 'package:data/src/di/di.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class ServiceModule with LogMixin {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

// @preResolve
// Future<FirebaseAuth> getFirebase() async {
//   final firebaseInstance = FirebaseAuth.instance;
//   firebaseInstance.tenantId = FirebaseAuthConfigConstants.tenantId;
//   return firebaseInstance;
// }

// @preResolve
// Future<Store> getStore() async {
//   final dir = await getApplicationDocumentsDirectory();
//
//   return Store(getObjectBoxModel(), directory: '${dir.path}/${DatabaseConstants.databaseName}');
// }
}

final GetIt getIt = GetIt.instance;
@InjectableInit()
Future<void> configureInjection() async {
  getIt.init();
}
