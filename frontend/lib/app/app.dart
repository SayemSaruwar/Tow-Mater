import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class TowMaterApp extends StatelessWidget {
  const TowMaterApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Tow-Mater',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
      );
}
