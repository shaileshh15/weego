import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auto_generate_route_use_case.freezed.dart';

@injectable
class AutoGenerateRouteUseCase
    extends BaseFutureUseCase<AutoGenerateRouteInput, AutoGenerateRouteOutput> {
  const AutoGenerateRouteUseCase(this._repository);

  final RoutesRepository _repository;

  @protected
  @override
  Future<AutoGenerateRouteOutput> buildUseCase(AutoGenerateRouteInput input) async {
    final output = await _repository.autoGenerate(input.schoolId);
    return AutoGenerateRouteOutput(message: output);
  }
}

@freezed
abstract class AutoGenerateRouteInput extends BaseInput with _$AutoGenerateRouteInput {
  const AutoGenerateRouteInput._();
  factory AutoGenerateRouteInput({
    required int? schoolId,
  }) = _AutoGenerateRouteInput;
}

@freezed
abstract class AutoGenerateRouteOutput extends BaseOutput with _$AutoGenerateRouteOutput {
  const AutoGenerateRouteOutput._();

  const factory AutoGenerateRouteOutput({
    @Default("") String message,
  }) = _AutoGenerateRouteOutput;
}
