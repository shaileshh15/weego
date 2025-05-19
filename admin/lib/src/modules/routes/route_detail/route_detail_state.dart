// route_detail_state.dart
part of 'route_detail_page.dart';

@freezed
class RouteDetailState with _$RouteDetailState {
  const factory RouteDetailState.initial() = _Initial;
  const factory RouteDetailState.loading() = _Loading;
  const factory RouteDetailState.loaded({required Routes routeDetail}) = _Loaded;
  const factory RouteDetailState.error({required String message}) = _Error;
}