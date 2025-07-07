// import 'package:admin/src/modules/common/paged_data/paged_data_bloc.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:paged_datatable/paged_datatable.dart';
//
// class PagedDataWidget<K, T> extends StatelessWidget {
//   const PagedDataWidget({super.key,});
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => PagedDataBloc<T>(
//         fetcher: (pageSize, sortModel, filterModel, pageToken) async {
//           // Implement your data fetching logic here
//           // Return a tuple: (List<T>, String?)
//         },
//       ),
//       child: BlocBuilder<PagedDataBloc<T>, PagedDataState>(
//           builder: (context, state) {
//             return PagedDataTable<String, T>(
//               fetcher: (pageSize, sortModel, filterModel, pageToken) async {
//                 context.read<PagedDataBloc<T>>().add(
//                   LoadPagedData(
//                     pageSize: pageSize,
//                     pageToken: pageToken,
//                     sortModel: sortModel,
//                     filterModel: filterModel,
//                   ),
//                 );
//
//                 final newState =
//                 await context
//                     .read<PagedDataBloc<T>>()
//                     .stream
//                     .firstWhere(
//                       (state) =>
//                   state is PagedDataLoaded<T> || state is PagedDataError,
//                 );
//
//                 if (newState is PagedDataLoaded<T>) {
//                   return (newState.data, newState.nextPageToken);
//                 } else if (newState is PagedDataError) {
//                   throw Exception(newState.message);
//                 } else {
//                   return (List<T>.empty(), null);
//                 }
//               },
//               columns: [
//                 RowSelectorColumn(),
//                 TableColumn(
//                   title: const Text("ID"),
//                   cellBuilder: (context, item, index) =>
//                       Text(item.id.toString()),
//                   size: const FractionalColumnSize(.08),
//                   id: "Student_ID",
//                   // size: const FixedColumnSize(120),
//                 ),
//                 TableColumn(
//                   title: const Text("Student Name"),
//                   cellBuilder: (context, item, index) =>
//                       Text(item.fullName),
//                   sortable: true,
//                   id: "Student_Name",
//                   size: const FractionalColumnSize(.2),
//                 ),
//                 TableColumn(
//                   title: const Text("Grade/Class"),
//                   cellBuilder: (context, item, index) => Text(item.grade),
//                   id: "Grade_Class",
//                   size: const FractionalColumnSize(.1),
//                 ),
//                 // DropdownTableColumn(
//                 //   title: const Text("Grade/Class"),
//                 //   // cellBuilder: (context, item, index) => Text(item.isEnabled ? "Yes" : "No"),
//                 //   items: const <DropdownMenuItem<bool>>[
//                 //     DropdownMenuItem(value: true, child: Text("Yes")),
//                 //     DropdownMenuItem(value: false, child: Text("No")),
//                 //   ],
//                 //   size: const FixedColumnSize(100),
//                 //   getter: (item, index) => item.isEnabled,
//                 //   setter: (item, newValue, index) async {
//                 //     await Future.delayed(const Duration(seconds: 2));
//                 //     item.isEnabled = newValue;
//                 //     return true;
//                 //   },
//                 // ),
//                 TableColumn(
//                   title: const Text("Parent Name"),
//                   cellBuilder: (context, item, index) => Text(item.parents
//                       .firstOrDefault(defaultValue: Parents())
//                       ?.fullName ??
//                       ""),
//                   sortable: true,
//                   id: "parentName",
//                   size: const FractionalColumnSize(.15),
//                 ),
//                 TextTableColumn(
//                   title: const Text("Parent Mobile No"),
//                   format: const NumericColumnFormat(),
//                   id: "parentMobileNo",
//                   size: const RemainingColumnSize(),
//                   getter: (item, index) =>
//                   item.parents
//                       .firstOrDefault(defaultValue: Parents())
//                       ?.phoneNumber ??
//                       "".toString(),
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                   setter: (item, newValue, index) async {
//                     // await Future.delayed(const Duration(seconds: 2));
//                     // item.number = int.parse(newValue);
//                     return true;
//                   },
//                   // getter: (item, index) => item.content,
//                   // fieldLabel: "Parent Mobile No",
//                   // setter: (item, newValue, index) async {
//                   //   await Future.delayed(const Duration(seconds: 2));
//                   //   item.content = newValue;
//                   //   return true;
//                   // },
//                 ),
//                 TextTableColumn(
//                   title: const Text("Area"),
//                   format: const NumericColumnFormat(),
//                   // cellBuilder: (context, item, index) => Text(item.number.toString()),
//                   // size: const MaxColumnSize(
//                   //     FixedColumnSize(100), FractionalColumnSize(.1)),
//                   size: const RemainingColumnSize(),
//                   getter: (item, index) =>
//                   item.parents
//                       .firstOrDefault(defaultValue: Parents())
//                       ?.phoneNumber ??
//                       "".toString(),
//                   inputFormatters: [
//                     FilteringTextInputFormatter.singleLineFormatter
//                   ],
//                   setter: (item, newValue, index) async {
//                     // await Future.delayed(const Duration(seconds: 2));
//                     // item.number = int.parse(newValue);
//                     return true;
//                   },
//                 ),
//                 TableColumn(
//                   cellBuilder: (context, item, rowIndex) => PopupMenuButton(
//                     icon: const Icon(Icons.more_vert_outlined),
//                     itemBuilder: (context) => <PopupMenuEntry>[
//                       PopupMenuItem(
//                         child: const Text("Edit"),
//                         onTap: () {
//                           // debugPrint(tableController.selectedRows.toString());
//                           // debugPrint(tableController.selectedItems.toString());
//                         },
//                       ),
//                       PopupMenuItem(
//                         child: Text("Delete",
//                             style: TextStyle().errorLabelStyle(context)),
//                         onTap: () {
//                           // final index =
//                           //     Random().nextInt(tableController.totalItems);
//                           tableController.removeRow(item);
//                         },
//                       ),
//                     ],
//                   ),
//                   title: Text("Actions"),
//                   size: const FractionalColumnSize(.1),
//                 ),
//               ],
//             );
//           }),
//     );
//   }
// }
