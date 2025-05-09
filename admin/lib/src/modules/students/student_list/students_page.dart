import 'dart:math';

import 'package:admin/src/modules/common/file_upload/file_upload_component.dart';
import 'package:admin/src/modules/students/student_list/students_bloc.dart';
import 'package:admin/src/modules/students/student_details/students_details_widget.dart';
import 'package:admin/src/navigation/app_router.dart';
import 'package:domain/domain.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

@RoutePage()
class StudentsPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  StudentsPage({super.key});

  final tableController = PagedDataTableController<String, StudentInfo>();

  //

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: BlocBuilder<StudentsBloc, StudentsState>(
          builder: (context, state) {
            return state.maybeWhen(
              empty: (schoolId) => FileUploadComponent(
                uploadUrl: "students",
                method: 'students',
                schoolId: schoolId,
              ),
              orElse: () => LayoutBuilder(
                builder:  (context, constraints) {
                  final isMobile = constraints.maxWidth < 600;
                  return PagedDataTableTheme(
                    data: PagedDataTableThemeData(
                      rowHeight: 80,
                      selectedRow:
                          context.theme.colorScheme.primary.withValues(alpha: 0.2),

                      // rowColor: (index) => index.isEven ? Colors.purple[50] : null,
                    ),
                    child: PagedDataTable<String, StudentInfo>(
                      controller: tableController,
                      initialPageSize: PagingConstants.itemsPerPage,
                      configuration: PagedDataTableConfiguration(),
                      pageSizes: isMobile
                          ? [5, 10, 15]
                          : PagingConstants.perPages,
                      fetcher: (pageSize, sortModel, filterModel, pageToken) async {
                        context.read<StudentsBloc>().add(
                              StudentsEvent.getStudents(
                                pageSize,
                                pageToken ?? "1",
                                filterModel["Student_Name"],
                                sortModel?.fieldName,
                                true,
                              ),
                            );

                        final newState =
                            await context.read<StudentsBloc>().stream.firstWhere(
                                  (state) => state.maybeWhen(
                                      loaded: (_) => true,
                                      error: (_) => true,
                                      orElse: () => false),
                                );

                        return newState.maybeWhen(
                          loaded: (data) => (data.items, data.nextPageToken),
                          error: (message) => (List<StudentInfo>.empty(), null),
                          orElse: () => (List<StudentInfo>.empty(), null),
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
                                  logD(
                                      "Add Student Clicked. ${context.router.stack}");
                                  logD(
                                      "Add Student Clicked. ${context.tabsRouter.stack}");
                                  // context.router.navigate(AddStudentFormRoute());
                                  context.pushRoute(AddStudentFormRoute());
                                  // context
                                  //     .innerRouterOf<StackRouter>(StudentsRoute.name)
                                  //     ?.navigate(AddStudentFormRoute());
                                },
                                child: Text("+ Add student"),
                              ),
                            ),
                            SizedBox(
                              width: 8,
                            ),
                            Flexible(
                              child: ElevatedButton(
                                onPressed: () {},
                                child: Text("Upload Students Data",
                                    style: TextStyle().buttonLabelStyle(context),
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
                                    debugPrint(
                                        tableController.selectedRows.toString());
                                    debugPrint(
                                        tableController.selectedItems.toString());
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
                          id: "Student_Name",
                          chipFormatter: (value) => 'Student Name has "$value"',
                          name: "Student Name",
                        ),
                        DropdownTableFilter<Gender>(
                          items: Gender.values
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e.name)))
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
                          firstDate:
                              DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now(),
                          formatter: (range) =>
                              "${range.start.format("MMM dd yyyy")} - ${range.end.format("MMM dd yyyy")}",
                        ),
                      ],
                      // fixedColumnCount: 2,
                      columns: [
                        RowSelectorColumn(),
                        TableColumn(
                          title: const Text("Student Name"),
                          cellBuilder: (context, item, index) => GestureDetector(
                            onTap: () {
                              logD("Tap on Student Name ${item.fullName}");
                              openCustomSettings(context, item);
                            },
                            child: Text(item.fullName),
                          ),

                          // getter: (item, index) => item.fullName,
                          // fieldLabel: "Student Name",
                          // setter: (item, newValue, index) async {
                          //   await Future.delayed(const Duration(seconds: 1));
                          //   //item.fullName = newValue;
                          //   return true;
                          // },
                          sortable: true,
                          id: "Student_Name",
                          size: const RemainingColumnSize(),

                          //size: const FractionalColumnSize(.3),
                        ),
                        TableColumn(
                          sortable: true,
                          format: AlignColumnFormat(alignment: Alignment.center),
                          title: const Text("Grade/Class"),
                          cellBuilder: (context, item, index) => Text(item.grade),
                          id: "Grade_Class",
                          //  size: const RemainingColumnSize(),
                          // size: const RemainingColumnSize()
                        ),
                        TableColumn(
                          sortable: true,
                          format: AlignColumnFormat(alignment: Alignment.center),
                          title: const Text("Roll Number"),
                          cellBuilder: (context, item, index) =>
                              Text(item.id.toString()),
                          // size: const FractionalColumnSize(.08),
                          id: "Student_roll_number",
                          //size: const RemainingColumnSize(),
                          // size: const FixedColumnSize(120),
                        ),
                        TableColumn(
                          sortable: true,
                          format:
                              AlignColumnFormat(alignment: Alignment.centerLeft),
                          title: const Text("Primary Parent/Guardian"),
                          cellBuilder: (context, item, index) => SizedBox(
                            height: 50,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.firstParent?.fullName ?? ""),
                                Text(item.firstParent?.phoneNumber ?? ""),
                                Text(item.firstParent?.email ?? ""),
                              ],
                            ),
                          ),
                          // size: const FractionalColumnSize(.08),
                          id: "primary_parent_guardian",
                          size: const RemainingColumnSize(),
                          // size: const FixedColumnSize(120),
                        ),
                        TableColumn(
                          sortable: true,
                          format:
                              AlignColumnFormat(alignment: Alignment.centerLeft),
                          title: const Text("Routes"),
                          cellBuilder: (context, item, index) =>
                              Text(item.studentRoute?.name ?? ""),
                          // size: const FractionalColumnSize(.08),
                          id: "Student_routes",
                          size: const RemainingColumnSize(),
                          // size: const FixedColumnSize(120),
                        ),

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
                                  tableController.removeRow(item);
                                  context
                                      .read<StudentsBloc>()
                                      .add(StudentsEvent.deleteStudent(item.id));
                                },
                              ),
                            ],
                          ),
                          title: Text("Actions"),
                          size: const FractionalColumnSize(.1),
                        ),
                        // TableColumn(
                        //   cellBuilder: (context, item, rowIndex) => Row(
                        //     mainAxisSize: MainAxisSize.min,
                        //     children: [
                        //       IconButton(onPressed: () {}, icon: Icon(Icons.edit)),
                        //       IconButton(
                        //           onPressed: () => tableController.removeRow(item),
                        //           icon: Icon(Icons.delete))
                        //     ],
                        //   ),
                        //   title: Text(""),
                        //   size: const FractionalColumnSize(.15),
                        //   //  size: const RemainingColumnSize(),
                        // ),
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
              ),
            );
          },
        ),
      ),
    );
  }

  void openCustomSettings(BuildContext context, StudentInfo student) {
    showModalBottomSheet(
      constraints: BoxConstraints.tightFor(
        width: MediaQuery.of(context).size.width * 0.8,
        // height: MediaQuery.of(context).size.height * 0.7,
      ),
      // backgroundColor: context.theme.colorScheme.surface,
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StudentsDetailsWidget(student: student);
      },
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<StudentsBloc>(param1: null)
        ..add(StudentsEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
