// lib/widgets/navigation_drawer.dart
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import 'dashboard_bloc.dart';

// Mobile Navigation Drawer
class NavigationDrawer extends StatelessWidget with LogMixin {
  final TabsRouter tabsRouter;

  const NavigationDrawer({super.key, required this.tabsRouter});

  @override
  Widget build(BuildContext context) {
    final activeIndex = tabsRouter.activeIndex;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.white,
            ),
            child: Center(
              child: Assets.images.logo.svg(width: 108, height: 44),
            ),
          ),

          buildNavItem(
            context: context,
            icon: Assets.icons.dashboard,
            title: S.current.dashboard,
            isActive: activeIndex == 0,
            onTap: () => _handleItemTap(context, 0),
          ),
          // Students
          buildNavItem(
            context: context,
            icon: Assets.icons.students,
            title: S.current.students,
            isActive: activeIndex == 1,
            onTap: () => _handleItemTap(context, 1),
          ),

          // Vehicle
          buildNavItem(
            context: context,
            icon: Assets.icons.vehicles,
            title: S.current.vehicle,
            isActive: activeIndex == 2,
            onTap: () => _handleItemTap(context, 2),
          ),

          // Drivers
          buildNavItem(
            context: context,
            icon: Assets.icons.drivers,
            title: S.current.drivers,
            isActive: activeIndex == 3,
            onTap: () => _handleItemTap(context, 3),
          ),

          // Vehicle Tracking
          buildNavItem(
            context: context,
            icon: Assets.icons.routes,
            title: S.current.rides,
            isActive: activeIndex == 4,
            onTap: () => _handleItemTap(context, 4),
          ),

          // Routes
          buildNavItem(
            context: context,
            icon: Assets.icons.rides,
            title: S.current.routes,
            isActive: activeIndex == 5,
            onTap: () => _handleItemTap(context, 5),
          ),

          // Grade
          buildNavItem(
            context: context,
            icon: Assets.icons.vehicles,
            title: S.current.grade,
            isActive: activeIndex == 6,
            onTap: () => _handleItemTap(context, 6),
          ),

          // Attendee
          buildNavItem(
            context: context,
            icon: Assets.icons.vehicles,
            title: S.current.attendee,
            isActive: activeIndex == 7,
            onTap: () => _handleItemTap(context, 7),
          ),

          // Reports
          buildNavItem(
            context: context,
            icon: Assets.icons.reports,
            title: S.current.reports,
            isActive: activeIndex == 8,
            onTap: () => _handleItemTap(context, 8),
          ),

          // Configuration
          buildNavItem(
            context: context,
            icon: Assets.icons.settings,
            title: S.current.configuration,
            isActive: activeIndex == 9,
            onTap: () => _handleItemTap(context, 9),
          ),

          SizedBox(height: 24),

          // Support section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              S.current.support,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),

          // Q&A
          buildNavItem(
            context: context,
            icon: Assets.icons.qa,
            title: S.current.qa,
            isActive: activeIndex == 10,
            onTap: () => _handleItemTap(context, 10),
          ),

          // Support
          buildNavItem(
            context: context,
            icon: Assets.icons.support,
            title: S.current.support,
            isActive: activeIndex == 11,
            onTap: () => _handleItemTap(context, 11),
          ),
        ],
      ),
    );
  }

  void _handleItemTap(BuildContext context, int index) {
    tabsRouter.setActiveIndex(index);
    context.router.maybePop(); // Close drawer
  }
}

// Extended Navigation Drawer for Desktop
class ExtendedNavigationDrawer extends StatelessWidget with LogMixin {
  final TabsRouter tabsRouter;

  const ExtendedNavigationDrawer({super.key, required this.tabsRouter});

  @override
  Widget build(BuildContext context) {
    final activeIndex = tabsRouter.activeIndex;

    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        return AnimatedContainer(
          width: state.navBarCollapsed ? 110 : 290,
          color: context.theme.colorScheme.surfaceDim,
          duration: DurationConstants.defaultGeneralDialogTransitionDuration,
          child: Column(
            children: [
              Padding(
                  padding: EdgeInsets.all(24),
                  child: Assets.images.logo.svg(width: 150, height: 44)),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    // Dashboard
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.dashboard,
                      title: S.current.dashboard,
                      isActive: activeIndex == 0,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(""));
                        tabsRouter.setActiveIndex(0);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),
                    // Students
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.students,
                      title: S.current.students,
                      isActive: activeIndex == 1,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.students));
                        tabsRouter.setActiveIndex(1);
                        // logD("current Path from students ${context.router.currentPath}");
                        // logD("current Path from students tabsRouter ${tabsRouter.currentPath}");
                        // logD("current Path from students tabsRouter ${tabsRouter.stack}");
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    // Vehicle
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.vehicles,
                      title: S.current.vehicle,
                      isActive: activeIndex == 2,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.vehicle));
                        tabsRouter.setActiveIndex(2);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    // Drivers
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.drivers,
                      title: S.current.drivers,
                      isActive: activeIndex == 3,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.drivers));
                        tabsRouter.setActiveIndex(3);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    // Ride
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.routes,
                      title: S.current.rides,
                      isActive: activeIndex == 4,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.rides));
                        tabsRouter.setActiveIndex(4);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),
                    // buildNavItem(
                    //   context: context,
                    //   icon: Assets.icons.vehicle,
                    //   title: S.current.vehicleTracking,
                    //   isActive: activeIndex == 1,
                    //   onTap: () {
                    //     context.read<DashboardBloc>().add(
                    //         DashboardEvent.started(S.current.vehicleTracking));
                    //     tabsRouter.setActiveIndex(1);
                    //   },
                    //   isCollapsed: state.navBarCollapsed,
                    // ),

                    // Routes
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.rides,
                      title: S.current.routes,
                      isActive: activeIndex == 5,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.routes));
                        tabsRouter.setActiveIndex(5);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),



                    buildNavItem(
                      context: context,
                      icon: Assets.icons.vehicles,
                      title: S.current.grade,
                      isActive: activeIndex == 6,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.grade));
                        tabsRouter.setActiveIndex(6);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    buildNavItem(
                      context: context,
                      icon: Assets.icons.vehicles,
                      title: S.current.attendee,
                      isActive: activeIndex == 7,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.attendee));
                        tabsRouter.setActiveIndex(7);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    // Reports
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.reports,
                      title: S.current.reports,
                      isActive: activeIndex == 8,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.reports));
                        tabsRouter.setActiveIndex(8);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    // Configuration
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.settings,
                      title: S.current.configuration,
                      isActive: activeIndex == 9,
                      onTap: () {
                        context.read<DashboardBloc>().add(
                            DashboardEvent.started(S.current.configuration));
                        tabsRouter.setActiveIndex(9);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    SizedBox(height: 24),

                    // Support section
                    if (!state.navBarCollapsed)
                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text(
                          S.current.support,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    // Q&A
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.qa,
                      title: S.current.qa,
                      isActive: activeIndex == 10,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.qa));
                        tabsRouter.setActiveIndex(10);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),

                    // Support
                    buildNavItem(
                      context: context,
                      icon: Assets.icons.support,
                      title: S.current.support,
                      isActive: activeIndex == 11,
                      onTap: () {
                        context
                            .read<DashboardBloc>()
                            .add(DashboardEvent.started(S.current.support));
                        tabsRouter.setActiveIndex(11);
                      },
                      isCollapsed: state.navBarCollapsed,
                    ),
                  ],
                ),
              ),
              IconButton(
                  onPressed: () => context.read<DashboardBloc>().add(
                      DashboardEvent.changeNavbarState(state.navBarCollapsed)),
                  icon: Icon(Icons.close)),
            ],
          ),
        );
      },
    );
  }
}

// Helper function to build navigation items
Widget buildNavItem({
  required BuildContext context,
  required SvgGenImage icon,
  required String title,
  required bool isActive,
  required VoidCallback onTap,
  bool isCollapsed = false,
}) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      gradient: isActive
          ? LinearGradient(
              colors: [Color(0xffF8FFF8), context.theme.colorScheme.surfaceDim])
          : LinearGradient(colors: [Colors.transparent, Colors.transparent]),
      borderRadius: BorderRadius.circular(8),
    ),
    child: ListTile(
      leading: icon.svg(
        colorFilter: ColorFilter.mode(
            isActive
                ? context.theme.colorScheme.secondaryContainer
                : context.theme.colorScheme.onSurface.withValues(alpha: 0.7),
            BlendMode.srcATop),
      ),
      title: isCollapsed
          ? null
          : Text(
              title,
              style: TextStyle(
                color: isActive
                    ? context.theme.colorScheme.secondaryContainer
                    : context.theme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
      onTap: onTap,
    ),
  );
}
