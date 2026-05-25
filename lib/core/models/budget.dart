import 'package:cloud_firestore/cloud_firestore.dart';

class Budget {
  final String id;
  final String? spaceId; // Nullable - can apply globally to user or specific space
  final String? tagId; // Nullable - can apply to specific tag
  final int limitAmount; // Cents
  final int currentSpent; // Cents
  final String resetCron; // e.g. weekly reset cron
  final DateTime nextResetAt;
  final DateTime createdAt;

  Budget({
    required this.id,
    this.spaceId,
    this.tagId,
    required this.limitAmount,
    required this.currentSpent,
    required this.resetCron,
    required this.nextResetAt,
    required this.createdAt,
  });

  factory Budget.fromJson(Map<String, dynamic> json, String docId) {
    return Budget(
      id: docId,
      spaceId: json['spaceId'],
      tagId: json['tagId'],
      limitAmount: json['limitAmount'] ?? 0,
      currentSpent: json['currentSpent'] ?? 0,
      resetCron: json['resetCron'] ?? '0 0 * * 0',
      nextResetAt: (json['nextResetAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'spaceId': spaceId,
      'tagId': tagId,
      'limitAmount': limitAmount,
      'currentSpent': currentSpent,
      'resetCron': resetCron,
      'nextResetAt': Timestamp.fromDate(nextResetAt),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  double get progressPercentage {
    if (limitAmount == 0) return 0.0;
    final pct = currentSpent / limitAmount;
    return pct > 1.0 ? 1.0 : pct;
  }
}
