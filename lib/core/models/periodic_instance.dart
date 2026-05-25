import 'package:cloud_firestore/cloud_firestore.dart';

enum PeriodicInstanceStatus {
  PENDING,
  RESOLVED,
  RESOLVED_EARLY,
  SKIPPED
}

class PeriodicInstance {
  final String id;
  final String blueprintId;
  final DateTime expectedCycleTime;
  final PeriodicInstanceStatus status;
  final String? resolvedTransactionId; // Link to confirmed transaction
  final DateTime createdAt;

  PeriodicInstance({
    required this.id,
    required this.blueprintId,
    required this.expectedCycleTime,
    required this.status,
    this.resolvedTransactionId,
    required this.createdAt,
  });

  factory PeriodicInstance.fromJson(Map<String, dynamic> json, String docId) {
    return PeriodicInstance(
      id: docId,
      blueprintId: json['blueprintId'] ?? '',
      expectedCycleTime: (json['expectedCycleTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: PeriodicInstanceStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PeriodicInstanceStatus.PENDING,
      ),
      resolvedTransactionId: json['resolvedTransactionId'],
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'blueprintId': blueprintId,
      'expectedCycleTime': Timestamp.fromDate(expectedCycleTime),
      'status': status.name,
      'resolvedTransactionId': resolvedTransactionId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
