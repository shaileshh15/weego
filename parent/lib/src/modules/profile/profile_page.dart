import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

import 'profile_bloc.dart';

@RoutePage()
class ProfilePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.colorScheme.surfaceDim,
      body: Text("Profile Page", style: TextStyle().styleProximaNova(context,
          color: context.theme.colorScheme.onSurface),),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<ProfileBloc>()..add(const ProfileEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
