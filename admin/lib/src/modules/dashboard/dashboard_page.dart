import 'package:admin/src/modules/dashboard/dashboard_bloc.dart';
import 'package:admin/src/navigation/app_router.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';
import 'navigation_drawer.dart' as custom;

@RoutePage()
class DashboardPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const DashboardPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<DashboardBloc>(),
      child: this, // this as the child Important!
    );
  }

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      // list of your tab routes
      routes: [
        HomeRoute(),
        RidesRoute(),
        RoutesRoute(),
        DriversRoute(),
        StudentsRoute(),
        VehicleRoute(),
        GradeSectionsRoute(),
        AttendeeRoute(),
        ReportsRoute(),
        ConfigurationRoute(),
        QARoute(),
        SupportRoute(),
      ],
      transitionBuilder: (context, child, animation) {
        // add animation to our selected-tab page
        return FadeTransition(opacity: animation, child: child);
      },
      builder: (context, child) {
        // final tabsRouter = AutoTabsRouter.of(context);

        // [ScaffoldWithNavbar] is simple a widget that return a Scaffold
        // and set active route on BottomNavigationBar Tap
        return ScaffoldWithNavbar(context.tabsRouter, child);
      },
    );
  }
}

class ScaffoldWithNavbar extends StatelessWidget with LogMixin {
  ScaffoldWithNavbar(this.tabsRouter, this.child, {super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TabsRouter tabsRouter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;
    //tabsRouter.setActiveIndex(1);
    return Scaffold(
      key: _scaffoldKey,
      // Only show drawer on mobile
      appBar: !isDesktop
          ? AppBar(
              leading: AutoLeadingButton(),
            )
          : null,
      drawer:
          isDesktop ? null : custom.NavigationDrawer(tabsRouter: tabsRouter),
      body: Row(
        children: [
          // Show extended drawer on desktop
          if (isDesktop)
            custom.ExtendedNavigationDrawer(tabsRouter: tabsRouter),

          // Main content area
          Expanded(
            child: Column(
              children: [
                // App Bar
                if (isDesktop) ...[
                  Container(
                    height: 80,
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!isDesktop)
                          IconButton(
                            icon: Icon(Icons.menu),
                            onPressed: () {
                              Scaffold.of(context).openDrawer();
                            },
                          ),
                        BlocBuilder<DashboardBloc, DashboardState>(
                          builder: (context, state) {
                            return Text(
                              state.maybeMap(
                                  initial: (navState) => navState.selectedPage,
                                  orElse: () => ""),
                              style: TextStyle().titleFontStyle(context,
                                  fontWeight: FontWeight.normal, fontSize: 25),
                            );
                          },
                        ),
                        SizedBox(width: 10.w),
                        BlocBuilder<DashboardBloc, DashboardState>(
                          builder: (context, state) {
                            return buildPathBreadcrumbs(context);
                          },
                        ),
                        Spacer(),
                        Flexible(
                          child: TextField(
                            decoration: InputDecoration(
                              border: InputBorder.none, // Remove underline
                              hintText: "Search anything", // Add prompt text
                              prefixIcon: Icon(Icons.search),
                              hintStyle: TextStyle(
                                fontSize: 17,
                                color: Colors.grey.withValues(alpha: 0.8),
                              ),
                            ),
                            style: TextStyle(
                                color: context.theme.colorScheme.onSurface),
                          ),
                        ),
                        SizedBox(width: 16),
                        Stack(
                          children: [
                            IconButton(
                              icon: Icon(Icons.notifications_outlined),
                              onPressed: () {},
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                height: 8,
                                width: 8,
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 16),
                        CircleAvatar(
                          radius: 18,
                          child: Assets.icons.avatar.svg(),
                        ),
                        PopupMenuButton(
                          color: context.theme.colorScheme.surface,
                          offset: Offset(-15, 40),
                          icon: const Icon(Icons.keyboard_arrow_down),
                          itemBuilder: (context) => <PopupMenuEntry>[
                            PopupMenuItem(
                              child: const Text("Logout"),
                              onTap: () {
                                context.router
                                    .replaceAll([AuthenticationRoute()]);
                                // debugPrint(tableController.selectedRows.toString());
                                // debugPrint(tableController.selectedItems.toString());
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                // Main content
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPathBreadcrumbs(BuildContext context) {
    final currentPath = context.tabsRouter.currentPath;

    if (currentPath.isEmpty || currentPath == "/") {
      return SizedBox.shrink();
    }

    // 1. Split the path and clean up
    List<String> pathSegments = currentPath.split("/");
    pathSegments.removeWhere((segment) => segment.isEmpty);

    // 2. Convert to Title Case and handle the last segment
    List<String> displaySegments = pathSegments.map((segment) {
      return segment.toTitleCase;
    }).toList();

    if (displaySegments.isNotEmpty) {
      displaySegments.last = "/${displaySegments.last}"; // Keep the original last route to navigation.
    } else {
      return SizedBox.shrink();
    }
    if(displaySegments.length <=1){
      return SizedBox.shrink();
    }
    // 3. Build the breadcrumbs
    return Row(
      children: displaySegments.map((segment) {
        final isCurrentSegment = segment == displaySegments.last;
        final routeName = isCurrentSegment ? segment : "/${pathSegments[displaySegments.indexOf(segment)]}";

        return TextButton(
          onPressed: () {
            logD("routeName $routeName");
            //Navigation using the real route name, no the title case
            context.router.navigateNamed(routeName.replaceAll(' ', ''));
          },
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            segment,
            style: TextStyle().descriptionStyle(
              context,
              fontSize: 14,
              color: isCurrentSegment
                  ? context.theme.colorScheme.onSurface
                  : context.theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        );
      }).toList(),
    );
  }
}

//
// @override
// Widget build(BuildContext context) {
//   return NavigationScaffold(
//     appBar: AppBar(
//       toolbarHeight: 80,
//       leadingWidth: 150,
//       leading: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20.0),
//         child: Assets.images.logo.svg(width: 108, height: 44),
//       ),
//       actions: [
//         IconButton(onPressed: (){}, icon: Icon(Icons.notifications_none_rounded, color: context.theme.colorScheme.onSurface,)),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24.0),
//           child: PopupMenuButton(
//             color: context.theme.colorScheme.surface,
//             itemBuilder: (context) {
//               return [
//                 PopupMenuItem(
//                   child: Container(
//                     alignment: Alignment.center,
//                     // color: Colors.blue,
//                     child: const Text('Account'),
//                   ),
//                 ),
//                 PopupMenuItem(
//                   child: Container(
//                     alignment: Alignment.center,
//                     // color: Colors.teal,
//                     child: const Text('Recent'),
//                   ),
//                 ),
//                 PopupMenuItem(
//                   child: TextButton(
//                     onPressed: () {  },
//                     child: Text('Logout', style: TextStyle(color: context.theme.colorScheme.onSurface),),
//                   ),
//                 ),
//               ];
//             },
//             child: const CircleAvatar(child: Icon(Icons.person_2_rounded),),
//           ),
//         )
//       ],
//     ),
//     // navigationSettings: RailAndBottomSettings(
//     //   addThemeSwitcherTrailingIcon: true,
//     //   showMenuIcon: false,
//     //   destinations: destinations,
//     //   pages: pages,
//     //   groupAlignment: -1.0,
//     //   labelType: NavigationRailLabelType.none
//     // ),
//     navigationSettings: DrawerSettings(
//         pages: pages,
//         destinations: drawerDestinations,
//         type: NavigationTypeEnum.drawer),
//     navigationType: NavigationTypeEnum.drawer,
//     theme: context.theme,
//   );
// }
//
// final destinations = [
//   // NavigationDrawerDestination(icon: Icon(Icons.home), label: Text('Home'))
//   DestinationModel(
//     label: S.current.dashboard,
//     //selectedIcon: const Icon(Icons.dashboard_outlined),
//     icon: Assets.icons.dashboard.svg(),
//     tooltip: 'Dashboard Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.students.svg(),
//     label: S.current.students,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.bus.svg(),
//     label: S.current.buses,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.drivers.svg(),
//     label: S.current.drivers,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.routes.svg(),
//     label: S.current.routes,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.settings.svg(),
//     label: S.current.configuration,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.rides.svg(),
//     label: S.current.vehicle,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.qa.svg(),
//     label: S.current.qa,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Assets.icons.support.svg(),
//     label: S.current.support,
//     tooltip: 'Settings Page',
//   ),
//   DestinationModel(
//     icon: Icon(Icons.logout_rounded),
//     label: S.current.logout,
//     tooltip: 'Settings Page',
//   ),
// ];
//
// final pages = <PageLayout>[
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child:  HomePage(),
//       ),
//     ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text(
//             "Expanded View",
//             style: TextStyle(color: Colors.black),
//           ),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//           child: StudentsPage()
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
//   PageLayout(
//     compactLayout: SinglePaneLayout(
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     mediumLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: HomePage(),
//       ),
//     ),
//     expandedLayout: SinglePaneLayout(
//       verticalPadding: 24,
//       child: PaneContainerWidget(
//         child: Center(
//           child: Text("Expanded View"),
//         ),
//       ),
//     ),
//     // expandedLayout: TwoPaneLayout(
//     //   verticalPadding: 24,
//     //   fixedPaneChild: PaneContainerWidget(
//     //     surfaceColor: SurfaceColorEnum.surfaceContainerLow,
//     //     child: HomePage(),
//     //   ),
//     //   flexiblePaneChild: PaneContainerWidget(
//     //     child: Center(
//     //       child: Text("Expanded View"),
//     //     ),
//     //   ),
//     // ),
//   ),
// ];
// final drawerDestinations = [
//   NavigationDrawerDestination(
//     icon: Assets.icons.dashboard.svg(), label: Text(S.current.dashboard),),
//   NavigationDrawerDestination(
//       icon: Assets.icons.rides.svg(), label: Text(S.current.vehicleTracking)),
//   NavigationDrawerDestination(
//       icon: Assets.icons.routes.svg(), label: Text(S.current.routes)),
//   NavigationDrawerDestination(
//       icon: Assets.icons.drivers.svg(), label: Text(S.current.drivers)),
//   NavigationDrawerDestination(
//       icon: Assets.icons.students.svg(), label: Text(S.current.students)),
//   NavigationDrawerDestination(
//       icon: Assets.icons.bus.svg(), label: Text(S.current.vehicle)),
//   NavigationDrawerDestination(
//       icon: Assets.icons.reports.svg(), label: Text(S.current.reports)),
//   NavigationDrawerDestination(
//       icon: Assets.icons.settings.svg(),
//       label: Text(S.current.configuration)),
//   CustomNavigationDrawer.sectionHeader(S.current.support),
//   NavigationDrawerDestination(
//       icon: Assets.icons.qa.svg(), label: Text(S.current.qa)),
//   NavigationDrawerDestination(
//       icon: Assets.icons.support.svg(), label: Text(S.current.support)),
//   NavigationDrawerDestination(
//       icon: Icon(Icons.logout_rounded), label: Text(S.current.logout)),
// ];
