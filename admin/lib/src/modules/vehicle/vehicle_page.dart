import 'package:admin/src/modules/vehicle/vehicle_bloc.dart';
import 'package:admin/src/navigation/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

import '../common/file_upload/file_upload_component.dart';

@RoutePage()
class VehiclePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  VehiclePage({super.key});

  final tableController = PagedDataTableController<String, Vehicle>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: BlocBuilder<VehicleBloc, VehicleState>(
          builder: (context, state) {
            return state.maybeWhen(
                empty: (schoolId) => FileUploadComponent(
                      uploadUrl: "vehicles",
                      method: 'vehicles',
                      schoolId: schoolId,
                    ),
                orElse: () => PagedDataTableTheme(
                      data: PagedDataTableThemeData(
                        selectedRow: context.theme.colorScheme.primary
                            .withValues(alpha: 0.2),
                        // rowColor: (index) => index.isEven ? Colors.purple[50] : null,
                      ),
                      child: PagedDataTable<String, Vehicle>(
                        controller: tableController,
                        initialPageSize: PagingConstants.itemsPerPage,
                        configuration: const PagedDataTableConfiguration(),
                        pageSizes: PagingConstants.perPages,
                        fetcher: (pageSize, sortModel, filterModel,
                            pageToken) async {
                          context.read<VehicleBloc>().add(
                                VehicleEvent.getVehicles(
                                  pageSize,
                                  pageToken ?? "1",
                                  filterModel["Vehicle_No"],
                                  filterModel["withoutRoute"] ??
                                      BooleanEnum.False.name,
                                  filterModel["withDriverAttendee"] ??
                                      BooleanEnum.False.name,
                                  sortModel?.fieldName,
                                  true,
                                ),
                              );

                          final newState = await context
                              .read<VehicleBloc>()
                              .stream
                              .firstWhere(
                                (state) => state.maybeWhen(
                                    loaded: (_) => true,
                                    error: (_) => true,
                                    orElse: () => false),
                              );

                          return newState.maybeWhen(
                            loaded: (data) => (data.items, data.nextPageToken),
                            error: (message) => (List<Vehicle>.empty(), null),
                            orElse: () => (List<Vehicle>.empty(), null),
                          );
                        },
                        filterBarChild: Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Spacer(),
                              Flexible(
                                child: OutlinedButton(
                                  onPressed: () {
                                    context.navigateTo(AddVehicleRoute());
                                  },
                                  child: Text("+ Add Vehicle"),
                                ),
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              Flexible(
                                child: ElevatedButton(
                                  onPressed: () {},
                                  child: Text("Upload Vehicle Data",
                                      style:
                                          TextStyle().buttonLabelStyle(context),
                                      textAlign: TextAlign.center),
                                ),
                              ),
                              SizedBox(
                                width: 8,
                              ),
                            ],
                          ),
                        ),
                        filters: [
                          TextTableFilter(
                            id: "Vehicle_No",
                            chipFormatter: (value) =>
                                'Vehicle No. has "$value"',
                            name: "Vehicle No.",
                          ),
                          DropdownTableFilter<String>(
                            id: "withDriverAttendee",
                            items: BooleanEnum.values.map((e) {
                              return DropdownMenuItem(
                                value: e.name,
                                child: Text(e.name),
                              );
                            }).toList(),
                            chipFormatter: (value) =>
                                'With Driver Attendee has "$value"',
                            name: "Attendee",
                            initialValue: BooleanEnum.False.name,
                          ),
                          DropdownTableFilter<String>(
                            id: "withoutRoute",
                            items: BooleanEnum.values.map((e) {
                              return DropdownMenuItem(
                                value: e.name,
                                child: Text(e.name),
                              );
                            }).toList(),
                            chipFormatter: (value) =>
                                'Without Route has "$value"',
                            name: "Vehicle Route",
                            initialValue: BooleanEnum.False.name,
                          )
                        ],
                        columns: [
                          RowSelectorColumn(),
                          TableColumn(
                            title: const Text("Vehicle No."),
                            cellBuilder: (context, item, index) =>
                                Text(item.numberPlate),
                            sortable: true,
                            id: "Vehicle_No",
                            size: const FractionalColumnSize(.15),
                          ),
                          TableColumn(
                            title: const Text("Vehicle Types"),
                            cellBuilder: (context, item, index) =>
                                Text(item.vehicleType.name),
                            id: "Vehicle_Types",
                            size: const FractionalColumnSize(.15),
                          ),
                          TableColumn(
                            title: const Text("Seat Capacity"),
                            cellBuilder: (context, item, index) =>
                                Text(item.capacity.toString()),
                            sortable: true,
                            id: "seatCapacity",
                            size: const FractionalColumnSize(.15),
                          ),
                          TableColumn(
                            title: const Text("Route"),
                            cellBuilder: (context, item, index) =>
                                Text(item.model.toString()),
                            sortable: true,
                            id: "route",
                            size: const RemainingColumnSize(),
                          ),
                          TableColumn(
                            cellBuilder: (context, item, rowIndex) =>
                                PopupMenuButton(
                              icon: const Icon(Icons.more_vert_outlined),
                              itemBuilder: (context) => <PopupMenuEntry>[
                                PopupMenuItem(
                                  child: const Text("Edit"),
                                  onTap: () {},
                                ),
                                PopupMenuItem(
                                  child: Text("Delete",
                                      style:
                                          TextStyle().errorLabelStyle(context)),
                                  onTap: () {
                                    // final index =
                                    //     Random().nextInt(tableController.totalItems);
                                    tableController.removeRow(item);
                                  },
                                ),
                              ],
                            ),
                            title: Text("Actions"),
                            size: const FractionalColumnSize(.1),
                          ),
                        ],
                      ),
                    ));
          },
        ),
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<VehicleBloc>(param1: null)
        ..add(VehicleEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
