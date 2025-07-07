import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

import '../../../../domain.dart';

part 'load_more_output.freezed.dart';

@freezed
abstract class LoadMoreOutput<T> extends BaseOutput with _$LoadMoreOutput<T> {
  const LoadMoreOutput._();

  const factory LoadMoreOutput({
    required List<T> data,
    @Default(null) Object? otherData,
    @Default(PagingConstants.initialPage) int currentPage,
    @Default(false) bool isRefreshSuccess,
    @Default(-99) int? nextPage,
    @Default(-99) int? previousPage,
    @Default(0) int totalPages,
    @Default(false) bool isLastPage,
  }) = _LoadMoreOutput;

  int get perPage => PagingConstants.itemsPerPage;
  // int get nextPage => currentPage + 1;
  // int get previousPage => currentPage - 1;
}
