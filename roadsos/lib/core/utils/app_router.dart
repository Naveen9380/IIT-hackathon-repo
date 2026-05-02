// ============================================================
// RoadSoS — App Router
// Member 1: Lead Dev | Flutter App Architecture
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/screens/home_screen.dart';
import '../../features/map/screens/map_screen.dart';
import '../../features/chatbot/screens/chatbot_screen.dart';
import '../../features/contacts/screens/contacts_screen.dart';
import '../../features/first_aid/screens/first_aid_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/home/screens/onboarding_screen.dart';
import '../../features/map/screens/emergency_details_screen.dart';
import '../../features/chatbot/screens/severity_result_screen.dart';

/// Named route constants — single source of truth for all navigation
class AppRoutes {
  AppRoutes._();

  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String map = '/map';
  static const String chatbot = '/chatbot';
  static const String contacts = '/contacts';
  static const String firstAid = '/first-aid';
  static const String settings = '/settings';
  static const String emergencyDetails = '/emergency-details';
  static const String severityResult = '/severity-result';
}

/// Route generator — translates named routes to Widget trees
class AppRouter {
  AppRouter._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.onboarding:
        return _buildRoute(const OnboardingScreen(), settings);

      case AppRoutes.home:
        return _buildRoute(const HomeScreen(), settings);

      case AppRoutes.map:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          MapScreen(latitude: args?['lat'], longitude: args?['lng']),
          settings,
        );

      case AppRoutes.chatbot:
        return _buildRoute(const ChatbotScreen(), settings);

      case AppRoutes.contacts:
        return _buildRoute(const ContactsScreen(), settings);

      case AppRoutes.firstAid:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          FirstAidScreen(initialCategory: args?['category']),
          settings,
        );

      case AppRoutes.settings:
        return _buildRoute(const SettingsScreen(), settings);

      case AppRoutes.emergencyDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          EmergencyDetailsScreen(placeData: args ?? {}),
          settings,
        );

      case AppRoutes.severityResult:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          SeverityResultScreen(
            severity: args?['severity'] ?? 'LOW',
            summary: args?['summary'] ?? '',
            responses: args?['responses'] ?? {},
          ),
          settings,
        );

      default:
        return _buildRoute(
          const _NotFoundScreen(),
          settings,
        );
    }
  }

  static PageRoute<T> _buildRoute<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 250),
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          '404 — Screen not found',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
