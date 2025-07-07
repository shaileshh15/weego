import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain.dart';

part 'profile_info_use_case.freezed.dart';

@injectable
class ProfileInfoUseCase
    extends BaseSyncUseCase<ProfileInfoInput, ProfileInfoOutput> {
  const ProfileInfoUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  ProfileInfoOutput buildUseCase(ProfileInfoInput input) {
    return ProfileInfoOutput(userInfo: _repository.getUserPreference());
  }
}

@freezed
abstract class ProfileInfoInput extends BaseInput with _$ProfileInfoInput {
  const ProfileInfoInput._();
  const factory ProfileInfoInput() = _ProfileInfoInput;
}

@freezed
abstract class ProfileInfoOutput extends BaseOutput with _$ProfileInfoOutput {
  const ProfileInfoOutput._();

  const factory ProfileInfoOutput({@Default(User(uid: 0)) User userInfo}) =
      _ProfileInfoOutput;
}
