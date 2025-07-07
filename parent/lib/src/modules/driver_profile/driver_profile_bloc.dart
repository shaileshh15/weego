import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'driver_profile_event.dart';

part 'driver_profile_state.dart';

part 'driver_profile_bloc.freezed.dart';

@injectable
class DriverProfileBloc extends Bloc<DriverProfileEvent, DriverProfileState> {
  final GetDriverUseCase _getDriverUseCase;
  late final ExceptionMessageMapper _exceptionMessageMapper;

  DriverProfileBloc(this._getDriverUseCase) : super(Initial(1)) {
    _exceptionMessageMapper = ExceptionMessageMapper();
    on<Started>(_onStarted);
    on<Refresh>(_onRefresh);
  }

  Future<void> _onStarted(
      Started event, Emitter<DriverProfileState> emit) async {
    await _fetchDriverProfile(event.driverId, emit);
  }

  Future<void> _onRefresh(
      Refresh event, Emitter<DriverProfileState> emit) async {
    await _fetchDriverProfile(event.driverId, emit);
  }

  Future<void> _fetchDriverProfile(int driverId, Emitter<DriverProfileState> emit) async {
    emit(const Loading());

    try {
      final driverInfo =
          await _getDriverUseCase.execute(GetDriverInput(driverId: driverId));
      emit(Loaded(driver: driverInfo.driver));
    } on AppException catch (error, _) {
      emit(Error(message: _exceptionMessageMapper.map(error)));
    }
  }
}
