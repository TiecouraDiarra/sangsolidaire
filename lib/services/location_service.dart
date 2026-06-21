import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart'; // Pour les toasts

class LocationService {
  // Vérifier et demander les permissions avec gestion des refus
  Future<bool> checkAndRequestPermission(BuildContext context) async {
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Montrer un message à l'utilisateur
        _showToast('Permissions de localisation refusées');
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      // Permissions refusées définitivement → rediriger vers les paramètres
      _showToast('Veuillez activer la localisation dans les paramètres');
      // Ouvrir les paramètres de l'application
      await Geolocator.openAppSettings();
      return false;
    }
    
    return true;
  }

  // Obtenir la position actuelle
  Future<Position> getCurrentLocation(BuildContext context) async {
    final hasPermission = await checkAndRequestPermission(context);
    
    if (!hasPermission) {
      throw Exception('Permissions de localisation refusées');
    }

    try {
      // Vérifier si le GPS est activé
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Demander à l'utilisateur d'activer le GPS
        _showToast('Veuillez activer le GPS');
        await Geolocator.openLocationSettings();
        throw Exception('GPS désactivé');
      }

      // Obtenir la position avec une meilleure précision
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      throw Exception('Impossible d\'obtenir la position: $e');
    }
  }

  // Calculer la distance entre deux points (en km)
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }

  // Obtenir l'adresse à partir des coordonnées
  Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );
      
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        List<String> parts = [];
        if (place.street != null && place.street!.isNotEmpty) {
          parts.add(place.street!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          parts.add(place.locality!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          parts.add(place.country!);
        }
        return parts.join(', ');
      }
      return 'Adresse non trouvée';
    } catch (e) {
      print('❌ Erreur geocoding: $e');
      return 'Adresse non disponible';
    }
  }

  // ✅ NOUVEAU : Obtenir les coordonnées à partir d'une adresse
  Future<Location?> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        return Location(loc.latitude, loc.longitude);
      }
      return null;
    } catch (e) {
      print('❌ Erreur géocodage inverse: $e');
      return null;
    }
  }

  // ✅ Helper : Afficher un toast
  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red.shade700,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }
}

// Classe simple pour les coordonnées
class Location {
  final double latitude;
  final double longitude;
  
  Location(this.latitude, this.longitude);
}