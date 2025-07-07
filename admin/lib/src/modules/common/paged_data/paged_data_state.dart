part of 'paged_data_bloc.dart';

// @freezed
// class PagedDataState with _$PagedDataState {
//   const factory PagedDataState.initial() = _Initial;
// }
abstract class PagedDataState {}

class PagedDataLoading extends PagedDataState {}

class PagedDataLoaded<T> extends PagedDataState {
  final List<T> data;
  final String? nextPageToken;

  PagedDataLoaded({required this.data, this.nextPageToken});
}

class PagedDataError extends PagedDataState {
  final String message;

  PagedDataError(this.message);
}