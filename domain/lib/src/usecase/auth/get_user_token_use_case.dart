



import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_user_token_use_case.freezed.dart';

@Injectable()
class GetUserTokenUseCase extends BaseFutureUseCase<GetUserTokenInput, GetUserTokenOutput> {
  const GetUserTokenUseCase(this._repository);
  final Repository _repository;

  @protected
  @override
  Future<GetUserTokenOutput> buildUseCase(GetUserTokenInput input) async {
    return GetUserTokenOutput(token: await _repository.token);
  }
}

@freezed
class GetUserTokenInput extends BaseInput with _$GetUserTokenInput {
  const factory GetUserTokenInput() = _GetUserTokenInput;
}

@freezed
class GetUserTokenOutput extends BaseOutput with _$GetUserTokenOutput {
  const GetUserTokenOutput._();

  const factory GetUserTokenOutput({
    @Default("") String token,
}) = _GetUserTokenOutput;
}
