import 'package:domain/domain.dart';
import 'package:domain/src/repository/navigation_repository.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../entity/navigation/navigation_direction.dart';

part 'get_navigation_route_use_case.freezed.dart';

@injectable
class GetNavigationRouteUseCase extends BaseFutureUseCase<GetNavigationRouteInput, GetNavigationRouteOutput> {
  const GetNavigationRouteUseCase(this._repository);

  final NavigationRepository _repository;

  @protected
  @override
  Future<GetNavigationRouteOutput> buildUseCase(GetNavigationRouteInput input) async {
    final route = await _repository.getNavigationRoute(
      origin: input.origin,
      destination: input.destination,
      waypoints: input.waypoints,
    );
    return GetNavigationRouteOutput(route: route);
  }
}

@freezed
abstract class GetNavigationRouteInput extends BaseInput with _$GetNavigationRouteInput {
  const GetNavigationRouteInput._();
  factory GetNavigationRouteInput({
    required Location origin,
    required Location destination,
    @Default([]) List<Location> waypoints,
  }) = _GetNavigationRouteInput;
}

@freezed
abstract class GetNavigationRouteOutput extends BaseOutput with _$GetNavigationRouteOutput {
  const GetNavigationRouteOutput._();
  factory GetNavigationRouteOutput({
    required NavigationRoute route,
  }) = _GetNavigationRouteOutput;
}
