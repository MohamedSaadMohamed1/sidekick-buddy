import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType {
  INCOME,
  EXPENSE,
  TRANSFER
}

class TransactionModel {
  final String id;
  final String walletId;
  final String spaceId;
  final TransactionType type;
  final int amount; // Stored in cents/lowest denominator
  final double assetQuantity; // Used if non-cash, e.g. 5.5 grams of gold
  final DateTime date;
  final String note;
  final List<String> tagIds;
  final bool isPeriodicInstance;
  final String? periodicId; // Link to Periodic Blueprint
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.walletId,
    required this.spaceId,
    required this.type,
    required this.amount,
    this.assetQuantity = 0.0,
    required this.date,
    this.note = '',
    required this.tagIds,
    this.isPeriodicInstance = false,
    this.periodicId,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json, String docId) {
    return TransactionModel(
      id: docId,
      walletId: json['walletId'] ?? '',
      spaceId: json['spaceId'] ?? '',
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.EXPENSE,
      ),
      amount: json['amount'] ?? 0,
      assetQuantity: (json['assetQuantity'] as num?)?.toDouble() ?? 0.0,
      date: (json['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: json['note'] ?? '',
      tagIds: List<String>.from(json['tagIds'] ?? []),
      isPeriodicInstance: json['isPeriodicInstance'] ?? false,
      periodicId: json['periodicId'],
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'walletId': walletId,
      'spaceId': spaceId,
      'type': type.name,
      'amount': amount,
      'assetQuantity': assetQuantity,
      'date': Timestamp.fromDate(date),
      'note': note,
      'tagIds': tagIds,
      'isPeriodicInstance': isPeriodicInstance,
      'periodicId': periodicId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
