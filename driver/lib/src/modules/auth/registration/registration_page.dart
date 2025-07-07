

import 'package:driver/src/modules/auth/registration/registration_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

@RoutePage()
class RegistrationPage extends StatelessWidget  implements AutoRouteWrapper{
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<RegistrationBloc>(),
      child: this, // this as the child Important!
    );
  }
}
