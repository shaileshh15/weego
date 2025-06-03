
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_user_info_use_case.freezed.dart';

@Injectable()
class GetUserInfoUseCase extends BaseSyncUseCase<GetUserInfoInput, GetUserInfoOutput> {
  const GetUserInfoUseCase(this._repository);
  final Repository _repository;

  @protected
  @override
  GetUserInfoOutput buildUseCase(GetUserInfoInput input) {
    return GetUserInfoOutput(userInfo: _repository.currentUserInfo());
  }
}

@freezed
abstract class GetUserInfoInput extends BaseInput with _$GetUserInfoInput {
  const GetUserInfoInput._();
  const factory GetUserInfoInput() = _GetUserInfoInput;
}

@freezed
abstract class GetUserInfoOutput extends BaseOutput with _$GetUserInfoOutput {
  const GetUserInfoOutput._();

  const factory GetUserInfoOutput({
    @Default(User(uid: 0)) User userInfo,
  }) = _GetUserInfoOutput;
}
