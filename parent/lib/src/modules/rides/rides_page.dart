import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:parent/src/modules/rides/rides_bloc.dart';
import 'package:shared/shared.dart';

@RoutePage()
class RidesPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const RidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.colorScheme.surfaceDim,
      body: Text(
        "Rides Page",
        style: TextStyle().styleProximaNova(context,
            color: context.theme.colorScheme.onSurface),
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<RidesBloc>()..add(const RidesEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
