import 'package:flutter/material.dart';

class AgeGroupConfig {
  final int min;
  final int max;
  final String label;
  final String bandName;
  final Color color;

  const AgeGroupConfig({
    required this.min,
    required this.max,
    required this.label,
    required this.bandName,
    required this.color,
  });

  bool contains(int age) => age >= min && age <= max;
}

class WorkshopConstants {
  static const int minChildAge = 5;
  static const int maxChildAge = 16;

  static const List<String> branches = [
    'Shalimar Bagh',
    'Inderlok',
    'Tri Nagar',
    'Ashok Vihar',
    'Lawrence Road',
    'Nehru Nagar',
    'Azad Colony',
    'Pitampura',
    'Shakurpur',
    'Rani Bagh',
  ];

  static const List<AgeGroupConfig> ageGroups = [
    AgeGroupConfig(
      min: 5,
      max: 6,
      label: '5–6',
      bandName: 'Pink',
      color: Color(0xFFE91E8C),
    ),
    AgeGroupConfig(
      min: 7,
      max: 8,
      label: '7–8',
      bandName: 'Red',
      color: Color(0xFFE53935),
    ),
    AgeGroupConfig(
      min: 9,
      max: 10,
      label: '9–10',
      bandName: 'Green',
      color: Color(0xFF43A047),
    ),
    AgeGroupConfig(
      min: 11,
      max: 12,
      label: '11–12',
      bandName: 'Yellow',
      color: Color(0xFFFDD835),
    ),
    AgeGroupConfig(
      min: 13,
      max: 14,
      label: '13–14',
      bandName: 'Blue',
      color: Color(0xFF1E88E5),
    ),
    AgeGroupConfig(
      min: 15,
      max: 16,
      label: '15–16',
      bandName: 'Purple',
      color: Color(0xFF8E24AA),
    ),
  ];

  static AgeGroupConfig? ageGroupFor(int age) {
    for (final group in ageGroups) {
      if (group.contains(age)) return group;
    }
    return null;
  }
}
