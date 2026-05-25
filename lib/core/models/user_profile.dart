import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String name;
  final String? email;
  final String phone;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserPreferences preferences;

  UserProfile({
    required this.id,
    required this.name,
    this.email,
    required this.phone,
    required this.createdAt,
    required this.updatedAt,
    required this.preferences,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json, String docId) {
    return UserProfile(
      id: docId,
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'] ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      preferences: UserPreferences.fromJson(json['preferences'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'preferences': preferences.toJson(),
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    DateTime? updatedAt,
    UserPreferences? preferences,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      preferences: preferences ?? this.preferences,
    );
  }
}

class UserPreferences {
  final String defaultCurrency;
  final String themeMode; // light, dark, system
  final String language; // ar, en

  UserPreferences({
    this.defaultCurrency = 'EGP',
    this.themeMode = 'dark',
    this.language = 'ar',
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      defaultCurrency: json['defaultCurrency'] ?? 'EGP',
      themeMode: json['themeMode'] ?? 'dark',
      language: json['language'] ?? 'ar',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'defaultCurrency': defaultCurrency,
      'themeMode': themeMode,
      'language': language,
    };
  }
}
