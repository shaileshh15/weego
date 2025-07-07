part of 'paged_data_bloc.dart';

// @freezed
// class PagedDataEvent with _$PagedDataEvent {
//   const factory PagedDataEvent.started() = _Started;
// }

// Event
abstract class PagedDataEvent {}

class LoadPagedData extends PagedDataEvent {
  final int pageSize;
  final String? pageToken;
  final SortModel? sortModel;
  final FilterModel filterModel;

  LoadPagedData({
    required this.pageSize,
    this.pageToken,
    this.sortModel,
    required this.filterModel,
  });
}