import 'package:flutter/material.dart';

import 'router.dart';
import 'theme.dart';

class KlanDriverApp extends StatelessWidget {
  const KlanDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Klan Driver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
