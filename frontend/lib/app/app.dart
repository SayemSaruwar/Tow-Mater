import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import 'di.dart';
import 'responsive_shell.dart';
import 'router.dart';

class TowMaterApp extends StatelessWidget {
  const TowMaterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: buildAppProviders(),
      child: MaterialApp.router(
        title: 'Tow-Mater',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
        builder: (context, child) => ResponsiveShell(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
