import 'package:data/data.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'user_role_use_case.freezed.dart';

@Injectable()
class UserRoleUseCase extends BaseSyncUseCase<UserRoleInput, UserRoleOutput> {
  const UserRoleUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  UserRoleOutput buildUseCase(UserRoleInput input) {
    return UserRoleOutput(role: _repository.currentUserRole);
  }
}

@freezed
abstract class UserRoleInput extends BaseInput with _$UserRoleInput {
  const UserRoleInput._();
  const factory UserRoleInput() = _UserRoleInput;
}

@freezed
abstract class UserRoleOutput extends BaseOutput with _$UserRoleOutput {
  const UserRoleOutput._();

  const factory UserRoleOutput({
    @Default(UserRole.schoolAdmin) UserRole role,
  }) = _UserRoleOutput;
}
