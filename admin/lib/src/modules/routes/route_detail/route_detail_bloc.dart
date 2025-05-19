// route_detail_bloc.dart
part of 'route_detail_page.dart';

@Injectable()
class RouteDetailBloc extends Bloc<RouteDetailEvent, RouteDetailState> with LogMixin {
  RouteDetailBloc(this._getRouteDetailUseCase) : super(const RouteDetailState.initial()) {
    on<_FetchRouteDetail>(_onFetchRouteDetail);
  }

  final GetRouteUseCase _getRouteDetailUseCase;

  Future<void> _onFetchRouteDetail(
      _FetchRouteDetail event,
      Emitter<RouteDetailState> emit,
      ) async {
    emit(const RouteDetailState.loading());

    try {
      final response = await _getRouteDetailUseCase.execute(
        GetRouteInput(routeId: event.routeId),
      );

      emit(RouteDetailState.loaded(routeDetail: response.route));
    } catch (e) {
      logE("Error fetching route details: $e");
      emit(RouteDetailState.error(message: e.toString()));
    }
  }
}