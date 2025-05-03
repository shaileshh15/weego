import 'package:injectable/injectable.dart';
import 'app_router.dart';
import 'middleware/first_route_guard.dart';
import 'middleware/route_guard.dart';

// @LazySingleton(as: AppRootRouter)
// class MyAppRouter extends AppRootRouter {
//   MyAppRouter(this.guard, this.firstTimeRouteGuard) : super(routeGuard: guard, firstTimeRouteGuard: firstTimeRouteGuard);
//
//   final RouteGuard guard;
//   final FirstTimeRouteGuard firstTimeRouteGuard;
// }
