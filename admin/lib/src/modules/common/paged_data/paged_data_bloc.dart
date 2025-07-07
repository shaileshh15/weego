import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paged_datatable/paged_datatable.dart';

part 'paged_data_event.dart';
part 'paged_data_state.dart';
// part 'paged_data_bloc.freezed.dart';

// class PagedDataBloc extends Bloc<PagedDataEvent, PagedDataState> {
//   PagedDataBloc() : super(const PagedDataState.initial()) {
//     on<PagedDataEvent>((event, emit) {
//       // TODO: implement event handler
//     });
//   }
// }

class PagedDataBloc<T> extends Bloc<PagedDataEvent, PagedDataState> {
  final Future<(List<T>, String?)> Function(
      int pageSize,
      SortModel? sortModel,
      FilterModel filterModel,
      String? pageToken,
      ) fetcher;

  PagedDataBloc({required this.fetcher}) : super(PagedDataLoading()) {
    on<LoadPagedData>((event, emit) async {
      emit(PagedDataLoading());
      try {
        final (data, nextPageToken) = await fetcher(
          event.pageSize,
          event.sortModel,
          event.filterModel,
          event.pageToken,
        );
        emit(PagedDataLoaded<T>(data: data, nextPageToken: nextPageToken));
      } catch (e) {
        emit(PagedDataError(e.toString()));
      }
    });
  }
}