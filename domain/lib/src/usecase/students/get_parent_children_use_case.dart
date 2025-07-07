
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_parent_children_use_case.freezed.dart';

@injectable
class GetParentChildrenUseCase extends BaseFutureUseCase<GetParentChildrenInput, GetParentChildrenOutput> {
  const GetParentChildrenUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<GetParentChildrenOutput> buildUseCase(GetParentChildrenInput input) async {
    final output = await _repository.fetchParentChild(input.status, input.page, input.perPage);
    return GetParentChildrenOutput(children: output, nextPageToken: "");
  }
}

@freezed
abstract class GetParentChildrenInput extends BaseInput with _$GetParentChildrenInput {
  const GetParentChildrenInput._();
  factory GetParentChildrenInput({
    required List<Status> status,
    required int page,
    required int perPage,
  }) = _GetParentChildrenInput;
}

@freezed
abstract class GetParentChildrenOutput extends BaseOutput with _$GetParentChildrenOutput {
  const GetParentChildrenOutput._();

  const factory GetParentChildrenOutput({
    @Default([]) List<Child> children,
    String? nextPageToken,
  }) = _GetParentChildrenOutput;
}
