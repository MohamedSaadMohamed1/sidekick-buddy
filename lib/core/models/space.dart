import 'package:cloud_firestore/cloud_firestore.dart';

class Space {
  final String id;
  final String name;
  final String icon;
  final String color; // Hex string e.g. #4CAF50
  final DateTime createdAt;

  Space({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
  });

  factory Space.fromJson(Map<String, dynamic> json, String docId) {
    return Space(
      id: docId,
      name: json['name'] ?? '',
      icon: json['icon'] ?? 'home_rounded',
      color: json['color'] ?? '#4CAF50',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'icon': icon,
      'color': color,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
