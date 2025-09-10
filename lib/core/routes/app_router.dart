// =========================
// lib/core/routes/app_router.dart
// =========================
import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/home/presentation/pages/landing_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';


class AppRouter {
  static const String signIn = '/auth/sign-in';
  static const String signUp = '/auth/sign-up';
  static const String onboarding = '/onboarding'; // <-- add this
  static const String landing = '/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case landing:
        return MaterialPageRoute(builder: (_) => const LandingPage());
      case signIn:
        return MaterialPageRoute(builder: (_) => const SignInPage());
      case signUp:
        return MaterialPageRoute(builder: (_) => const SignUpPage());
      case onboarding: // <-- add this
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}