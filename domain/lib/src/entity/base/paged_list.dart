import 'dart:collection';

import 'package:dartx/dartx.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

import '../../../domain.dart';

part 'paged_list.freezed.dart';

@freezed
sealed class PagedList<T> with _$PagedList<T> {
  const PagedList._();

  const factory PagedList({
    required List<T> data,
    @Default(null) Object? otherData,
    @Default(-99) int? nextPage,
    @Default(-99) int? previousPage,
    @Default(-99) int? currentPage,
    @Default(-99) int perPage,
    @Default(-99) int? totalPages,
    @Default(-99) int? totalCount,
  }) = _PagedList;

  bool get isLastPage =>
      data.count() != PagingConstants.itemsPerPage || data.isEmpty;

  LoadMoreOutput<T> toLoadMoreOutput() {
    return LoadMoreOutput(
        data: data,
        totalPages: totalPages ?? 0,
        nextPage: nextPage,
        previousPage: previousPage,
        currentPage: currentPage ?? 1,
        isLastPage: isLastPage);
  }
}

class PaginatedList<T> {
  final Iterable<T> _items;
  final String? _nextPageToken;

  List<T> get items => UnmodifiableListView(_items);
  String? get nextPageToken => _nextPageToken;

  PaginatedList({required Iterable<T> items, String? nextPageToken})
      : _items = items,
        _nextPageToken = nextPageToken;
}