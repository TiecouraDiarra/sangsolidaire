import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Donor {
  final String id;
  final String uid;
  final String fullName;
  final String bloodGroup;
  final String phoneNumber;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final int donationCount;
  final int points;
  final List<String> badges;
  final DateTime lastDonationDate;
  final DateTime createdAt;
  final String? address;

  Donor({
    required this.id,
    required this.uid,
    required this.fullName,
    required this.bloodGroup,
    required this.phoneNumber,
    required this.latitude,
    required this.longitude,
    this.isAvailable = true,
    this.donationCount = 0,
    this.points = 0,
    this.badges = const [],
    required this.lastDonationDate,
    required this.createdAt,
    this.address,
  });

  factory Donor.fromFirestore(Map<String, dynamic> data, String id) {
    return Donor(
      id: id,
      uid: data['uid'] ?? '',
      fullName: data['fullName'] ?? '',
      bloodGroup: data['bloodGroup'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      isAvailable: data['isAvailable'] ?? true,
      donationCount: data['donationCount'] ?? 0,
      points: data['points'] ?? 0,
      badges: List<String>.from(data['badges'] ?? []),
      lastDonationDate: (data['lastDonationDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      address: data['address'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'fullName': fullName,
      'bloodGroup': bloodGroup,
      'phoneNumber': phoneNumber,
      'latitude': latitude,
      'longitude': longitude,
      'isAvailable': isAvailable,
      'donationCount': donationCount,
      'points': points,
      'badges': badges,
      'lastDonationDate': lastDonationDate,
      'createdAt': createdAt,
      'address': address,
    };
  }

  // Getters pour la gamification
  String get level {
    if (donationCount >= 10) return 'Or';
    if (donationCount >= 5) return 'Argent';
    if (donationCount >= 3) return 'Bronze';
    return 'Débutant';
  }

  Color get levelColor {
    switch (level) {
      case 'Or': return Colors.amber;
      case 'Argent': return Colors.grey;
      case 'Bronze': return Colors.brown;
      default: return Colors.blue;
    }
  }
}