import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

class ThemeCubit extends Cubit<ThemeModeState> {
  ThemeCubit() : super(const ThemeModeState.system());

  void toggle() {
    switch (state.mode) {
      case ThemeMode.light:
        emit(const ThemeModeState.dark());
        break;
      case ThemeMode.dark:
        emit(const ThemeModeState.light());
        break;
      case ThemeMode.system:
        emit(const ThemeModeState.light());
        break;
    }
  }

  void set(ThemeMode mode) => emit(ThemeModeState(mode));
}

class ThemeModeState {
  final ThemeMode mode;
  const ThemeModeState(this.mode);
  const ThemeModeState.system() : mode = ThemeMode.system;
  const ThemeModeState.light() : mode = ThemeMode.light;
  const ThemeModeState.dark() : mode = ThemeMode.dark;
}


