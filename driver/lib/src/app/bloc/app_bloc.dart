import 'package:driver/src/app/base_bloc/base_bloc.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:driver/src/app/base_bloc/mixin/event_transformer_mixin.dart';
import 'package:shared/shared.dart';

import 'app_event.dart';
import 'app_state.dart';

@LazySingleton()
class AppBloc extends BaseBloc<AppEvent, AppState> {
  AppBloc(
    this._getInitialAppDataUseCase,
    this._saveIsDarkModeUseCase,
    this._saveLanguageCodeUseCase,
  ) : super(AppState()) {
    on<IsLoggedInStatusChanged>(
      _onIsLoggedInStatusChanged,
      transformer: log(),
    );

    on<AppThemeChanged>(
      _onAppThemeChanged,
      transformer: throttleTime(),
    );

    on<AppLanguageChanged>(
      _onAppLanguageChanged,
      transformer: log(),
    );

    on<AppInitiated>(
      _onAppInitiated,
      transformer: log(),
    );
  }

  final GetInitialAppDataUseCase _getInitialAppDataUseCase;
  final SaveIsDarkModeUseCase _saveIsDarkModeUseCase;
  final SaveLanguageCodeUseCase _saveLanguageCodeUseCase;

  void _onIsLoggedInStatusChanged(
      IsLoggedInStatusChanged event, Emitter<AppState> emit) {
    emit(state.copyWith(isLoggedIn: event.isLoggedIn));
  }

  Future<void> _onAppThemeChanged(
      AppThemeChanged event, Emitter<AppState> emit) async {
    await runBlocCatching(
      action: () async {
        await _saveIsDarkModeUseCase.execute(SaveIsDarkModeInput(themeMode: event.appThemeType));
        //_updateThemeSetting(event.appThemeType);
        emit(state.copyWith(isDarkTheme: event.isDarkTheme, themeType: event.appThemeType));
      },
    );
  }

  Future<void> _onAppLanguageChanged(
      AppLanguageChanged event, Emitter<AppState> emit) async {
    await runBlocCatching(
      action: () async {
        await _saveLanguageCodeUseCase
            .execute(SaveLanguageCodeInput(languageCode: event.languageCode));
        emit(state.copyWith(languageCode: event.languageCode));
      },
    );
  }

  Future<void> _onAppInitiated(
      AppInitiated event, Emitter<AppState> emit) async {
    await runBlocCatching(
      action: () async {
        final output =
            _getInitialAppDataUseCase.execute(const GetInitialAppDataInput());
        _updateThemeSetting(output.mode);
        // emit(state.copyWith(
        //   themeType: output.appThemeType,
        //   isDarkTheme: output.isDarkMode,
        //   isLoggedIn: output.isLoggedIn,
        //   languageCode: output.languageCode,
        // ));
      },
    );
  }

  void _updateThemeSetting(ThemeMode isDarkTheme) {
    // AppThemeSetting.currentAppThemeType =
    //     isDarkTheme ? AppThemeType.dark : AppThemeType.light;
  }
}
