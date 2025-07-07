import 'package:parent/src/app/bloc/app_state.dart';
import 'package:parent/src/navigation/app_router.dart';
import 'package:parent/src/navigation/observer/app_navigator_observer.dart';
import 'package:parent/src/utils/theme_utils.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import 'bloc/app_bloc.dart';


class App extends StatelessWidget with LogMixin {
  App({super.key});
  final _appRouter = GetIt.instance.get<AppRootRouter>();
  @override
  Widget build(BuildContext context) {
    final brightness = View
        .of(context)
        .platformDispatcher
        .platformBrightness;

    // Retrieves the default theme for the platform
    //TextTheme textTheme = Theme.of(context).textTheme;

    // Use with Google Fonts package to use downloadable fonts
    TextTheme textTheme = createTextTheme(context);
    MaterialTheme theme = MaterialTheme(textTheme);
    final MediaQueryData data = MediaQuery.of(context);
    return ScreenUtilInit(
      builder: (context, child) {
        return BlocProvider(
          create: (context) => GetIt.instance.get<AppBloc>(),
          child: BlocBuilder<AppBloc, AppState>(
            builder: (context, state) {
              return MaterialApp.router(
                builder: (context, child) {
                  return MediaQuery(
                    data: data.copyWith(textScaler: TextScaler.linear(1.0)),
                    child: child ?? const SizedBox.shrink(),
                  );
                },
                routerConfig: _appRouter.config(
                    deepLinkBuilder: (deepLink) => _mapRouteToPageRouteInfo1(deepLink),
                    navigatorObservers: () => [AppNavigatorObserver()],
                ),
                themeMode: state.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
                theme: brightness == Brightness.light ? theme.light() : theme
                    .dark(),
                darkTheme: theme.dark(),
                debugShowCheckedModeBanner: false,
                localeResolutionCallback:
                    (Locale? locale, Iterable<Locale> supportedLocales) =>
                supportedLocales.contains(locale)
                    ? locale
                    : const Locale(LocaleConstants.defaultLocale),
                locale: Locale(state.languageCode.localeCode),
                supportedLocales: S.delegate.supportedLocales,
                localizationsDelegates: const [
                  S.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                  ...PhoneFieldLocalization.delegates,
                ],
              );
            },
          ),
        );
      },
      // designSize: const Size(SizeConfig.layoutWidth, SizeConfig.layoutHeight),
    );
  }

  DeepLink _mapRouteToPageRouteInfo1(PlatformDeepLink deepLink) {
    if (deepLink.initial && deepLink.path == '/authentication') {
      logD(deepLink.path);
      // logD("${deepLink.uri}");
      return deepLink; //const DeepLink([DashboardRoute()]);
    } else {
      return DeepLink.defaultPath;
    }
  }
}
