import 'dart:math';

import 'package:admin/src/modules/common/file_upload/widget_ext.dart';
import 'package:admin/src/modules/rides/rides_bottom_sheet/ride_detail_page.dart';
import 'package:admin/src/navigation/app_router.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

import '../../common/file_upload/file_upload_component.dart';
import '../../students/student_list/students_bloc.dart';
import 'routes_bloc.dart';

@RoutePage()
class RoutesPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  RoutesPage({super.key});

  //final tableController = PagedDataTableController<String, Routes>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocConsumer<RoutesBloc, RoutesState>(
          listener: (context, state) {
            if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
              final message = state.errorMessage ?? "An error occurred";
              errorToast(context,
                  errorTitle: "Error", errorDescription: message);
            }
          },
          builder: (context, state) {
            return switch (state.status) {
              BlocStatus.empty => Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        topBarWidget(
                          context,
                          state.schoolId,
                          state.tableController,
                          isEmpty: true,
                        ),
                      ],
                    ),
                    FileUploadComponent(
                      uploadUrl: "routes",
                      method: 'routes',
                      schoolId: state.schoolId,
                    ),
                  ],
                ),
            _ => _buildDataTable(
                    context,
                    state.routes,
                    state.schoolId,
                    state.tableController,
                  ),
              // _ => _buildDataTable(
              //     context,
              //     state.routes,
              //     state.schoolId,
              //     state.tableController),
            };
          },
        ),
      ),
    );
  }

  Widget errorBody(
    BuildContext context,
    String? message
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Assets.images.noData.image(height: 400, width: 400),
          ElevatedButton(
              onPressed: () {} ,//tableController.refresh(fromStart: true)
              child: Text("Refresh")),
        ],
      ),
    );
  }

  void openCustomSettings(BuildContext context, int rideId) {
    showModalBottomSheet(
      constraints: BoxConstraints.tightFor(
        width: MediaQuery.of(context).size.width * 0.8,
        // height: MediaQuery.of(context).size.height * 0.7,
      ),
      // backgroundColor: context.theme.colorScheme.surface,
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return RideDetailPage(
          rideId: rideId,
        );
      },
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<RoutesBloc>()
        ..add(RoutesEvent.started()),
      child: this, // this as the child Important!
    );
  }

  Widget _buildDataTable(
    BuildContext context,
    PaginatedList<Routes> data,
    int? schoolId,
    PagedDataTableController<String, Routes> tableController,
  ) {
    return PagedDataTableTheme(
      data: PagedDataTableThemeData(
          selectedRow: context.theme.colorScheme.primary.withValues(alpha: 0.2),
          rowHeight: 80
          // rowColor: (index) => index.isEven ? Colors.purple[50] : null,
          ),
      child: PagedDataTable<String, Routes>(
        controller: tableController,
        initialPageSize: PagingConstants.itemsPerPage,
        configuration: const PagedDataTableConfiguration(),
        pageSizes: PagingConstants.perPages,
        fetcher: (pageSize, sortModel, filterModel, pageToken) async {
          if (!context.mounted) return (List<Routes>.empty(), null);
          context.read<RoutesBloc>().add(
                RoutesEvent.getRoutes(
                  pageSize,
                  pageToken ?? "1",
                  filterModel["DateRange"]?.start,
                  sortModel?.fieldName,
                  true,
                ),
              );

          final newState = await context.read<RoutesBloc>().stream.firstWhere(
                (state) =>
                    state.status == BlocStatus.loaded ||
                    state.status == BlocStatus.error,
              );
// Check again before returning result
          if (!context.mounted) return (List<Routes>.empty(), null);
          return switch (newState.status) {
            BlocStatus.loaded when newState.routes != null => (
                newState.routes.items,
                newState.routes.nextPageToken
              ),
            _ => (List<Routes>.empty(), null),
          };
        },
        filterBarChild: topBarWidget(context, schoolId, tableController),
        filters: [
          TextTableFilter(
            id: "Driver_Name",
            chipFormatter: (value) => 'Driver Name has "$value"',
            name: "Driver Name",
          ),
          DropdownTableFilter<Gender>(
            items: Gender.values
                .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                .toList(growable: false),
            chipFormatter: (value) => 'Author is ${value.name.toLowerCase()}',
            id: "authorGender",
            name: "Author's Gender",
          ),
          DateRangePickerTableFilter(
            id: "2",
            name: "DateRange picker",
            chipFormatter: (date) => "Date is $date",
            initialValue: null,
            firstDate: DateTime.now().subtract(const Duration(days: 30)),
            lastDate: DateTime.now(),
            formatter: (range) => "${range.start} - ${range.end}",
          ),
        ],
        // fixedColumnCount: 2,
        columns: [
          RowSelectorColumn(),
          TableColumn(
            title: const Text("ID"),
            cellBuilder: (context, item, index) => GestureDetector(
              onTap: () {
                // openCustomSettings(context, item);
              },
              child: Text(item.id.toString()),
            ),
            sortable: true,
            id: "Driver_Name",
            // size: const RemainingColumnSize(),

            size: const FractionalColumnSize(.1),
          ),
          TableColumn(
            title: const Text("ID/Effective Date"),
            cellBuilder: (context, item, index) => GestureDetector(
              onTap: () {
                logD("Tap on Driver Name ${item.driver?.fullName ?? ""}");
                context.router.navigate(RouteDetailRoute(routeId: item.id));
                //openCustomSettings(context, item.id);
              },
              child: Text(item.name.toString()),
            ),
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            sortable: true,
            id: "Driver_Name",
            size: const RemainingColumnSize(),
            //size: const FractionalColumnSize(.3),
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Start/End"),
            cellBuilder: (context, item, index) => Text(item.scheduleName),
            id: "license_number",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Duration"),
            cellBuilder: (context, item, index) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.totalDurationText ?? ""),
                Text(item.totalDistanceText ?? ""),
              ],
            ),
            id: "duration",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Stops"),
            cellBuilder: (context, item, index) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item.totalStops.toString()} Stops'),
                Text('${item.totalStudents.toString()} Students'),
              ],
            ),
            id: "stops",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Assign Bus"),
            cellBuilder: (context, item, index) =>
                Text(item.vehicle?.numberPlate ?? ""),
            id: "assign_bus",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Assign Driver"),
            cellBuilder: (context, item, index) =>
                Text(item.driver?.fullName ?? ""),
            id: "assign_driver",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            cellBuilder: (context, item, rowIndex) => PopupMenuButton(
              color: context.theme.colorScheme.surface,
              offset: Offset(-15, 40),
              icon: const Icon(Icons.more_vert_outlined),
              itemBuilder: (context) => <PopupMenuEntry>[
                PopupMenuItem(
                  child: const Text("View"),
                  onTap: () {
                    context.router.navigate(RideDetailRoute(rideId: item.id));
                  },
                ),
                PopupMenuItem(
                  child: const Text("Edit"),
                  onTap: () {
                    // debugPrint(tableController.selectedRows.toString());
                    // debugPrint(tableController.selectedItems.toString());
                  },
                ),
                PopupMenuItem(
                  child: Text("Delete",
                      style: TextStyle().errorLabelStyle(context)),
                  onTap: () {
                    // final index =
                    //     Random().nextInt(tableController.totalItems);
                  },
                ),
              ],
            ),
            title: Text("Actions"),
            size: const FractionalColumnSize(.1),
          ),
          // LargeTextTableColumn(
          //   title: const Text("Actions"),
          //   format: const NumericColumnFormat(),
          //   // cellBuilder: (context, item, index) => Text(item.number.toString()),
          //   size: const RemainingColumnSize(),
          //   // size: const MaxColumnSize(
          //   //     FixedColumnSize(100), FractionalColumnSize(.1)),
          //   getter: (item, index) => item.number.toString(),
          //   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          //   setter: (item, newValue, index) async {
          //     await Future.delayed(const Duration(seconds: 2));
          //     item.number = int.parse(newValue);
          //     return true;
          //   }, fieldLabel: 'Actions',
          // ),
        ],
      ),
    );
  }

  Flexible topBarWidget(BuildContext context, int? schoolId,
      PagedDataTableController<String, Routes> tableController,
      {bool isEmpty = false}) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 8,
        children: [
          Spacer(),
          if (isEmpty)
            OutlinedButton(
              onPressed: () {
                context.read<RoutesBloc>().add(RoutesEvent.autoGenerateRoute());
              },
              child: Text("Auto Generate Route"),
            ),
          Flexible(
            child: OutlinedButton(
              onPressed: () {
                openCustomSettings(context, 0);
              },
              child: Text("+ Add Route"),
            ),
          ),
          Flexible(
            child: ElevatedButton(
              onPressed: () {
                openFileUploadDialog(
                  context,
                  "routes",
                  'routes',
                  schoolId ?? 0,
                );
              },
              child: Text("Upload Route Data",
                  style: TextStyle().buttonLabelStyle(context),
                  textAlign: TextAlign.center),
            ),
          ),
          SizedBox(
            width: 8,
          ),
          if (!isEmpty)
            PopupMenuButton(
              icon: const Icon(Icons.more_vert_outlined),
              itemBuilder: (context) => <PopupMenuEntry>[
                PopupMenuItem(
                  child: const Text("Print selected rows"),
                  onTap: () {
                    debugPrint(tableController.selectedRows.toString());
                    debugPrint(tableController.selectedItems.toString());
                  },
                ),
                PopupMenuItem(
                  child: const Text("Select random row"),
                  onTap: () {
                    final index = Random().nextInt(tableController.totalItems);
                    tableController.selectRow(index);
                  },
                ),
                PopupMenuItem(
                  child: const Text("Select all rows"),
                  onTap: () {
                    tableController.selectAllRows();
                  },
                ),
                PopupMenuItem(
                  child: const Text("Unselect all rows"),
                  onTap: () {
                    tableController.unselectAllRows();
                  },
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  child: const Text("Remove first row"),
                  onTap: () {
                    tableController.removeRowAt(0);
                  },
                ),
                PopupMenuItem(
                  child: const Text("Remove last row"),
                  onTap: () {
                    tableController.removeRowAt(tableController.totalItems - 1);
                  },
                ),
                PopupMenuItem(
                  child: const Text("Remove random row"),
                  onTap: () {
                    final index = Random().nextInt(tableController.totalItems);
                    tableController.removeRowAt(index);
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}
