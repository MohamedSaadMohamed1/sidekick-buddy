import 'package:cloud_firestore/cloud_firestore.dart';

class Tag {
  final String id;
  final String name;
  final String color; // Hex string e.g. #FF5722
  final String icon; // Icon description e.g. shopping_cart
  final DateTime createdAt;

  Tag({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    required this.createdAt,
  });

  factory Tag.fromJson(Map<String, dynamic> json, String docId) {
    return Tag(
      id: docId,
      name: json['name'] ?? '',
      color: json['color'] ?? '#FF5722',
      icon: json['icon'] ?? 'label_rounded',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'color': color,
      'icon': icon,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
