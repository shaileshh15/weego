import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable(as: RidesRepository)
class RidesRepositoryImpl with LogMixin implements RidesRepository {
  RidesRepositoryImpl(
    this._appApiService,
  );

  final AppApiService _appApiService;

  @override
  Future<void> addRide(int? schoolId, Ride ride) {
    // TODO: implement addRide
    throw UnimplementedError();
  }

  @override
  Future<void> deleteRide(int rideId) {
    // TODO: implement deleteRide
    throw UnimplementedError();
  }

  @override
  Future<PagedList<Ride>> fetchRides(int? schoolId, Status? status,
      int? routeId, int? vehicleId, int page, int perPage) async {
    final output = await _appApiService.fetchAllRides(
        schoolId, status, routeId, vehicleId, page, perPage);
    return PagedList(
        data: output.data ?? [],
        nextPage: output.meta?.nextPage,
        previousPage: output.meta?.prevPage,
        currentPage: output.meta?.currentPage,
        totalPages: output.meta?.totalPages,
        totalCount: output.meta?.totalCount);
  }

  @override
  Future<void> markAbsentStudentsForDay(List<int> studentIds) async {
    await _appApiService.markAbsentStudentsForDay(studentIds);
  }

  @override
  Future<RideDetail> getRide(int rideId) async {
    final output = await _appApiService.fetchRide(rideId.toString());
    return output.data ?? RideDetail();
    // return
    //     RideDetail(id: 1, routeName: 'Ride 1', students: [], stops: [
    //       Stop(
    //           id: 1,
    //           name: 'Ayodhya Nagar',
    //           latitude: 22.788,
    //           longitude: 45.4433,
    //           studentIds: [1, 2, 3],
    //           studentsCount: 3),
    //       Stop(
    //           id: 2,
    //           name: 'Shanti Apartments',
    //           latitude: 22.788,
    //           longitude: 45.4433,
    //           studentIds: [1, 2, 3],
    //           studentsCount: 3),
    //       Stop(
    //           id: 3,
    //           name: 'DPS Manewada',
    //           latitude: 22.788,
    //           longitude: 45.4433,
    //           studentIds: [1, 2, 3],
    //           studentsCount: 3),
    //       Stop(
    //           id: 4,
    //           name: 'Shanti Apartments',
    //           latitude: 22.788,
    //           longitude: 45.4433,
    //           studentIds: [1, 2, 3],
    //           studentsCount: 3),
    //       Stop(
    //           id: 5,
    //           name: 'DPS Manewada',
    //           latitude: 22.788,
    //           longitude: 45.4433,
    //           studentIds: [1, 2, 3],
    //           studentsCount: 3),
    //     ]);
  }

  @override
  Future<RideRoutes> fetchStops(int rideId) async {
    final output = await _appApiService.fetchAllStop(rideId.toString());
    return output.data ?? RideRoutes();
    // return  RideRoutes(stops:  [
    //   Stop(
    //       id: 1,
    //       name: 'Ayodhya Nagar',
    //       latitude: 22.788,
    //       longitude: 45.4433,
    //       studentIds: [1, 2, 3],
    //       studentsCount: 3),
    //   Stop(
    //       id: 2,
    //       name: 'Shanti Apartments',
    //       latitude: 22.788,
    //       longitude: 45.4433,
    //       studentIds: [1, 2, 3],
    //       studentsCount: 3),
    //   Stop(
    //       id: 3,
    //       name: 'DPS Manewada',
    //       latitude: 22.788,
    //       longitude: 45.4433,
    //       studentIds: [1, 2, 3],
    //       studentsCount: 3),
    //   Stop(
    //       id: 4,
    //       name: 'Shanti Apartments',
    //       latitude: 22.788,
    //       longitude: 45.4433,
    //       studentIds: [1, 2, 3],
    //       studentsCount: 3),
    //   Stop(
    //       id: 5,
    //       name: 'DPS Manewada',
    //       latitude: 22.788,
    //       longitude: 45.4433,
    //       studentIds: [1, 2, 3],
    //       studentsCount: 3),
    // ]);
  }
}
