import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sangsolidaire/config/theme.dart';
import 'package:sangsolidaire/config/routes.dart';
import 'package:sangsolidaire/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() async {
    // Attendre 2 secondes pour voir le splash
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    print('🔄 Vérification auth: isAuthenticated = ${authProvider.isAuthenticated}');
    print('🔄 User = ${authProvider.user}');
    
    // Vérifier si l'utilisateur est connecté
    if (authProvider.isAuthenticated && authProvider.user != null) {
      final user = authProvider.user!;
      print('✅ Utilisateur connecté: ${user.fullName}, rôle: ${user.role}');
      
      // Rediriger selon le rôle
      if (user.role == 'hospital') {
        Navigator.pushReplacementNamed(context, AppRoutes.hospitalDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.donorHome);
      }
    } else {
      print('❌ Aucun utilisateur connecté, redirection vers login');
      // Rediriger vers la page de connexion
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bloodtype,
                size: 80,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'SangSolidaire',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Un don, une vie ❤️',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            const SizedBox(height: 20),
            const Text(
              'Chargement...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}