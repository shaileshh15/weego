import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:driver/src/modules/home/widgets/dashboard_card.dart';
import 'package:driver/src/modules/home/widgets/dashboard_header.dart';
import 'package:driver/src/modules/home/widgets/dashboard_overview_card.dart';
import 'package:driver/src/modules/home/widgets/dashboard_sos_button.dart';
import 'package:driver/src/resource/generated/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'dashboard_bloc.dart';
import 'dashboard_bottom_navigation.dart';

@RoutePage()
class DashboardPage extends StatelessWidget implements AutoRouteWrapper {
  const DashboardPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<DashboardBloc>()
        ..add(const DashboardEvent.started()),
      child: this, // this as the child Important!
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardBloc, DashboardState>(
      listener: (context, state) {},
      builder: (context, state) {
        return DashboardBottomNavigationBar();
      },
    );
  }
}
