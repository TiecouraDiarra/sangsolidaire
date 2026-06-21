import 'package:flutter/material.dart';
import 'package:sangsolidaire/screens/auth/login_screen.dart';
import 'package:sangsolidaire/screens/auth/register_screen.dart';
import 'package:sangsolidaire/screens/auth/waiting_validation_screen.dart';
import 'package:sangsolidaire/screens/auth/account_rejected_screen.dart';
import 'package:sangsolidaire/screens/splash_screen.dart';
import 'package:sangsolidaire/screens/donor/home_screen.dart';
import 'package:sangsolidaire/screens/hospital/dashboard_screen.dart';
import 'package:sangsolidaire/screens/donor/alert_list_screen.dart';

class AppRoutes {
  // ✅ Routes principales
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  
  // ✅ Routes Donneur
  static const String donorHome = '/donor-home';
  static const String donorAlerts = '/donor-alerts';
  static const String donorProfile = '/donor-profile';
  static const String donorBadges = '/donor-badges';
  
  // ✅ Routes Hôpital
  static const String hospitalDashboard = '/hospital-dashboard';
  static const String createAlert = '/create-alert';
  static const String alertDetail = '/alert-detail';
  
  // ✅ Routes Validation
  static const String waitingValidation = '/waiting-validation';  // ← AJOUTER CETTE LIGNE
  static const String accountRejected = '/account-rejected';      // ← AJOUTER CETTE LIGNE
  
  // ✅ Route Admin
  static const String adminDashboard = '/admin-dashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      
      case waitingValidation:
        return MaterialPageRoute(builder: (_) => const WaitingValidationScreen());
      
      case accountRejected:
        return MaterialPageRoute(builder: (_) => const AccountRejectedScreen());
      
      case donorHome:
        return MaterialPageRoute(builder: (_) => const DonorHomeScreen());
      
      case hospitalDashboard:
        return MaterialPageRoute(builder: (_) => const HospitalDashboardScreen());
      
      case donorAlerts:
        return MaterialPageRoute(builder: (_) => const AlertListScreen());
      
      // ✅ Ajoutez d'autres routes si nécessaire
      
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page non trouvée'),
            ),
          ),
        );
    }
  }
}