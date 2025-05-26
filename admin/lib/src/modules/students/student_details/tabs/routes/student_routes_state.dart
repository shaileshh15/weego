part of 'student_routes_bloc.dart';

@freezed
class StudentRoutesState with _$StudentRoutesState {
  const factory StudentRoutesState.initial() = _Initial;
  const factory StudentRoutesState.loading() = _Loading;
  const factory StudentRoutesState.loaded({required Routes? routeDetail}) = _Loaded;
  const factory StudentRoutesState.error({required String message}) = _Error;
}
