// =========================
// lib/app/app.dart
// =========================
import 'package:flutter/material.dart';
import '../core/routes/app_router.dart';
import '../core/themes/app_theme.dart';


class App extends StatelessWidget {
  const App({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Auth Starter',
      theme: AppTheme.light,
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: AppRouter.signIn,
    );
  }
}