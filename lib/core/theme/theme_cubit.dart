import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeData> {
  ThemeCubit() : super(lightTheme);

  // Publicly accessible themes
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primarySwatch: Colors.blue,
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primarySwatch: Colors.blue,
  );

  /// Toggles between light and dark theme
  void toggleTheme() {
    final newTheme =
        state.brightness == Brightness.light ? darkTheme : lightTheme;
    emit(newTheme);
    // ignore: avoid_print
    print('Theme toggled to: ${newTheme.brightness}');
  }
}
