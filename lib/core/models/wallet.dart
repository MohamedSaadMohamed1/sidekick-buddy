import 'package:cloud_firestore/cloud_firestore.dart';

enum WalletType {
  CASH,
  BANK,
  CREDIT,
  INVESTMENT,
  CUSTOM_ASSET
}

class Wallet {
  final String id;
  final String name;
  final WalletType type;
  final String currencyOrUnit; // e.g. EGP, USD, GRAMS, BTC
  final int currentBalance; // Stored in lowest denominator (e.g. cents)
  final DateTime createdAt;

  Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.currencyOrUnit,
    required this.currentBalance,
    required this.createdAt,
  });

  factory Wallet.fromJson(Map<String, dynamic> json, String docId) {
    return Wallet(
      id: docId,
      name: json['name'] ?? '',
      type: WalletType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WalletType.CASH,
      ),
      currencyOrUnit: json['currencyOrUnit'] ?? 'EGP',
      currentBalance: json['currentBalance'] ?? 0,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type.name,
      'currencyOrUnit': currencyOrUnit,
      'currentBalance': currentBalance,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Wallet copyWith({
    String? name,
    WalletType? type,
    String? currencyOrUnit,
    int? currentBalance,
  }) {
    return Wallet(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      currencyOrUnit: currencyOrUnit ?? this.currencyOrUnit,
      currentBalance: currentBalance ?? this.currentBalance,
      createdAt: createdAt,
    );
  }
}
