import 'package:admin/src/modules/map/map_widget.dart';
import 'package:admin/src/modules/students/student_details/tabs/routes/student_routes_bloc.dart';
import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared/shared.dart';

class RoutesTabWidget extends StatelessWidget {
  const RoutesTabWidget({super.key, required this.student});

  final double intrinsicWidth = 300;
  final StudentInfo student;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<StudentRoutesBloc>()
        ..add(StudentRoutesEvent.fetchStudentRoutes(
            student.studentRoute?.id ?? 0)),
      child: BlocBuilder<StudentRoutesBloc, StudentRoutesState>(
        builder: (context, state) {
          return state.maybeWhen(
            initial: () => const Center(child: Text('No route data')),
            loading: () => const Center(child: CircularProgressIndicator()),
            loaded: (state) {
              final routeDetail = state;
              if (routeDetail == null) {
                return const Center(child: Text('No route data'));
              }
              return loadedWidget(context, routeDetail);
            },
            error: (state) => Center(
              child: Text(state),
            ),
            orElse: () => const Center(child: Text('No route data')),
          );
        },
      ),
    );
  }

  Widget loadedWidget(BuildContext context, Routes routeDetail) {
    return Row(
      children: [
        // Timeline view - left side
        Expanded(
          child: Column(
            children: [
              // Day selection buttons
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                        .mapIndexed((index, e) =>
                            _dayButton(e, DateTime.now().weekday % 7 == index))
                        .toList()),
              ),
              Padding(
                padding: const EdgeInsets.all(18.0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.start,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  children: [
                    // Example route cards
                    IntrinsicWidth(
                      stepWidth: intrinsicWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Route Name',
                              style: TextStyle().titleFontStyle(context,
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14,
                                  color: context.theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5))),
                          Text(
                            routeDetail.name ?? "",
                            style: TextStyle().descriptionStyle(
                              context,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IntrinsicWidth(
                      stepWidth: intrinsicWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Assigned Bus',
                              style: TextStyle().titleFontStyle(context,
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14,
                                  color: context.theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5))),
                          Text(
                            routeDetail.vehicleName,
                            style: TextStyle().descriptionStyle(
                              context,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IntrinsicWidth(
                      stepWidth: intrinsicWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Stops',
                              style: TextStyle().titleFontStyle(context,
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14,
                                  color: context.theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5))),
                          Text(
                            "${routeDetail.stops.length} Stops",
                            style: TextStyle().descriptionStyle(
                              context,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IntrinsicWidth(
                      stepWidth: intrinsicWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pickup Start Time',
                              style: TextStyle().titleFontStyle(context,
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14,
                                  color: context.theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5))),
                          Text(
                            routeDetail.totalDistanceText ?? "",
                            style: TextStyle().descriptionStyle(
                              context,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IntrinsicWidth(
                      stepWidth: intrinsicWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Drop-off Time',
                              style: TextStyle().titleFontStyle(context,
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14,
                                  color: context.theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5))),
                          Text(
                            routeDetail.totalDurationText ?? "",
                            style: TextStyle().descriptionStyle(
                              context,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),

        // Map view - right side
        Expanded(
          child: _buildMapViewSafe(routeDetail),
        )
      ],
    );
  }

  Widget _dayButton(String day, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color:
              isSelected ? Colors.green.withValues(alpha: 0.2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: isSelected ? Colors.green : Colors.grey.shade300),
        ),
        child: Text(
          day,
          style: TextStyle(
              color: isSelected ? Colors.green : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: 13),
        ),
      ),
    );
  }

  // Safe map view to handle invalid coordinates
  Widget _buildMapViewSafe(Routes routeDetail) {
    try {
      double lat = double.tryParse(routeDetail.depotLatitude ?? "") ?? 0.0;
      double lng = double.tryParse(routeDetail.depotLongitude ?? "") ?? 0.0;

      return MapWithRoutesWidget(
        stops: routeDetail.stops,
        origin: LatLng(lat, lng),
        destination: LatLng(lat, lng),
      );
    } catch (e) {
      // Fallback when map can't be displayed
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text('Map unavailable - invalid coordinates'),
        ),
      );
    }
  }
}
