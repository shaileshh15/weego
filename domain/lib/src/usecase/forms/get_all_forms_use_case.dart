import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'get_all_forms_use_case.freezed.dart';

@Injectable()
class GetAllFormsUseCase
    extends BaseFutureUseCase<GetAllFormsInput, GetAllFormsOutput> {
  const GetAllFormsUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<GetAllFormsOutput> buildUseCase(GetAllFormsInput input) async {
    print('======= Called in use case ========');
   // var formList = await _repository.fetchForm(input.id);
    print('======= Called in use case - inside ========');
    //print(formList.FormContent);
    return GetAllFormsOutput(formList: {});
  }
}

@freezed
class GetAllFormsInput extends BaseInput with _$GetAllFormsInput {
  const factory GetAllFormsInput({required String id}) = _GetAllFormsInput;
}

@freezed
class GetAllFormsOutput extends BaseOutput with _$GetAllFormsOutput {
  const GetAllFormsOutput._();

  const factory GetAllFormsOutput(
      {@Default({'': ''}) Map<String, dynamic> formList}) = _GetAllFormsOutput;
}
