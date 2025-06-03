




import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_routes_use_case.freezed.dart';

@Injectable()
class GetRoutesUseCase
    extends BaseFutureUseCase<GetRoutesInput, GetRoutesOutput> {
  const GetRoutesUseCase(this._repository);

  final RoutesRepository _repository;

  @protected
  @override
  Future<GetRoutesOutput> buildUseCase(GetRoutesInput input) async {
    final output = await _repository.fetchRoutes(
        input.schoolId, input.search, input.page, input.perPage);
    return GetRoutesOutput(
        routes: output.data, nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetRoutesInput extends BaseInput with _$GetRoutesInput {
  const GetRoutesInput._();
  factory GetRoutesInput({
    required int? schoolId,
    required String? search,
    required int page,
    required int perPage,
  }) = _GetRoutesInput;
}

@freezed
abstract class GetRoutesOutput extends BaseOutput with _$GetRoutesOutput {
  const GetRoutesOutput._();

  const factory GetRoutesOutput({
    @Default([]) List<Routes> routes,
    String? nextPageToken,
  }) = _GetRoutesOutput;
}
