class AppConstants {
  static const String appName = 'SangSolidaire';
  static const String appVersion = '1.0.0';
  
  // Rôles utilisateurs
  static const String roleDonor = 'donor';
  static const String roleHospital = 'hospital';
  static const String roleAdmin = 'admin';
  
  // Groupes sanguins
  static const List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];
  
  // Badges disponibles
  static const Map<String, String> badges = {
    'first_donation': '🩸 Premier don',
    'regular_donor': '⭐ Donneur régulier',
    'hero': '🦸 Héros local',
    'gold_donor': '🥇 Donneur d\'or',
    'emergency_responder': '🚨 Réactif d\'urgence',
  };
  
  // Rayon de recherche par défaut (en km)
  static const double defaultSearchRadius = 20.0;
}