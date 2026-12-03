import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/auth_gate.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/home/presentation/home_screen.dart';

abstract final class AppRoutes {
  static const String authGate = '/';
  static const String login = '/login';
  static const String otpVerification = '/otp-verification';
  static const String home = '/home';
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.authGate:
        return _buildFadeRoute(
          const AuthGate(),
          settings,
        );

      case AppRoutes.login:
        return _buildFadeRoute(
          const LoginScreen(),
          settings,
        );

      case AppRoutes.otpVerification:
        return _buildSlideRoute(
          Builder(
            builder: (context) {
              final auth = context.read<AuthProvider>();
              if (auth.pendingChallenge == null) {
                return const LoginScreen();
              }
              return const OtpVerificationScreen();
            },
          ),
          settings,
        );

      case AppRoutes.home:
        return _buildFadeRoute(
          Builder(
            builder: (context) {
              final auth = context.watch<AuthProvider>();
              if (!auth.isAuthenticated) {
                return const LoginScreen();
              }
              return const HomeScreen();
            },
          ),
          settings,
        );

      default:
        return _buildFadeRoute(
          const AuthGate(),
          settings,
        );
    }
  }

  static PageRouteBuilder<dynamic> _buildFadeRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 240),
    );
  }

  static PageRouteBuilder<dynamic> _buildSlideRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final tween = Tween(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: animation.drive(tween),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 280),
    );
  }
}
