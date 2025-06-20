import 'dart:math';

import 'package:admin/src/modules/common/dropdown/custom_dropdown.dart';
import 'package:admin/src/modules/rides/rides_bloc.dart';
import 'package:admin/src/modules/rides/rides_bottom_sheet/ride_detail_page.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

import '../../navigation/app_router.dart';
import '../common/date_range_picker/date_range_picker_widget.dart';

@RoutePage()
class RidesPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  RidesPage({super.key});

  final tableController = PagedDataTableController<String, Trip>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: PagedDataTableTheme(
          data: PagedDataTableThemeData(
            selectedRow:
                context.theme.colorScheme.primary.withValues(alpha: 0.2),

            // rowColor: (index) => index.isEven ? Colors.purple[50] : null,
          ),
          child: PagedDataTable<String, Trip>(
            controller: tableController,
            initialPageSize: PagingConstants.itemsPerPage,
            configuration: const PagedDataTableConfiguration(),
            pageSizes: PagingConstants.perPages,
            fetcher: (pageSize, sortModel, filterModel, pageToken) async {
              context.read<RidesBloc>().add(
                    RidesEvent.fetchAllRides(
                      pageSize,
                      pageToken ?? "1",
                      filterModel["statusFilter"],
                      sortModel?.fieldName,
                      true,
                    ),
                  );

              final newState =
                  await context.read<RidesBloc>().stream.firstWhere(
                        (state) => switch (state) {
                          Loaded() => true,
                          Error() => true,
                          Empty() => true,
                          _ => false,
                        },
                      );

              return switch (newState) {
                Loaded(:final PaginatedList<Trip> rides) => (
                    rides.items,
                    rides.nextPageToken
                  ),
                Error(message: _) => (List<Trip>.empty(), null),
                Empty _ => (List<Trip>.empty(), null),
                _ => (List<Trip>.empty(), null),
              };
            },
            filterBarChild: Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Spacer(),
                  Flexible(child: CustomDateRangePickerWidget(
                    onRangeSelected: (dateRange) {
                      tableController.setFilter(
                        'dateRangeFilter',
                        dateRange,
                      );
                    },
                  )),
                  SizedBox(
                    width: 8,
                  ),
                  Flexible(
                    child: CustomDropdown<Status>(
                      items: [
                        Status.scheduled,
                        Status.started,
                        Status.ended,
                        Status.cancelled
                      ],
                      hint: 'Select status',
                      label: 'Status',
                      isRequired: false,
                      itemLabelGenerator: (item) => item.name.toTitleCase,
                      onChanged: (selectedItem) {
                        if (selectedItem != null) {
                          tableController.setFilter(
                              'statusFilter', selectedItem);
                        }
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a status';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(
                    width: 8,
                  ),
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
                          final index =
                              Random().nextInt(tableController.totalItems);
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
                          tableController
                              .removeRowAt(tableController.totalItems - 1);
                        },
                      ),
                      PopupMenuItem(
                        child: const Text("Remove random row"),
                        onTap: () {
                          final index =
                              Random().nextInt(tableController.totalItems);
                          tableController.removeRowAt(index);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            filters: [
              DropdownTableFilter<String>(
                items: ["scheduled", "started", "ended", "cancelled"]
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e.toTitleCase)))
                    .toList(growable: false),
                chipFormatter: (value) => 'Status is ${value.toTitleCase}',
                id: "statusFilter",
                name: "Status",
              ),
              DateRangePickerTableFilter(
                id: "dateRangeFilter",
                name: "DateRange picker",
                chipFormatter: (date) =>
                    "Date is ${date.start.format("MMM dd yyyy")} - ${date.end.format("MMM dd yyyy")}",
                initialValue: null,
                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                lastDate: DateTime.now(),
                formatter: (range) =>
                    "${range.start.format("MMM dd yyyy")} - ${range.end.format("MMM dd yyyy")}",
                initialEntryMode: DatePickerEntryMode.inputOnly,
              ),
            ],
            columns: [
              RowSelectorColumn(),
              TableColumn(
                title: const Text("ID"),
                cellBuilder: (context, item, index) => GestureDetector(
                  onTap: () {
                    context.router.navigate(RideDetailRoute(rideId: item.id));
                    // openCustomSettings(context, item.id);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.id.toString()),
                      Text(item.route?.id.toString() ?? ""),
                    ],
                  ),
                ),
                sortable: true,
                id: "Student_Name",
                size: const RemainingColumnSize(),

                //size: const FractionalColumnSize(.3),
              ),
              TableColumn(
                sortable: true,
                format: AlignColumnFormat(alignment: Alignment.center),
                title: const Text("Date"),
                cellBuilder: (context, item, index) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.scheduledAt?.format("ddd, MMM dd yyyy") ?? ""),
                    Text(item.route?.id.toString() ?? ""),
                  ],
                ),
                // size: const FractionalColumnSize(.08),
                id: "ride_date",
                size: const RemainingColumnSize(),
                // size: const FixedColumnSize(120),
              ),
              TableColumn(
                sortable: true,
                format: AlignColumnFormat(alignment: Alignment.centerLeft),
                title: const Text("Start/End"),
                cellBuilder: (context, item, index) => Column(
                  spacing: 4,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Assets.icons.rides.svg(
                              width: 16,
                              height: 16,
                              colorFilter: ColorFilter.mode(
                                  Colors.green, BlendMode.srcIn)),
                          Text(item.startedAt?.format("hh:mm a") ?? ""),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Row(
                        children: [
                          Assets.icons.rides.svg(
                              width: 16,
                              height: 16,
                              colorFilter: ColorFilter.mode(
                                  Colors.red, BlendMode.srcIn)),
                          Text(item.endedAt?.format("hh:mm a") ?? ""),
                        ],
                      ),
                    )
                  ],
                ),
                id: "startAt",
                size: const FractionalColumnSize(.15),
                // size: const RemainingColumnSize()
              ),
              TableColumn(
                sortable: true,
                format: AlignColumnFormat(alignment: Alignment.centerLeft),
                title: const Text("Status"),
                cellBuilder: (context, item, index) =>
                    Text(item.status.toTitleCase),
                id: "status",
                size: const FractionalColumnSize(.1),
                // size: const RemainingColumnSize()
              ),
              TableColumn(
                sortable: true,
                format: AlignColumnFormat(alignment: Alignment.centerLeft),
                title: const Text("Driver"),
                cellBuilder: (context, item, index) =>
                    Text(item.driver?.fullName ?? ""),
                id: "driver_name",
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
                    Text(item.route?.totalDurationText ?? ""),
                    Text(item.route?.totalDistanceText ?? ""),
                  ],
                ),
                id: "duration",
                size: const FractionalColumnSize(.1),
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
                size: const FractionalColumnSize(.1),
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
                        context.router
                            .navigate(RideDetailRoute(rideId: item.id));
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
                title: Text(""),
                size: const FractionalColumnSize(.06),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<RidesBloc>(param1: null)
        ..add(RidesEvent.started()),
      child: this, // this as the child Important!
    );
  }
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
