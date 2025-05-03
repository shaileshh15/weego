import 'package:parent/src/modules/splash/splash_page_bloc.dart';
import 'package:parent/src/navigation/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:parent/src/resource/generated/assets.gen.dart';
import 'package:shared/shared.dart';

@RoutePage()
class SplashPage extends StatelessWidget implements AutoRouteWrapper {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(),
              Assets.images.logo.svg(),
              Text(
                "Modernizing Student Transportation",
                textAlign: TextAlign.center,
                style: TextStyle().descriptionStyle(context,
                    color: context.theme.colorScheme.primary, fontSize: 16),
              ),
              Spacer(),
              Stack(
                fit: StackFit.loose,
                alignment: Alignment.bottomLeft,
                children: [
                  Assets.images.schoolbus.image(
                    fit: BoxFit.cover,
                  ),
                  Assets.images.students.image(fit: BoxFit.cover),
                ],
              ),
              Spacer(),
              ElevatedButton(
                  onPressed: () {
                    context.router.navigate(AuthenticationRoute());
                  },
                  child: Text("Begin")),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<SplashPageBloc>(),
      child: this, // this as the child Important!
    );
  }
}
