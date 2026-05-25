import 'package:cloud_firestore/cloud_firestore.dart';

class PeriodicBlueprint {
  final String id;
  final String walletId;
  final String spaceId;
  final int amount; // Cents
  final String type; // INCOME, EXPENSE
  final String cronExpression;
  final bool isActive;
  final bool autoCommit;
  final DateTime createdAt;

  PeriodicBlueprint({
    required this.id,
    required this.walletId,
    required this.spaceId,
    required this.amount,
    required this.type,
    required this.cronExpression,
    required this.isActive,
    required this.autoCommit,
    required this.createdAt,
  });

  factory PeriodicBlueprint.fromJson(Map<String, dynamic> json, String docId) {
    return PeriodicBlueprint(
      id: docId,
      walletId: json['walletId'] ?? '',
      spaceId: json['spaceId'] ?? '',
      amount: json['amount'] ?? 0,
      type: json['type'] ?? 'EXPENSE',
      cronExpression: json['cronExpression'] ?? '0 0 * * *',
      isActive: json['isActive'] ?? true,
      autoCommit: json['autoCommit'] ?? false,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'walletId': walletId,
      'spaceId': spaceId,
      'amount': amount,
      'type': type,
      'cronExpression': cronExpression,
      'isActive': isActive,
      'autoCommit': autoCommit,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
