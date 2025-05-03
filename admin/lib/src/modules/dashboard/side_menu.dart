//
//
// import 'package:admin/src/navigation/app_router.dart';
// import 'package:auto_route/auto_route.dart';
// import 'package:flutter/material.dart';
// import 'package:shared/shared.dart';
// import 'package:sidebarx/sidebarx.dart';
//
// class ExampleSidebarX extends StatelessWidget {
//   const ExampleSidebarX({
//     Key? key,
//     required SidebarXController controller,
//   })  : _controller = controller,
//         super(key: key);
//
//   final SidebarXController _controller;
//
//   @override
//   Widget build(BuildContext context) {
//     return SidebarX(
//       controller: _controller,
//       theme: SidebarXTheme(
//         margin: const EdgeInsets.all(10),
//         // decoration: BoxDecoration(
//         //   color: scaffoldBackgroundColor,
//         //   // borderRadius: BorderRadius.circular(20),
//         // ),
//         hoverColor: context.theme.scaffoldBackgroundColor,
//         textStyle: TextStyle(color: Colors.black87.withOpacity(0.7)),
//         selectedTextStyle: const TextStyle(color: Colors.orange),
//         hoverTextStyle: const TextStyle(
//           color: Colors.orange,
//           fontWeight: FontWeight.w500,
//         ),
//         itemTextPadding: const EdgeInsets.all(5),
//         selectedItemTextPadding: const EdgeInsets.all( 5),
//         // itemDecoration: BoxDecoration(
//         //   borderRadius: BorderRadius.circular(25),
//         //   border: Border.all(color: canvasColor),
//         // ),
//         selectedItemDecoration: BoxDecoration(
//
//           borderRadius: BorderRadius.circular(8),
//           // border: Border.all(
//           //   color: actionColor.withOpacity(0.37),
//           // ),
//           gradient: LinearGradient(
//             colors: [Colors.white, context.theme.canvasColor],
//           ),
//           // boxShadow: [
//           //   BoxShadow(
//           //     color: Colors.black.withOpacity(0.28),
//           //     blurRadius: 30,
//           //   )
//           // ],
//         ),
//         iconTheme: IconThemeData(
//           color: Colors.black87.withOpacity(0.7),
//           size: 20,
//         ),
//         selectedIconTheme: const IconThemeData(
//           color: Colors.orange,
//           size: 25,
//
//         ),
//       ),
//       extendedTheme: SidebarXTheme(
//         padding: EdgeInsets.only(left: 20),
//         width: 300,
//         decoration: BoxDecoration(
//           color: context.theme.canvasColor,
//         ),
//       ),
//       footerDivider: Divider(color: Colors.white.withOpacity(0.3), height: 1),
//       headerBuilder: (context, extended) {
//         return SizedBox(
//           height: 100,
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Image.asset('assets/images/avatar.png'),
//           ),
//         );
//       },
//       items: [
//         SidebarXItem(
//           icon: Icons.home,
//           label: 'Home',
//           onTap: () {
//             context.navigateTo(HomeRoute());
//           },
//         ),
//         SidebarXItem(
//           icon: Icons.search,
//           label: 'Search',
//           onTap: () {
//             context.navigateTo(StudentsRoute());
//           }
//         ),
//         const SidebarXItem(
//           icon: Icons.people,
//           label: 'People',
//         ),
//         SidebarXItem(
//           icon: Icons.favorite,
//           label: 'Favorites',
//           selectable: false,
//           onTap: () => _showDisabledAlert(context),
//         ),
//         const SidebarXItem(
//           iconWidget: FlutterLogo(size: 20),
//           label: 'Flutter',
//         ),
//       ],
//     );
//   }
//
//   void _showDisabledAlert(BuildContext context) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text(
//           'Item disabled for selecting',
//           style: TextStyle(color: Colors.black),
//         ),
//         backgroundColor: Colors.white,
//       ),
//     );
//   }
// }
