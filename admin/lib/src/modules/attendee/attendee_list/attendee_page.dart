import 'dart:math';

import 'package:admin/src/modules/common/file_upload/widget_ext.dart';
import 'package:admin/src/navigation/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

import '../../common/file_upload/file_upload_component.dart';
import '../../rides/rides_bottom_sheet/ride_detail_page.dart';
import 'attendee_bloc.dart';

@RoutePage()
class AttendeePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  AttendeePage({super.key});

  final tableController = PagedDataTableController<String, Attendee>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocBuilder<AttendeeBloc, AttendeeState>(
          builder: (context, state) {
            return switch (state) {
              AttendeeStateEmpty(:final int? schoolId) =>
                buildFileUploadComponent(context, schoolId),
              AttendeeStateLoaded(
                :final PaginatedList<Attendee> attendees,
                :final int? schoolId
              ) =>
                _buildAttendeeTable(context, attendees, schoolId),
              _ => _buildAttendeeTable(context, PaginatedList(items: []), null),
            };
          },
        ),
      ),
    );
  }

  Widget buildFileUploadComponent(BuildContext context, int? schoolId) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            topBarWidget(
              context,
              schoolId,
              isEmpty: true,
            ),
          ],
        ),
        FileUploadComponent(
          uploadUrl: "attendees",
          method: 'attendees',
          schoolId: schoolId,
        ),
      ],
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
      create: (context) => GetIt.instance.get<AttendeeBloc>(param1: null)
        ..add(AttendeeEvent.started()),
      child: this, // this as the child Important!
    );
  }

  Widget _buildAttendeeTable(
      BuildContext context, PaginatedList<Attendee> attendees, int? schoolId) {
    return PagedDataTableTheme(
      data: PagedDataTableThemeData(
        selectedRow: context.theme.colorScheme.primary.withValues(alpha: 0.2),
      ),
      child: PagedDataTable<String, Attendee>(
        controller: tableController,
        initialPageSize: PagingConstants.itemsPerPage,
        configuration: const PagedDataTableConfiguration(),
        pageSizes: PagingConstants.perPages,
        fetcher: (pageSize, sortModel, filterModel, pageToken) async {
          context.read<AttendeeBloc>().add(
                AttendeeEvent.getAttendees(
                  pageSize,
                  pageToken ?? "1",
                  filterModel["Driver_Name"]?.start,
                  filterModel["withoutRoute"] ?? BooleanEnum.False.name,
                  sortModel?.fieldName,
                  true,
                ),
              );

          final AttendeeState newState = await context.read<AttendeeBloc>().stream.firstWhere(
            (state) {
              return switch (state) {
                AttendeeStateLoaded _ => true,
                AttendeeStateError _ => true,
                _ => false
              };
            },
          );
          return switch (newState) {
            AttendeeStateLoaded(
              :final PaginatedList<Attendee> attendees,
              :final int? schoolId
            ) =>
              (attendees.items, attendees.nextPageToken),
            AttendeeStateError(:final String message) => (
                List<Attendee>.empty(),
                null
              ),
            _ => (List<Attendee>.empty(), null),
          };
        },
        filterBarChild: topBarWidget(context, schoolId, isEmpty: false),
        filters: [
          TextTableFilter(
            id: "Driver_Name",
            chipFormatter: (value) => 'Driver Name has "$value"',
            name: "Driver Name",
          ),
          DropdownTableFilter<String>(
            id: "withoutRoute",
            items: BooleanEnum.values.map((e) {
              return DropdownMenuItem(
                value: e.name,
                child: Text(e.name),
              );
            }).toList(),
            chipFormatter: (value) => 'Without Route has "$value"',
            name: "Vehicle Route",
            initialValue: BooleanEnum.False.name,
          )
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
            id: "attendee_id",
            // size: const RemainingColumnSize(),

            size: const FractionalColumnSize(.1),
          ),
          TableColumn(
            title: const Text("Name"),
            cellBuilder: (context, item, index) => GestureDetector(
              onTap: () {
                logD("Tap on Attendee Name ${item.fullName}");
                // openCustomSettings(context, item);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.fullName),
                  // Text(item.phoneNumber.toString()),
                  // Text(item.email.toString()),
                ],
              ),
            ),
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            sortable: true,
            id: "attendee_name",
            size: const RemainingColumnSize(),
            //size: const FractionalColumnSize(.3),
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Email"),
            cellBuilder: (context, item, index) => Text(item.email),
            id: "attendee_email",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Phone Number"),
            cellBuilder: (context, item, index) =>
                Text(item.phoneNumber.toString()),
            id: "label",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Pan Card"),
            cellBuilder: (context, item, index) => Text(item.panNumber),
            id: "schedule_name",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Aadhar Card"),
            cellBuilder: (context, item, index) => Text(item.aadharNumber),
            id: "total_students",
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
                  child: const Text("Edit"),
                  onTap: ()  async {
                    final bool? refresh = await context.pushRoute(AddAttendeeRoute(attendee: item));
                    if (refresh == true) {
                      tableController.refresh(fromStart: true);
                    }
                  },
                ),
                PopupMenuItem(
                  child: Text("Delete",
                      style: TextStyle().errorLabelStyle(context)),
                  onTap: () {
                    // final index =
                    //     Random().nextInt(tableController.totalItems);
                    logD("row Index $rowIndex");
                    tableController.removeRowAt(rowIndex);
                    context
                        .read<AttendeeBloc>()
                        .add(AttendeeEvent.deleteAttendee(
                          item.id,
                        ));

                   //
                  },
                ),
              ],
            ),
            title: Text("Actions"),
            size: const FractionalColumnSize(.1),
          ),
        ],
      ),
    );
  }

  Widget topBarWidget(BuildContext context, int? schoolId,
      {bool isEmpty = false}) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Spacer(),
          Flexible(
            child: OutlinedButton(
              onPressed: () async {
                final bool? refresh = await context.pushRoute<bool>(AddAttendeeRoute());
                if (refresh == true) {
                  tableController.refresh(fromStart: true);
                }
              },
              child: Text("+ Add Attendee"),
            ),
          ),
          SizedBox(
            width: 8,
          ),
          Flexible(
            child: ElevatedButton(
              onPressed: () {
                openFileUploadDialog(
                    context, "attendees", "attendees", schoolId ?? 0);
              },
              child: Text("Upload Attendee Data",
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
