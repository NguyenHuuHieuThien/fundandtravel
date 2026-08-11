import 'package:flutter/material.dart';
import 'router.dart';
import 'theme.dart';

class GroupFundApp extends StatelessWidget {
  const GroupFundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Group Fund',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
