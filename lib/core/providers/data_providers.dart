import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../models/wallet.dart';
import '../models/transaction.dart';
import '../models/budget.dart';
import '../models/periodic_instance.dart';
import '../models/space.dart';
import '../models/tag.dart';
import '../models/periodic_blueprint.dart';

// Current active user ID (Demo default)
final userIdProvider = Provider<String>((ref) => 'demo_user_123');

// Mode toggle: true = use real-time Firestore, false = high-fidelity local memory demo mode
final isRealFirebaseModeProvider = StateProvider<bool>((ref) => false);

// ----------------------------------------------------
// LOCAL DEMO STATE MANAGEMENT
// ----------------------------------------------------

class DemoState {
  final UserProfile profile;
  final List<Wallet> wallets;
  final List<Space> spaces;
  final List<Tag> tags;
  final List<TransactionModel> transactions;
  final List<Budget> budgets;
  final List<PeriodicInstance> periodicInstances;
  final List<PeriodicBlueprint> periodicBlueprints;

  DemoState({
    required this.profile,
    required this.wallets,
    required this.spaces,
    required this.tags,
    required this.transactions,
    required this.budgets,
    required this.periodicInstances,
    required this.periodicBlueprints,
  });

  DemoState copyWith({
    UserProfile? profile,
    List<Wallet>? wallets,
    List<Space>? spaces,
    List<Tag>? tags,
    List<TransactionModel>? transactions,
    List<Budget>? budgets,
    List<PeriodicInstance>? periodicInstances,
    List<PeriodicBlueprint>? periodicBlueprints,
  }) {
    return DemoState(
      profile: profile ?? this.profile,
      wallets: wallets ?? this.wallets,
      spaces: spaces ?? this.spaces,
      tags: tags ?? this.tags,
      transactions: transactions ?? this.transactions,
      budgets: budgets ?? this.budgets,
      periodicInstances: periodicInstances ?? this.periodicInstances,
      periodicBlueprints: periodicBlueprints ?? this.periodicBlueprints,
    );
  }
}

class DemoStateNotifier extends StateNotifier<DemoState> {
  DemoStateNotifier() : super(_initialDemoState());

  static DemoState _initialDemoState() {
    final now = DateTime.now();
    final pSpace = Space(id: 'sp_1', name: 'شخصي', icon: 'person_rounded', color: '#6C5CE7', createdAt: now);
    final fSpace = Space(id: 'sp_2', name: 'عائلي', icon: 'family_restroom_rounded', color: '#00CEC9', createdAt: now);

    final tagFood = Tag(id: 'tg_1', name: 'طعام ومطاعم', color: '#FF7675', icon: 'restaurant_rounded', createdAt: now);
    final tagBills = Tag(id: 'tg_2', name: 'فواتير واشتراكات', color: '#0984E3', icon: 'receipt_long_rounded', createdAt: now);
    final tagInvestment = Tag(id: 'tg_3', name: 'استثمار ومدخرات', color: '#2ECC71', icon: 'trending_up_rounded', createdAt: now);

    final walletCash = Wallet(id: 'wl_1', name: 'كاش محفظة الجيب', type: WalletType.CASH, currencyOrUnit: 'EGP', currentBalance: 450000, createdAt: now); // 4500.00 EGP
    final walletBank = Wallet(id: 'wl_2', name: 'الحساب الجاري CIB', type: WalletType.BANK, currencyOrUnit: 'EGP', currentBalance: 9800000, createdAt: now); // 98000.00 EGP
    final walletGold = Wallet(id: 'wl_3', name: 'مخزون سبائك الذهب', type: WalletType.CUSTOM_ASSET, currencyOrUnit: 'GRAMS', currentBalance: 50, createdAt: now); // 50 grams
    final walletCrypto = Wallet(id: 'wl_4', name: 'محفظة Binance (BTC)', type: WalletType.INVESTMENT, currencyOrUnit: 'BTC', currentBalance: 12000, createdAt: now); // 0.12 BTC

    return DemoState(
      profile: UserProfile(
        id: 'demo_user_123',
        name: 'محمد إبراهيم',
        email: 'mohamed@sidekick.dev',
        phone: '+201012345678',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
        preferences: UserPreferences(defaultCurrency: 'EGP', themeMode: 'dark', language: 'ar'),
      ),
      wallets: [walletCash, walletBank, walletGold, walletCrypto],
      spaces: [pSpace, fSpace],
      tags: [tagFood, tagBills, tagInvestment],
      transactions: [
        TransactionModel(
          id: 'tx_1',
          walletId: 'wl_1',
          spaceId: 'sp_1',
          type: TransactionType.EXPENSE,
          amount: 28000, // 280 EGP
          date: now.subtract(const Duration(hours: 2)),
          note: 'عشاء مع الأصدقاء',
          tagIds: ['tg_1'],
          createdAt: now,
        ),
        TransactionModel(
          id: 'tx_2',
          walletId: 'wl_2',
          spaceId: 'sp_2',
          type: TransactionType.EXPENSE,
          amount: 145000, // 1450 EGP
          date: now.subtract(const Duration(days: 1)),
          note: 'فاتورة الإنترنت المنزلي WE',
          tagIds: ['tg_2'],
          isPeriodicInstance: true,
          periodicId: 'pr_1',
          createdAt: now,
        ),
        TransactionModel(
          id: 'tx_3',
          walletId: 'wl_2',
          spaceId: 'sp_1',
          type: TransactionType.INCOME,
          amount: 3200000, // 32000 EGP
          date: now.subtract(const Duration(days: 4)),
          note: 'المرتب الشهري الأساسي',
          tagIds: ['tg_3'],
          createdAt: now,
        ),
      ],
      budgets: [
        Budget(
          id: 'bd_1',
          spaceId: 'sp_1',
          tagId: 'tg_1',
          limitAmount: 500000, // 5000 EGP
          currentSpent: 125000, // 1250 EGP
          resetCron: '0 0 * * 0',
          nextResetAt: now.add(const Duration(days: 3)),
          createdAt: now,
        ),
        Budget(
          id: 'bd_2',
          spaceId: 'sp_2',
          tagId: 'tg_2',
          limitAmount: 300000, // 3000 EGP
          currentSpent: 220000, // 2200 EGP
          resetCron: '0 0 1 * *',
          nextResetAt: now.add(const Duration(days: 11)),
          createdAt: now,
        ),
      ],
      periodicInstances: [
        PeriodicInstance(
          id: 'pi_1',
          blueprintId: 'pr_1',
          expectedCycleTime: now.add(const Duration(days: 1)),
          status: PeriodicInstanceStatus.PENDING,
          createdAt: now,
        ),
      ],
      periodicBlueprints: [
        PeriodicBlueprint(
          id: 'pr_1',
          walletId: 'wl_2',
          spaceId: 'sp_2',
          amount: 14500,
          type: 'EXPENSE',
          cronExpression: '0 0 1 * *',
          isActive: true,
          autoCommit: false,
          createdAt: now,
        ),
        PeriodicBlueprint(
          id: 'pr_2',
          walletId: 'wl_2',
          spaceId: 'sp_1',
          amount: 25000,
          type: 'EXPENSE',
          cronExpression: '0 0 18 * *',
          isActive: true,
          autoCommit: true,
          createdAt: now,
        ),
        PeriodicBlueprint(
          id: 'pr_3',
          walletId: 'wl_2',
          spaceId: 'sp_1',
          amount: 120000,
          type: 'EXPENSE',
          cronExpression: '0 0 * */3 *',
          isActive: true,
          autoCommit: false,
          createdAt: now,
        ),
      ],
    );
  }

  void addDemoTransaction(TransactionModel tx) {
    // 1. Add transaction to ledger
    final newTransactions = [tx, ...state.transactions];

    // 2. Adjust wallet balance
    final newWallets = state.wallets.map((wallet) {
      if (wallet.id == tx.walletId) {
        int updatedBalance = wallet.currentBalance;
        if (tx.type == TransactionType.INCOME) {
          updatedBalance += tx.amount;
        } else if (tx.type == TransactionType.EXPENSE) {
          updatedBalance -= tx.amount;
        }
        return wallet.copyWith(currentBalance: updatedBalance);
      }
      return wallet;
    }).toList();

    // 3. Adjust budgets spent if space/tag matches
    final newBudgets = state.budgets.map((budget) {
      if (tx.type == TransactionType.EXPENSE &&
          budget.spaceId == tx.spaceId &&
          tx.tagIds.contains(budget.tagId)) {
        return Budget(
          id: budget.id,
          spaceId: budget.spaceId,
          tagId: budget.tagId,
          limitAmount: budget.limitAmount,
          currentSpent: budget.currentSpent + tx.amount,
          resetCron: budget.resetCron,
          nextResetAt: budget.nextResetAt,
          createdAt: budget.createdAt,
        );
      }
      return budget;
    }).toList();

    state = state.copyWith(
      transactions: newTransactions,
      wallets: newWallets,
      budgets: newBudgets,
    );
  }

  void updateCountryAndCurrency(String currencyCode) {
    final newProfile = state.profile.copyWith(
      preferences: UserPreferences(
        defaultCurrency: currencyCode,
        themeMode: state.profile.preferences.themeMode,
        language: state.profile.preferences.language,
      ),
    );

    final newWallets = state.wallets.map((w) {
      if (w.id == 'wl_1' || w.id == 'wl_2') {
        return w.copyWith(currencyOrUnit: currencyCode);
      }
      return w;
    }).toList();

    state = state.copyWith(
      profile: newProfile,
      wallets: newWallets,
    );
  }

  void updateLanguage(String lang) {
    final newProfile = state.profile.copyWith(
      preferences: UserPreferences(
        defaultCurrency: state.profile.preferences.defaultCurrency,
        themeMode: state.profile.preferences.themeMode,
        language: lang,
      ),
    );
    state = state.copyWith(profile: newProfile);
  }

  void resolveDemoPeriodicInstance(String instanceId, TransactionModel tx) {
    // 1. Resolve periodic status
    final newInstances = state.periodicInstances.map((pi) {
      if (pi.id == instanceId) {
        return PeriodicInstance(
          id: pi.id,
          blueprintId: pi.blueprintId,
          expectedCycleTime: pi.expectedCycleTime,
          status: PeriodicInstanceStatus.RESOLVED,
          resolvedTransactionId: tx.id,
          createdAt: pi.createdAt,
        );
      }
      return pi;
    }).toList();

    state = state.copyWith(periodicInstances: newInstances);
    addDemoTransaction(tx);
  }

  void deleteDemoTransaction(TransactionModel tx) {
    final newTransactions = state.transactions.where((t) => t.id != tx.id).toList();

    // Revert wallet
    final newWallets = state.wallets.map((wallet) {
      if (wallet.id == tx.walletId) {
        int updatedBalance = wallet.currentBalance;
        if (tx.type == TransactionType.INCOME) {
          updatedBalance -= tx.amount;
        } else if (tx.type == TransactionType.EXPENSE) {
          updatedBalance += tx.amount;
        }
        return wallet.copyWith(currentBalance: updatedBalance);
      }
      return wallet;
    }).toList();

    // Revert budget
    final newBudgets = state.budgets.map((budget) {
      if (tx.type == TransactionType.EXPENSE &&
          budget.spaceId == tx.spaceId &&
          tx.tagIds.contains(budget.tagId)) {
        return Budget(
          id: budget.id,
          spaceId: budget.spaceId,
          tagId: budget.tagId,
          limitAmount: budget.limitAmount,
          currentSpent: budget.currentSpent - tx.amount,
          resetCron: budget.resetCron,
          nextResetAt: budget.nextResetAt,
          createdAt: budget.createdAt,
        );
      }
      return budget;
    }).toList();

    state = state.copyWith(
      transactions: newTransactions,
      wallets: newWallets,
      budgets: newBudgets,
    );
  }

  void updateProfileDetails(String name, String email, String phone) {
    final newProfile = state.profile.copyWith(
      name: name,
      email: email.isNotEmpty ? email : null,
      phone: phone,
      updatedAt: DateTime.now(),
    );
    state = state.copyWith(profile: newProfile);
  }

  void updateWalletDetails(String id, String name, int balance) {
    final newWallets = state.wallets.map((w) {
      if (w.id == id) {
        return w.copyWith(name: name, currentBalance: balance);
      }
      return w;
    }).toList();
    state = state.copyWith(wallets: newWallets);
  }

  void updatePeriodicBlueprint(String id, {required int amount, required bool autoCommit}) {
    final newBlueprints = state.periodicBlueprints.map((bp) {
      if (bp.id == id) {
        return PeriodicBlueprint(
          id: bp.id,
          walletId: bp.walletId,
          spaceId: bp.spaceId,
          amount: amount,
          type: bp.type,
          cronExpression: bp.cronExpression,
          isActive: bp.isActive,
          autoCommit: autoCommit,
          createdAt: bp.createdAt,
        );
      }
      return bp;
    }).toList();
    state = state.copyWith(periodicBlueprints: newBlueprints);
  }

  void addPeriodicBlueprint(PeriodicBlueprint bp) {
    state = state.copyWith(periodicBlueprints: [...state.periodicBlueprints, bp]);
  }

  void deletePeriodicBlueprint(String id) {
    final newBlueprints = state.periodicBlueprints.where((bp) => bp.id != id).toList();
    state = state.copyWith(periodicBlueprints: newBlueprints);
  }
}

// Singleton global provider for local demo state
final demoStateProvider = StateNotifierProvider<DemoStateNotifier, DemoState>((ref) {
  return DemoStateNotifier();
});

// ----------------------------------------------------
// RELATIONAL DATA SELECTORS (FALLBACK COMPATIBLE)
// ----------------------------------------------------

final userProfileStreamProvider = StreamProvider<UserProfile>((ref) {
  final isFirebase = ref.watch(isRealFirebaseModeProvider);
  if (!isFirebase) {
    final demo = ref.watch(demoStateProvider);
    return Stream.value(demo.profile);
  }
  // Firebase client implementation...
  return const Stream.empty();
});

final walletsProvider = Provider<List<Wallet>>((ref) {
  final isFirebase = ref.watch(isRealFirebaseModeProvider);
  if (!isFirebase) {
    return ref.watch(demoStateProvider).wallets;
  }
  return []; // Fallback empty
});

final transactionsProvider = Provider<List<TransactionModel>>((ref) {
  final isFirebase = ref.watch(isRealFirebaseModeProvider);
  if (!isFirebase) {
    return ref.watch(demoStateProvider).transactions;
  }
  return [];
});

final budgetsProvider = Provider<List<Budget>>((ref) {
  final isFirebase = ref.watch(isRealFirebaseModeProvider);
  if (!isFirebase) {
    return ref.watch(demoStateProvider).budgets;
  }
  return [];
});

final periodicInstancesProvider = Provider<List<PeriodicInstance>>((ref) {
  final isFirebase = ref.watch(isRealFirebaseModeProvider);
  if (!isFirebase) {
    return ref.watch(demoStateProvider).periodicInstances;
  }
  return [];
});

final spacesProvider = Provider<List<Space>>((ref) {
  return ref.watch(demoStateProvider).spaces;
});

final tagsProvider = Provider<List<Tag>>((ref) {
  return ref.watch(demoStateProvider).tags;
});

final periodicBlueprintsProvider = Provider<List<PeriodicBlueprint>>((ref) {
  return ref.watch(demoStateProvider).periodicBlueprints;
});
