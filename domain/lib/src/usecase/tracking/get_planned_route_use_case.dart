import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_planned_route_use_case.freezed.dart';

@Injectable()
class GetPlannedRouteUseCase
    extends BaseFutureUseCase<GetPlannedRouteInput, GetPlannedRouteOutput> {
  const GetPlannedRouteUseCase(this._repository);

  final VehicleTrackingRepository _repository;

  @protected
  @override
  Future<GetPlannedRouteOutput> buildUseCase(GetPlannedRouteInput input) async {
    return GetPlannedRouteOutput(
        plannedRoute: await _repository.getPlannedRoute(input.vehicleId));
  }
}

@freezed
class GetPlannedRouteInput extends BaseInput with _$GetPlannedRouteInput {
  factory GetPlannedRouteInput({
    required int vehicleId,
  }) = _GetPlannedRouteInput;
}

@freezed
class GetPlannedRouteOutput extends BaseOutput with _$GetPlannedRouteOutput {
  const GetPlannedRouteOutput._();

  const factory GetPlannedRouteOutput({
    @Default([]) List<Location> plannedRoute,
  }) = _GetPlannedRouteOutput;
}
