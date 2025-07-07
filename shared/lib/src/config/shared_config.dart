import 'package:get_it/get_it.dart';
//import 'package:get/get.dart';
import '../../shared.dart';
import '../di/di.dart' as di;

class SharedConfig extends Config {
  SharedConfig._();

  factory SharedConfig.getInstance() {
    return _instance;
  }

  static final SharedConfig _instance = SharedConfig._();

  @override
  Future<void> config() async {
    di.configureInjection();
    // Get.lazyPut(() => AppInfo(), fenix: false);
    await GetIt.instance.get<AppInfo>().init();
  }
}
