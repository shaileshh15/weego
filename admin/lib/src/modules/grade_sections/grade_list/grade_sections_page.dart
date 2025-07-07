import 'dart:math';

import 'package:admin/src/modules/common/file_upload/file_upload_component.dart';
import 'package:admin/src/modules/common/file_upload/widget_ext.dart';
import 'package:admin/src/modules/grade_sections/grade_list/grade_section_bloc.dart';
import 'package:admin/src/modules/rides/rides_bottom_sheet/ride_detail_page.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

@RoutePage()
class GradeSectionsPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  GradeSectionsPage({super.key});

  final tableController = PagedDataTableController<String, Grade>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocBuilder<GradeSectionBloc, GradeSectionState>(
          builder: (context, state) {
            return switch (state) {
              GradeSectionStateEmpty(schoolId: final schoolId) =>
                buildFileUploadComponent(context, schoolId),
              GradeSectionStateLoaded(
                grades: final grades,
                schoolId: final schoolId
              ) =>
                _buildGradeTable(
                  context,
                  grades,
                  schoolId,
                ),
              _ => _buildGradeTable(
                  context,
                  PaginatedList(items: []),
                  0,
                ),
            };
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
      create: (context) => GetIt.instance.get<GradeSectionBloc>(param1: null)
        ..add(GradeSectionEvent.started()),
      child: this, // this as the child Important!
    );
  }

  Widget _buildGradeTable(
      BuildContext context, PaginatedList<Grade> grades, int? schoolId) {
    return PagedDataTableTheme(
      data: PagedDataTableThemeData(
        selectedRow: context.theme.colorScheme.primary.withValues(alpha: 0.2),
      ),
      child: PagedDataTable<String, Grade>(
        controller: tableController,
        initialPageSize: PagingConstants.itemsPerPage,
        configuration: const PagedDataTableConfiguration(),
        pageSizes: PagingConstants.perPages,
        fetcher: (pageSize, sortModel, filterModel, pageToken) async {
          context.read<GradeSectionBloc>().add(
                GradeSectionEvent.getGrades(
                  pageSize,
                  pageToken ?? "1",
                  filterModel["DateRange"]?.start,
                  sortModel?.fieldName,
                  true,
                ),
              );
          final newState =
              await context.read<GradeSectionBloc>().stream.firstWhere(
                    (state) => switch (state) {
                      GradeSectionStateLoaded _ => true,
                      GradeSectionStateError _ => true,
                      _ => false,
                    },
                  );
          return switch (newState) {
            GradeSectionStateLoaded(
              :final PaginatedList<Grade> grades,
              :final int? schoolId
            ) =>
              (grades.items, grades.nextPageToken),
            GradeSectionStateError(:final String message) => (
                List<Grade>.empty(),
                null
              ),
            _ => (List<Grade>.empty(), null),
          };
        },
        filterBarChild: topBarWidget(context, schoolId),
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
            title: const Text("Grade"),
            cellBuilder: (context, item, index) => GestureDetector(
              onTap: () {
                logD("Tap on Driver Name ${item.grade}");
                // openCustomSettings(context, item);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.grade.toString()),
                  // Text(item.phoneNumber.toString()),
                  // Text(item.email.toString()),
                ],
              ),
            ),
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            sortable: true,
            id: "Grade",
            size: const RemainingColumnSize(),
            //size: const FractionalColumnSize(.3),
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Section"),
            cellBuilder: (context, item, index) => Text(item.section),
            id: "section",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Label"),
            cellBuilder: (context, item, index) => Text(item.label.toString()),
            id: "label",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Schedule Name"),
            cellBuilder: (context, item, index) =>
                Text(item.schedule?.name ?? ""),
            id: "schedule_name",
            size: const RemainingColumnSize(),
            // size: const RemainingColumnSize()
          ),
          TableColumn(
            sortable: true,
            format: AlignColumnFormat(alignment: Alignment.centerLeft),
            title: const Text("Total Students"),
            cellBuilder: (context, item, index) =>
                Text(item.scheduleName.toString() ?? ""),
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
        ],
      ),
    );
  }

  Flexible topBarWidget(BuildContext context, int? schoolId,
      {bool isEmpty = false}) {
    return Flexible(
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
              child: Text("+ Add Grade"),
            ),
          ),
          SizedBox(
            width: 8,
          ),
          Flexible(
            child: ElevatedButton(
              onPressed: () {
                openFileUploadDialog(
                    context, "grades", "grades", schoolId ?? 0);
              },
              child: Text("Upload Grade Data",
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

  Widget buildFileUploadComponent(BuildContext context, int? schoolId) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            topBarWidget(context, schoolId, isEmpty: true),
          ],
        ),
        FileUploadComponent(
          uploadUrl: "GradeSection",
          method: 'GradeSection',
          schoolId: schoolId,
        ),
      ],
    );
  }
}
