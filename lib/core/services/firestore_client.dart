import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction.dart';
import '../models/periodic_instance.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firestoreClientProvider = Provider<FirestoreClient>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return FirestoreClient(firestore);
});

class FirestoreClient {
  final FirebaseFirestore _firestore;

  FirestoreClient(this._firestore);

  // Path helpers
  DocumentReference _userDoc(String uid) => _firestore.collection('users').doc(uid);
  CollectionReference _transactionsCol(String uid) => _userDoc(uid).collection('transactions');
  CollectionReference _walletsCol(String uid) => _userDoc(uid).collection('wallets');
  CollectionReference _periodicInstancesCol(String uid) => _userDoc(uid).collection('periodic_instances');

  /// ACID Transaction: Add Transaction and update Wallet balance atomically
  Future<void> addTransaction({
    required String userId,
    required TransactionModel transaction,
  }) async {
    final walletRef = _walletsCol(userId).doc(transaction.walletId);
    final txRef = _transactionsCol(userId).doc();

    await _firestore.runTransaction((runTx) async {
      // 1. Read current wallet balance
      final walletSnap = await runTx.get(walletRef);
      if (!walletSnap.exists) {
        throw Exception("Wallet does not exist!");
      }

      final walletData = walletSnap.data() as Map<String, dynamic>;
      final currentBalance = walletData['currentBalance'] as int? ?? 0;
      final type = transaction.type;
      final amount = transaction.amount;

      // 2. Calculate new balance
      int newBalance = currentBalance;
      if (type == TransactionType.INCOME) {
        newBalance += amount;
      } else if (type == TransactionType.EXPENSE) {
        newBalance -= amount;
      } else if (type == TransactionType.TRANSFER) {
        // Transfers are handled with specific source/destination. 
        // For simplicity here, we assume expense/income wrappers.
        newBalance -= amount; 
      }

      // 3. Write changes
      runTx.update(walletRef, {'currentBalance': newBalance});
      
      // Store complete JSON model
      final txData = transaction.toJson();
      runTx.set(txRef, txData);
    });
  }

  /// ACID Transaction: Revert a transaction and restore original Wallet balance
  Future<void> deleteTransaction({
    required String userId,
    required TransactionModel transaction,
  }) async {
    final walletRef = _walletsCol(userId).doc(transaction.walletId);
    final txRef = _transactionsCol(userId).doc(transaction.id);

    await _firestore.runTransaction((runTx) async {
      // 1. Read current wallet balance
      final walletSnap = await runTx.get(walletRef);
      if (!walletSnap.exists) {
        throw Exception("Wallet does not exist!");
      }

      final walletData = walletSnap.data() as Map<String, dynamic>;
      final currentBalance = walletData['currentBalance'] as int? ?? 0;
      final type = transaction.type;
      final amount = transaction.amount;

      // 2. Revert balance calculations
      int restoredBalance = currentBalance;
      if (type == TransactionType.INCOME) {
        restoredBalance -= amount;
      } else if (type == TransactionType.EXPENSE) {
        restoredBalance += amount;
      } else if (type == TransactionType.TRANSFER) {
        restoredBalance += amount;
      }

      // 3. Update balance and delete transaction document
      runTx.update(walletRef, {'currentBalance': restoredBalance});
      runTx.delete(txRef);
    });
  }

  /// ACID Transaction: Resolve a pending periodic billing event
  Future<void> resolvePeriodicInstance({
    required String userId,
    required String instanceId,
    required TransactionModel transaction,
  }) async {
    final walletRef = _walletsCol(userId).doc(transaction.walletId);
    final txRef = _transactionsCol(userId).doc();
    final instanceRef = _periodicInstancesCol(userId).doc(instanceId);

    await _firestore.runTransaction((runTx) async {
      // 1. Read wallet
      final walletSnap = await runTx.get(walletRef);
      if (!walletSnap.exists) {
        throw Exception("Wallet does not exist!");
      }
      final currentBalance = (walletSnap.data() as Map<String, dynamic>)['currentBalance'] as int? ?? 0;

      // 2. Adjust balance
      int newBalance = currentBalance;
      if (transaction.type == TransactionType.INCOME) {
        newBalance += transaction.amount;
      } else {
        newBalance -= transaction.amount;
      }

      // 3. Save updates
      runTx.update(walletRef, {'currentBalance': newBalance});
      runTx.set(txRef, transaction.toJson());
      runTx.update(instanceRef, {
        'status': PeriodicInstanceStatus.RESOLVED.name,
        'resolvedTransactionId': txRef.id,
      });
    });
  }

  /// ACID Transaction: Undo a periodic resolution, resetting back to Pending
  Future<void> undoPeriodicResolution({
    required String userId,
    required String instanceId,
    required TransactionModel transaction,
  }) async {
    final walletRef = _walletsCol(userId).doc(transaction.walletId);
    final txRef = _transactionsCol(userId).doc(transaction.id);
    final instanceRef = _periodicInstancesCol(userId).doc(instanceId);

    await _firestore.runTransaction((runTx) async {
      // 1. Read wallet
      final walletSnap = await runTx.get(walletRef);
      if (!walletSnap.exists) {
        throw Exception("Wallet does not exist!");
      }
      final currentBalance = (walletSnap.data() as Map<String, dynamic>)['currentBalance'] as int? ?? 0;

      // 2. Revert balance
      int restoredBalance = currentBalance;
      if (transaction.type == TransactionType.INCOME) {
        restoredBalance -= transaction.amount;
      } else {
        restoredBalance += transaction.amount;
      }

      // 3. Commit undo changes
      runTx.update(walletRef, {'currentBalance': restoredBalance});
      runTx.delete(txRef);
      runTx.update(instanceRef, {
        'status': PeriodicInstanceStatus.PENDING.name,
        'resolvedTransactionId': FieldValue.delete(),
      });
    });
  }
}
