import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'get_form_by_id_use_case.freezed.dart';

@Injectable()
class GetFormByIdUseCase
    extends BaseFutureUseCase<GetFormByIdInput, GetFormByIdOutput> {
  const GetFormByIdUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<GetFormByIdOutput> buildUseCase(GetFormByIdInput input) async {
    return GetFormByIdOutput(formList: {}); //await _repository.fetchForm(input.id)
  }
}

@freezed
class GetFormByIdInput extends BaseInput with _$GetFormByIdInput {
  const factory GetFormByIdInput({required String id}) = _GetFormByIdInput;
}

@freezed
class GetFormByIdOutput extends BaseOutput with _$GetFormByIdOutput {
  const GetFormByIdOutput._();

  const factory GetFormByIdOutput(
      {@Default({'': ''}) Map<String, dynamic> formList}) = _GetFormByIdOutput;
}
