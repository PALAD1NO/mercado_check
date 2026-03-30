import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'screens/root_shell.dart';
import 'theme/app_theme.dart';

class MercadoCheckApp extends StatelessWidget {
  const MercadoCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return MaterialApp(
      title: 'MercadoCheck',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(brightness: Brightness.light),
      darkTheme: buildAppTheme(brightness: Brightness.dark),
      themeMode: appState.themePreference == AppThemePreference.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      home: const RootShell(),
    );
  }
}
