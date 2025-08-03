import 'package:flutter/material.dart';
import '../presentation/account_management/account_management.dart';
import '../presentation/post_analytics/post_analytics.dart';
import '../presentation/content_calendar/content_calendar.dart';
import '../presentation/biometric_authentication/biometric_authentication.dart';
import '../presentation/content_dashboard/content_dashboard.dart';
import '../presentation/post_creation/post_creation.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String accountManagement = '/account-management';
  static const String postAnalytics = '/post-analytics';
  static const String contentCalendar = '/content-calendar';
  static const String biometricAuthentication = '/biometric-authentication';
  static const String contentDashboard = '/content-dashboard';
  static const String postCreation = '/post-creation';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const AccountManagement(),
    accountManagement: (context) => const AccountManagement(),
    postAnalytics: (context) => const PostAnalytics(),
    contentCalendar: (context) => const ContentCalendar(),
    biometricAuthentication: (context) => const BiometricAuthentication(),
    contentDashboard: (context) => const ContentDashboard(),
    postCreation: (context) => const PostCreation(),
    // TODO: Add your other routes here
  };
}
