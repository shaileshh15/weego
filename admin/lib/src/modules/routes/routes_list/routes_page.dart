import 'dart:math';

import 'package:admin/src/modules/rides/rides_bottom_sheet/ride_detail_page.dart';
import 'package:admin/src/navigation/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

import '../../common/file_upload/file_upload_component.dart';
import 'routes_bloc.dart';

@RoutePage()
class RoutesPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  RoutesPage({super.key});

  final tableController = PagedDataTableController<String, Routes>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocBuilder<RoutesBloc, RoutesState>(
          builder: (context, state) {
            return state.maybeWhen(
                empty: (schoolId) => Center(child: Text("No Routes found")),
                orElse: () => PagedDataTableTheme(
                      data: PagedDataTableThemeData(
                          selectedRow: context.theme.colorScheme.primary
                              .withValues(alpha: 0.2),
                          rowHeight: 80
                          // rowColor: (index) => index.isEven ? Colors.purple[50] : null,
                          ),
                      child: PagedDataTable<String, Routes>(
                        controller: tableController,
                        initialPageSize: PagingConstants.itemsPerPage,
                        configuration: const PagedDataTableConfiguration(),
                        pageSizes: PagingConstants.perPages,
                        fetcher: (pageSize, sortModel, filterModel,
                            pageToken) async {
                          context.read<RoutesBloc>().add(
                                RoutesEvent.getRoutes(
                                  pageSize,
                                  pageToken ?? "1",
                                  filterModel["DateRange"]?.start,
                                  sortModel?.fieldName,
                                  true,
                                ),
                              );

                          final newState = await context
                              .read<RoutesBloc>()
                              .stream
                              .firstWhere(
                                (state) => state.maybeWhen(
                                    loaded: (_) => true,
                                    error: (_) => true,
                                    orElse: () => false),
                              );

                          return newState.maybeWhen(
                            loaded: (data) => (data.items, data.nextPageToken),
                            error: (message) => (List<Routes>.empty(), null),
                            orElse: () => (List<Routes>.empty(), null),
                          );
                        },
                        filterBarChild: Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Spacer(),
                              Flexible(
                                child: OutlinedButton(
                                  onPressed: () {
                                    openCustomSettings(context, 0);
                                  },
                                  child: Text("+ Add Route"),
                                ),
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              Flexible(
                                child: ElevatedButton(
                                  onPressed: () {},
                                  child: Text("Upload Route Data",
                                      style:
                                          TextStyle().buttonLabelStyle(context),
                                      textAlign: TextAlign.center),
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
                                      debugPrint(tableController.selectedRows
                                          .toString());
                                      debugPrint(tableController.selectedItems
                                          .toString());
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Text("Select random row"),
                                    onTap: () {
                                      final index = Random()
                                          .nextInt(tableController.totalItems);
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
                                      tableController.removeRowAt(
                                          tableController.totalItems - 1);
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Text("Remove random row"),
                                    onTap: () {
                                      final index = Random()
                                          .nextInt(tableController.totalItems);
                                      tableController.removeRowAt(index);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        filters: [
                          TextTableFilter(
                            id: "Driver_Name",
                            chipFormatter: (value) =>
                                'Driver Name has "$value"',
                            name: "Driver Name",
                          ),
                          DropdownTableFilter<Gender>(
                            items: Gender.values
                                .map((e) => DropdownMenuItem(
                                    value: e, child: Text(e.name)))
                                .toList(growable: false),
                            chipFormatter: (value) =>
                                'Author is ${value.name.toLowerCase()}',
                            id: "authorGender",
                            name: "Author's Gender",
                          ),
                          // DateTimePickerTableFilter(
                          //   id: "1",
                          //   name: "Date picker",
                          //   chipFormatter: (date) => "Date is $date",
                          //   initialValue: DateTime.now(),
                          //   firstDate:
                          //       DateTime.now().subtract(const Duration(days: 30)),
                          //   lastDate: DateTime.now(),
                          //   dateFormat: DateFormat.yMd(),
                          // ),
                          DateRangePickerTableFilter(
                            id: "2",
                            name: "DateRange picker",
                            chipFormatter: (date) => "Date is $date",
                            initialValue: null,
                            firstDate: DateTime.now()
                                .subtract(const Duration(days: 30)),
                            lastDate: DateTime.now(),
                            formatter: (range) =>
                                "${range.start} - ${range.end}",
                          ),
                        ],
                        // fixedColumnCount: 2,
                        columns: [
                          RowSelectorColumn(),
                          TableColumn(
                            title: const Text("ID"),
                            cellBuilder: (context, item, index) =>
                                GestureDetector(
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
                            cellBuilder: (context, item, index) =>
                                GestureDetector(
                              onTap: () {
                                logD(
                                    "Tap on Driver Name ${item.driver?.fullName ?? ""}");
                                context.router.navigate(RouteDetailRoute(routeId: item.id));
                                //openCustomSettings(context, item.id);
                              },
                              child: Text(item.name.toString()),
                            ),
                            format: AlignColumnFormat(
                                alignment: Alignment.centerLeft),
                            sortable: true,
                            id: "Driver_Name",
                            size: const RemainingColumnSize(),
                            //size: const FractionalColumnSize(.3),
                          ),
                          // TableColumn(
                          //   sortable: true,
                          //   format: AlignColumnFormat(alignment: Alignment.center),
                          //   title: const Text("Date"),
                          //   cellBuilder: (context, item, index) => Column(
                          //     children: [
                          //       Text(item.date.format("DDD MMM dd, yyyy")),
                          //       Text(item.routeNumber),
                          //     ],
                          //   ),
                          //   // size: const FractionalColumnSize(.08),
                          //   id: "ride_date",
                          //   size: const RemainingColumnSize(),
                          //   // size: const FixedColumnSize(120),
                          // ),
                          TableColumn(
                            sortable: true,
                            format: AlignColumnFormat(
                                alignment: Alignment.centerLeft),
                            title: const Text("Start/End"),
                            cellBuilder: (context, item, index) =>
                                Text(item.scheduleName),
                            id: "license_number",
                            size: const RemainingColumnSize(),
                            // size: const RemainingColumnSize()
                          ),
                          TableColumn(
                            sortable: true,
                            format: AlignColumnFormat(
                                alignment: Alignment.centerLeft),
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
                            format: AlignColumnFormat(
                                alignment: Alignment.centerLeft),
                            title: const Text("Stops"),
                            cellBuilder: (context, item, index) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${item.totalStops.toString()} Stops'),
                                Text(
                                    '${item.totalStudents.toString()} Students'),
                              ],
                            ),
                            id: "stops",
                            size: const RemainingColumnSize(),
                            // size: const RemainingColumnSize()
                          ),
                          TableColumn(
                            sortable: true,
                            format: AlignColumnFormat(
                                alignment: Alignment.centerLeft),
                            title: const Text("Assign Bus"),
                            cellBuilder: (context, item, index) =>
                                Text(item.vehicle?.numberPlate ?? ""),
                            id: "assign_bus",
                            size: const RemainingColumnSize(),
                            // size: const RemainingColumnSize()
                          ),
                          TableColumn(
                            sortable: true,
                            format: AlignColumnFormat(
                                alignment: Alignment.centerLeft),
                            title: const Text("Assign Driver"),
                            cellBuilder: (context, item, index) =>
                                Text(item.driver?.fullName ?? ""),
                            id: "assign_driver",
                            size: const RemainingColumnSize(),
                            // size: const RemainingColumnSize()
                          ),
                          // TableColumn(
                          //   sortable: true,
                          //   format: AlignColumnFormat(alignment: Alignment.centerLeft),
                          //   title: const Text("Status"),
                          //   cellBuilder: (context, item, index) => Row(
                          //     children: [
                          //       item.isActive
                          //           ? Assets.icons.active.svg(
                          //               color: context.theme.colorScheme.primary,
                          //               width: 20,
                          //               height: 20,
                          //             )
                          //           : Assets.icons.inactive.svg(
                          //               color: context.theme.colorScheme.error,
                          //               width: 20,
                          //               height: 20,
                          //             ),
                          //       Text(item.duration.toString()),
                          //     ],
                          //   ),
                          //   id: "Duration",
                          //   size: const RemainingColumnSize(),
                          //   // size: const RemainingColumnSize()
                          // ),
                          // TableColumn(
                          //   sortable: true,
                          //   format: AlignColumnFormat(alignment: Alignment.centerLeft),
                          //   title: const Text("Duration"),
                          //   cellBuilder: (context, item, index) => Text(item.routeNumber),
                          //   id: "d",
                          //   size: const RemainingColumnSize(),
                          //   // size: const RemainingColumnSize()
                          // ),
                          // TableColumn(
                          //   sortable: true,
                          //   format: AlignColumnFormat(alignment: Alignment.centerLeft),
                          //   title: const Text("Stops"),
                          //   cellBuilder: (context, item, index) => Column(
                          //     children: [
                          //       Text('${item.stops.length.toString()} Stops'),
                          //       Text('${item.totalDrivers.toString()} Drivers'),
                          //     ],
                          //   ),
                          //   id: "stops",
                          //   size: const RemainingColumnSize(),
                          //   // size: const RemainingColumnSize()
                          // ),
                          // DropdownTableColumn(
                          //   title: const Text("Grade/Class"),
                          //   // cellBuilder: (context, item, index) => Text(item.isEnabled ? "Yes" : "No"),
                          //   items: const <DropdownMenuItem<bool>>[
                          //     DropdownMenuItem(value: true, child: Text("Yes")),
                          //     DropdownMenuItem(value: false, child: Text("No")),
                          //   ],
                          //   size: const FixedColumnSize(100),
                          //   getter: (item, index) => item.isEnabled,
                          //   setter: (item, newValue, index) async {
                          //     await Future.delayed(const Duration(seconds: 2));
                          //     item.isEnabled = newValue;
                          //     return true;
                          //   },
                          // ),
                          // TableColumn(
                          //   title: const Text("Parent Name"),
                          //   cellBuilder: (context, item, index) => Text(item.parents
                          //           .firstOrDefault(defaultValue: Parents())
                          //           ?.fullName ??
                          //       ""),
                          //   sortable: true,
                          //   id: "parentName",
                          //   size: const FractionalColumnSize(.15),
                          // ),
                          // TextTableColumn(
                          //   title: const Text("Parent Mobile No"),
                          //   format: const NumericColumnFormat(),
                          //   id: "parentMobileNo",
                          //   size: const RemainingColumnSize(),
                          //   getter: (item, index) =>
                          //       item.parents
                          //           .firstOrDefault(defaultValue: Parents())
                          //           ?.phoneNumber ??
                          //       "".toString(),
                          //   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          //   setter: (item, newValue, index) async {
                          //     // await Future.delayed(const Duration(seconds: 2));
                          //     // item.number = int.parse(newValue);
                          //     return true;
                          //   },
                          // getter: (item, index) => item.content,
                          // fieldLabel: "Parent Mobile No",
                          // setter: (item, newValue, index) async {
                          //   await Future.delayed(const Duration(seconds: 2));
                          //   item.content = newValue;
                          //   return true;
                          // },
                          // ),
                          // TextTableColumn(
                          //   title: const Text("Area"),
                          //   format: const NumericColumnFormat(),
                          //   // cellBuilder: (context, item, index) => Text(item.number.toString()),
                          //   // size: const MaxColumnSize(
                          //   //     FixedColumnSize(100), FractionalColumnSize(.1)),
                          //   size: const RemainingColumnSize(),
                          //   getter: (item, index) =>
                          //       item.parents
                          //           .firstOrDefault(defaultValue: Parents())
                          //           ?.phoneNumber ??
                          //       "".toString(),
                          //   inputFormatters: [
                          //     FilteringTextInputFormatter.singleLineFormatter
                          //   ],
                          //   setter: (item, newValue, index) async {
                          //     // await Future.delayed(const Duration(seconds: 2));
                          //     // item.number = int.parse(newValue);
                          //     return true;
                          //   },
                          // ),
                          TableColumn(
                            cellBuilder: (context, item, rowIndex) =>
                                PopupMenuButton(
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
                                      style:
                                          TextStyle().errorLabelStyle(context)),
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
                    ));
          },
        ),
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
      create: (context) => GetIt.instance.get<RoutesBloc>(param1: null)
        ..add(RoutesEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
