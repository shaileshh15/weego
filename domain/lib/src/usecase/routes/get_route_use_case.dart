
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_route_use_case.freezed.dart';

@Injectable()
class GetRouteUseCase
    extends BaseFutureUseCase<GetRouteInput, GetRouteOutput> {
  const GetRouteUseCase(this._repository);

  final RoutesRepository _repository;

  @protected
  @override
  Future<GetRouteOutput> buildUseCase(GetRouteInput input) async {
    final output = await _repository.getRoute(input.routeId ?? 0);
    return GetRouteOutput(route: output);
  }
}

@freezed
abstract class GetRouteInput extends BaseInput with _$GetRouteInput {
  const GetRouteInput._();
  factory GetRouteInput({
    required int? routeId,
  }) = _GetRouteInput;
}

@freezed
abstract class GetRouteOutput extends BaseOutput with _$GetRouteOutput {
  const GetRouteOutput._();

  const factory GetRouteOutput({
    @Default(Routes()) Routes route,
  }) = _GetRouteOutput;
}
