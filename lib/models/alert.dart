import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum AlertPriority { normal, eleve, critique }

class Alert {
  final String id;
  final String hospitalId;
  final String hospitalName;
  final String hospitalAddress;
  final String bloodGroup;
  final int quantityNeeded;
  final AlertPriority priority;
  final String description;
  final double latitude;
  final double longitude;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final List<String> respondedDonors;
  final List<String> confirmedDonors;
  final int responseCount;

  Alert({
    required this.id,
    required this.hospitalId,
    required this.hospitalName,
    required this.hospitalAddress,
    required this.bloodGroup,
    required this.quantityNeeded,
    required this.priority,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.isActive = true,
    required this.createdAt,
    this.expiresAt,
    this.respondedDonors = const [],
    this.confirmedDonors = const [],
    this.responseCount = 0,
  });

  factory Alert.fromFirestore(Map<String, dynamic> data, String id) {
    return Alert(
      id: id,
      hospitalId: data['hospitalId'] ?? '',
      hospitalName: data['hospitalName'] ?? '',
      hospitalAddress: data['hospitalAddress'] ?? '',
      bloodGroup: data['bloodGroup'] ?? '',
      quantityNeeded: data['quantityNeeded'] ?? 0,
      priority: AlertPriority.values.firstWhere(
        (e) => e.toString() == data['priority'],
        orElse: () => AlertPriority.normal,
      ),
      description: data['description'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
      respondedDonors: List<String>.from(data['respondedDonors'] ?? []),
      confirmedDonors: List<String>.from(data['confirmedDonors'] ?? []),
      responseCount: data['responseCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'hospitalId': hospitalId,
      'hospitalName': hospitalName,
      'hospitalAddress': hospitalAddress,
      'bloodGroup': bloodGroup,
      'quantityNeeded': quantityNeeded,
      'priority': priority.toString(),
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'isActive': isActive,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
      'respondedDonors': respondedDonors,
      'confirmedDonors': confirmedDonors,
      'responseCount': responseCount,
    };
  }

  // Getters
  String get priorityLabel {
    switch (priority) {
      case AlertPriority.critique: return 'CRITIQUE';
      case AlertPriority.eleve: return 'ÉLEVÉ';
      case AlertPriority.normal: return 'NORMAL';
    }
  }

  Color get priorityColor {
    switch (priority) {
      case AlertPriority.critique: return Colors.red;
      case AlertPriority.eleve: return Colors.orange;
      case AlertPriority.normal: return Colors.blue;
    }
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    }
    if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    }
    if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    }
    return 'À l\'instant';
  }
}