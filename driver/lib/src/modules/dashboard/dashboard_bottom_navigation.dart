import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:driver/src/app/bloc/app_bloc.dart';
import 'package:driver/src/app/bloc/app_state.dart';
import 'package:driver/src/navigation/app_router.dart';
import 'package:driver/src/resource/generated/assets.gen.dart';
import 'package:shared/shared.dart';

import 'dashboard_bloc.dart';

class DashboardBottomNavigationBar extends StatelessWidget with LogMixin {
  DashboardBottomNavigationBar({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) => previous.themeType != current.themeType,
      builder: (context, appState) {
        return BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            return AutoTabsScaffold(
              scaffoldKey: _scaffoldKey,
              // appBarBuilder: (context, tabsRouter) => AppBar(
              //   backgroundColor: context.theme.colorScheme.surfaceDim,
              //   systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
              //     statusBarColor: Colors.transdriver,
              //     systemNavigationBarColor:
              //         context.theme.colorScheme.inverseSurface,
              //   ),
              //   title: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       const Text(
              //         'Hey, Samantha!',
              //         style: TextStyle(
              //             color: Colors.black, fontWeight: FontWeight.bold),
              //       ),
              //       Row(
              //         children: const [
              //           Icon(Icons.location_on, color: Colors.green, size: 14),
              //           SizedBox(width: 4),
              //           Text(
              //             'No.57, Ramakrishanan Road, Ch-06',
              //             style: TextStyle(color: Colors.grey, fontSize: 12),
              //           ),
              //         ],
              //       ),
              //     ],
              //   ),
              //   centerTitle: true,
              // ),
              routes: const [
                HomeRoute(),
                RidesRoute(),
                ChatRoute(),
                ProfileRoute(),
                // MessengerRoute(),
                // _showPolicyDialog(context, () {}),
              ],
              bottomNavigationBuilder: (context, tabsRouter) {
                return buildBottomNav(context, tabsRouter, state, appState);
              },
            );
          },
        );
      },
    );
  }

  Widget buildBottomNav(BuildContext context, TabsRouter tabsRouter,
      DashboardState state, AppState appState) {
    return BottomNavigationBar(
      backgroundColor: context.theme.colorScheme.surface,
      elevation: 15,
      landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
      currentIndex: tabsRouter.activeIndex,
      onTap: (value) {
        tabsRouter.setActiveIndex(value);
        // context.read<DashboardBloc>().add(
        //     DashboardEvent.updateNavigationBar(
        //         value == 0 ? true : false));
      },
      items: [
        BottomNavigationBarItem(
          activeIcon: Assets.icons.home.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.primary, BlendMode.srcATop)),
          icon: Assets.icons.home.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.outline, BlendMode.srcATop)),
          label: "Home", //S.current.bottomNavigationBarHomeLabel,
        ),
        BottomNavigationBarItem(
          activeIcon: Assets.icons.union.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.primary, BlendMode.srcATop)),
          icon: Assets.icons.union.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.outline, BlendMode.srcATop)),
          label: "Rides", //S.current.bottomNavigationBarShortsLabel,
          // backgroundColor: AppColor.kBottomNavigationBar,
        ),
        BottomNavigationBarItem(
          activeIcon: Assets.icons.chat.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.primary, BlendMode.srcATop)),
          icon: Assets.icons.chat.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.outline, BlendMode.srcATop)),
          label: "Chat", // S.current.bottomNavigationBarMessageLabel,
          // backgroundColor: AppColor.kBottomNavigationBar,
        ),
        BottomNavigationBarItem(
          activeIcon: Assets.icons.profile.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.primary, BlendMode.srcATop)),
          icon: Assets.icons.profile.svg(
              colorFilter: ColorFilter.mode(
                  context.theme.colorScheme.outline, BlendMode.srcATop)),
          label: "Profile", //S.current.bottomNavigationBarSwitchLabel,
          // backgroundColor: AppColor.kBottomNavigationBar,
        ),
      ],
    );
  }
}
