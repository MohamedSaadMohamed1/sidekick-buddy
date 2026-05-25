import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/models/transaction.dart';
import '../../../core/models/wallet.dart';
import '../../../core/models/periodic_instance.dart';
import '../../../core/models/budget.dart';
import '../../../core/models/tag.dart';
import '../../../core/models/space.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/widgets/user_profile_sheet.dart';
import '../../../core/widgets/notifications_sheet.dart';


class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String selectedSpaceId = 'sp_1'; // Active space filter (شخصي / عائلي)

  @override
  Widget build(BuildContext context) {
    final demoState = ref.watch(demoStateProvider);
    final wallets = demoState.wallets;
    final transactions = demoState.transactions.where((tx) => tx.spaceId == selectedSpaceId).toList();
    final budgets = demoState.budgets.where((b) => b.spaceId == selectedSpaceId).toList();
    final pendingInstances = demoState.periodicInstances.where((pi) => pi.status == PeriodicInstanceStatus.PENDING).toList();

    // Calculate total assets in default currency
    final defaultCurrency = demoState.profile.preferences.defaultCurrency;
    final language = demoState.profile.preferences.language;
    
    int totalCashDefault = 0;
    for (var w in wallets) {
      if (w.currencyOrUnit == defaultCurrency) {
        totalCashDefault += w.currentBalance;
      }
    }

    // Calculate total expenses for the selected space
    int spaceExpenses = 0;
    for (var tx in transactions) {
      if (tx.type == TransactionType.EXPENSE) {
        spaceExpenses += tx.amount;
      }
    }

    return Directionality(
      textDirection: language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(

          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER (USER PROFILE & SPACE PICKER)
                _buildHeader(context, demoState.profile),
                const SizedBox(height: 25),

                // SPACE FILTER TOGGLE (Premium modern pill selection)
                _buildSpacePicker(demoState.spaces, language),
                const SizedBox(height: 25),

                // 2. MAIN BALANCES (NET WORTH & MONTHLY SPENT GLASS CARDS)
                _buildBalanceSummary(totalCashDefault, spaceExpenses, defaultCurrency, language),
                const SizedBox(height: 30),

                // 3. PENDING BILLS ALERT (PERIODIC ENGINE TRIGGER ACTION)
                if (pendingInstances.isNotEmpty) ...[
                  _buildPendingBillsAlert(pendingInstances[0], wallets, defaultCurrency, language),
                  const SizedBox(height: 30),
                ],

                // 4. ANALYTICS CHART (SPENDING HISTORY CURVE - MONARCH MONEY INSPIRED)
                Text(
                  L10n.translate('weekly_analytics', language),
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 15),
                _buildSpendingChart(transactions),
                const SizedBox(height: 30),

                // 5. BUDGET WHEELS (CIRCULAR TARGET COMPLIANCE)
                Text(
                  L10n.translate('assigned_budgets', language),
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 15),
                _buildBudgetsRow(budgets, demoState.tags, defaultCurrency, language),
                const SizedBox(height: 40),

                // QUICK ACTION BUTTON
                Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => _showQuickAddTransactionSheet(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: AppColors.purpleMintGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonPurple.withOpacity(0.4),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_rounded, color: Colors.black, size: 24),
                              const SizedBox(width: 8),
                              Text(
                                L10n.translate('quick_record', language),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .animate(onPlay: (controller) => controller.repeat(reverse: true))
                .scale(begin: const Offset(1, 1), end: const Offset(1.025, 1.025), duration: 1500.ms, curve: Curves.easeInOut)
                .then(delay: 2.seconds)
                .shimmer(duration: 1800.ms, color: Colors.white.withOpacity(0.25)),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCountrySelectorSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const CountryCurrencySelectorSheet();
      },
    );
  }

  Widget _buildHeader(BuildContext context, UserProfile profile) {
    final language = profile.preferences.language;
    String countryFlag = '🇪🇬';
    switch (profile.preferences.defaultCurrency) {
      case 'EGP':
        countryFlag = '🇪🇬';
        break;
      case 'SAR':
        countryFlag = '🇸🇦';
        break;
      case 'AED':
        countryFlag = '🇦🇪';
        break;
      case 'KWD':
        countryFlag = '🇰🇼';
        break;
      case 'QAR':
        countryFlag = '🇶🇦';
        break;
      case 'USD':
        countryFlag = '🇺🇸';
        break;
      case 'EUR':
        countryFlag = '🇪🇺';
        break;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => _showUserProfileSheet(context),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.neonPurple, width: 2),
                    image: const DecorationImage(
                      image: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=256'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .scale(begin: const Offset(1.0, 1.0), end: const Offset(1.04, 1.04), duration: 2200.ms, curve: Curves.easeInOut),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.translate('welcome', language),
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
                Text(
                  profile.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                final nextLang = language == 'ar' ? 'en' : 'ar';
                ref.read(demoStateProvider.notifier).updateLanguage(nextLang);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.neonPurple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.neonPurple.withOpacity(0.3)),
                ),
                child: Text(
                  language == 'ar' ? 'EN' : 'عربي',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _showCountrySelectorSheet(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardBorder.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Text(countryFlag, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text(
                      profile.preferences.defaultCurrency,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => _showNotificationsSheet(context),
              icon: const Icon(Icons.notifications_active_rounded, color: AppColors.neonPurple),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildSpacePicker(List<Space> spaces, String language) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        children: spaces.map((space) {
          final isSelected = space.id == selectedSpaceId;
          final localizedName = space.name == 'شخصي'
              ? L10n.translate('personal', language)
              : space.name == 'عائلي'
                  ? L10n.translate('family', language)
                  : space.name;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedSpaceId = space.id;
                });
              },
              child: AnimatedContainer(
                duration: 300.ms,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isSelected ? AppColors.neonPurple.withOpacity(0.15) : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? AppColors.neonPurple.withOpacity(0.3) : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      space.id == 'sp_1' ? Icons.person_rounded : Icons.people_rounded,
                      color: isSelected ? AppColors.neonMint : AppColors.textSecondary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      localizedName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ).animate().slideY(begin: -0.1, duration: 400.ms);
  }

  Widget _buildBalanceSummary(int totalAssets, int spaceExpenses, String currency, String language) {
    final currencyFormatter = NumberFormat.currency(locale: 'en', symbol: '$currency ', decimalDigits: 0);
    
    return Row(
      children: [
        // 1. Assets Card
        Expanded(
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            borderColor: AppColors.neonMint.withOpacity(0.2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.neonMint.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.neonMint, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      L10n.translate('net_worth', language),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  currencyFormatter.format(totalAssets / 100),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontFamily: 'Outfit',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  L10n.translate('month_change', language),
                  style: const TextStyle(fontSize: 10, color: AppColors.neonGreen),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 15),
        // 2. Expenses Card
        Expanded(
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            borderColor: AppColors.neonPurple.withOpacity(0.2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.neonPurple.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.trending_down_rounded, color: AppColors.neonPurple, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      L10n.translate('monthly_spent', language),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  currencyFormatter.format(spaceExpenses / 100),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontFamily: 'Outfit',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  L10n.translate('budget_total', language),
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms, duration: 500.ms);
  }

  Widget _buildPendingBillsAlert(PeriodicInstance instance, List<Wallet> wallets, String currency, String language) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderColor: AppColors.neonPink.withOpacity(0.3),
      gradientColors: [
        AppColors.neonPink.withOpacity(0.08),
        AppColors.neonPurple.withOpacity(0.02),
      ],
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.neonPink.withOpacity(0.15),
            ),
            child: const Icon(Icons.bolt_rounded, color: AppColors.neonPink, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.translate('pending_bills_title', language),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  '${L10n.translate('pending_bill_desc', language)} $currency',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Confirm pay periodic ACID action
              final now = DateTime.now();
              final tx = TransactionModel(
                id: const Uuid().v4(),
                walletId: 'wl_2', // CID Bank account
                spaceId: 'sp_2', // Family Space
                type: TransactionType.EXPENSE,
                amount: 14500, // 145 EGP/SAR/etc
                date: now,
                note: L10n.translate('toast_tx_note', language),
                tagIds: ['tg_2'],
                isPeriodicInstance: true,
                periodicId: 'pr_1',
                createdAt: now,
              );
              ref.read(demoStateProvider.notifier).resolveDemoPeriodicInstance(instance.id, tx);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppColors.neonGreen),
                      const SizedBox(width: 10),
                      Text(L10n.translate('bill_paid_success', language)),
                    ],
                  ),
                  backgroundColor: AppColors.cardBackground,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonPink,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 0,
            ),
            child: Text(
              L10n.translate('confirm_payment', language),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    ).animate().shake(delay: 500.ms, duration: 600.ms);
  }

  Widget _buildSpendingChart(List<TransactionModel> transactions) {
    // Mock graphical spots based on ledger records
    List<FlSpot> spots = const [
      FlSpot(0, 100),
      FlSpot(1, 400),
      FlSpot(2, 280),
      FlSpot(3, 560),
      FlSpot(4, 300),
      FlSpot(5, 800),
      FlSpot(6, 450),
    ];

    if (transactions.isNotEmpty) {
      // Calculate real dynamic spots if applicable
    }

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: 1000,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              gradient: const LinearGradient(
                colors: [AppColors.neonPurple, AppColors.neonMint],
              ),
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.neonPurple.withOpacity(0.2),
                    AppColors.neonMint.withOpacity(0.01),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 600.ms).slideY(begin: 0.1, end: 0.0, curve: Curves.easeOutQuad);
  }

  Widget _buildBudgetsRow(List<Budget> budgets, List<Tag> tags, String currency, String language) {
    if (budgets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Text(L10n.translate('no_budgets', language), style: const TextStyle(color: AppColors.textSecondary)),
      );
    }

    return Row(
      children: budgets.asMap().entries.map((entry) {
        final index = entry.key;
        final b = entry.value;
        final tag = tags.firstWhere((t) => t.id == b.tagId, orElse: () => Tag(id: '', name: 'عام', color: '#FFF', icon: '', createdAt: DateTime.now()));
        final spentPct = b.progressPercentage;
        final color = Color(int.parse(tag.color.replaceAll('#', '0xFF')));

        return Expanded(
          child: GlassContainer(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.0, end: spentPct),
                        duration: 1200.ms,
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 6,
                            backgroundColor: AppColors.cardBorder,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          );
                        },
                      ),
                      Text(
                        '${(spentPct * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  getLocalizedTagName(tag.name, language),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  '${b.currentSpent / 100} / ${b.limitAmount / 100} $currency',
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontFamily: 'Outfit'),
                ),
              ],
            ),
          ).animate()
           .fadeIn(delay: (250 + index * 150).ms, duration: 500.ms)
           .scale(begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
        );
      }).toList(),
    );
  }

  void _showQuickAddTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return QuickAddTransactionSheet(activeSpaceId: selectedSpaceId);
      },
    );
  }

  void _showUserProfileSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const UserProfileSheet();
      },
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const NotificationsSheet();
      },
    );
  }
}

class QuickAddTransactionSheet extends ConsumerStatefulWidget {
  final String activeSpaceId;
  const QuickAddTransactionSheet({super.key, required this.activeSpaceId});

  @override
  ConsumerState<QuickAddTransactionSheet> createState() => _QuickAddTransactionSheetState();
}

class _QuickAddTransactionSheetState extends ConsumerState<QuickAddTransactionSheet> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  late String selectedWalletId;
  late String selectedSpaceId;
  late String selectedTagId;
  TransactionType selectedType = TransactionType.EXPENSE;

  @override
  void initState() {
    super.initState();
    selectedSpaceId = widget.activeSpaceId;
    selectedWalletId = 'wl_1';
    selectedTagId = 'tg_1';
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant_rounded':
        return Icons.restaurant_rounded;
      case 'receipt_long_rounded':
        return Icons.receipt_long_rounded;
      case 'trending_up_rounded':
        return Icons.trending_up_rounded;
      case 'person_rounded':
        return Icons.person_rounded;
      case 'family_restroom_rounded':
        return Icons.family_restroom_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  IconData _getWalletIcon(WalletType type) {
    switch (type) {
      case WalletType.CASH:
        return Icons.attach_money_rounded;
      case WalletType.BANK:
        return Icons.account_balance_rounded;
      case WalletType.CUSTOM_ASSET:
        return Icons.insights_rounded;
      case WalletType.INVESTMENT:
        return Icons.currency_bitcoin_rounded;
      case WalletType.CREDIT:
        return Icons.credit_card_rounded;
    }
  }

  Color _getWalletColor(WalletType type) {
    switch (type) {
      case WalletType.CASH:
        return AppColors.neonGreen;
      case WalletType.BANK:
        return AppColors.neonMint;
      case WalletType.CUSTOM_ASSET:
        return AppColors.neonGold;
      case WalletType.INVESTMENT:
        return AppColors.neonPink;
      case WalletType.CREDIT:
        return AppColors.neonPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets.bottom;
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final defaultCurrency = demoState.profile.preferences.defaultCurrency;
    
    final wallets = demoState.wallets;
    final tags = demoState.tags;
    final spaces = demoState.spaces;
    
    return GlassContainer(
      borderRadius: 30,
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + padding),
      borderColor: AppColors.neonPurple.withOpacity(0.3),
      gradientColors: [
        AppColors.cardBackground.withOpacity(0.95),
        AppColors.background.withOpacity(0.98),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            L10n.translate('add_tx_title', language),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 20),

          // TRANSACTION TYPE PICKER (INCOME / EXPENSE)
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(L10n.translate('expense', language))),
                  selected: selectedType == TransactionType.EXPENSE,
                  onSelected: (val) {
                    setState(() {
                      selectedType = TransactionType.EXPENSE;
                    });
                  },
                  selectedColor: AppColors.neonRed.withOpacity(0.2),
                  checkmarkColor: AppColors.neonRed,
                  labelStyle: TextStyle(
                    color: selectedType == TransactionType.EXPENSE ? AppColors.neonRed : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(L10n.translate('income', language))),
                  selected: selectedType == TransactionType.INCOME,
                  onSelected: (val) {
                    setState(() {
                      selectedType = TransactionType.INCOME;
                    });
                  },
                  selectedColor: AppColors.neonGreen.withOpacity(0.2),
                  checkmarkColor: AppColors.neonGreen,
                  labelStyle: TextStyle(
                    color: selectedType == TransactionType.INCOME ? AppColors.neonGreen : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // AMOUNT INPUT
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontFamily: 'Outfit'),
            decoration: InputDecoration(
              hintText: '0.00 $defaultCurrency',
              hintStyle: const TextStyle(color: AppColors.textMuted, fontFamily: 'Outfit'),
              filled: true,
              fillColor: AppColors.cardBorder.withOpacity(0.3),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
          const SizedBox(height: 20),

          // WALLET SELECTION ROW
          Text(
            L10n.translate('wallet_source', language),
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: wallets.length,
              itemBuilder: (context, index) {
                final wallet = wallets[index];
                final isSelected = wallet.id == selectedWalletId;
                final color = _getWalletColor(wallet.type);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedWalletId = wallet.id;
                    });
                  },
                  child: AnimatedScale(
                    scale: isSelected ? 1.07 : 1.0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(left: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: isSelected ? color.withOpacity(0.15) : AppColors.cardBorder.withOpacity(0.3),
                        border: Border.all(
                          color: isSelected ? color : AppColors.cardBorder.withOpacity(0.5),
                          width: 1.5,
                        ),
                        boxShadow: isSelected ? [
                          BoxShadow(color: color.withOpacity(0.15), blurRadius: 8),
                        ] : [],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getWalletIcon(wallet.type), size: 18, color: isSelected ? color : AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            getLocalizedWalletName(wallet.name, language),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // CATEGORY SELECTION ROW
          Text(
            L10n.translate('category', language),
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: tags.length,
              itemBuilder: (context, index) {
                final tag = tags[index];
                final isSelected = tag.id == selectedTagId;
                final color = Color(int.parse(tag.color.replaceAll('#', '0xFF')));
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTagId = tag.id;
                    });
                  },
                  child: AnimatedScale(
                    scale: isSelected ? 1.07 : 1.0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(left: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: isSelected ? color.withOpacity(0.15) : AppColors.cardBorder.withOpacity(0.3),
                        border: Border.all(
                          color: isSelected ? color : AppColors.cardBorder.withOpacity(0.5),
                          width: 1.5,
                        ),
                        boxShadow: isSelected ? [
                          BoxShadow(color: color.withOpacity(0.15), blurRadius: 8),
                        ] : [],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getIconData(tag.icon), size: 18, color: isSelected ? color : AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            getLocalizedTagName(tag.name, language),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // TARGET SPACE SELECTION ROW
          Text(
            L10n.translate('target_space', language),
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: spaces.length,
              itemBuilder: (context, index) {
                final space = spaces[index];
                final isSelected = space.id == selectedSpaceId;
                final color = Color(int.parse(space.color.replaceAll('#', '0xFF')));
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedSpaceId = space.id;
                    });
                  },
                  child: AnimatedScale(
                    scale: isSelected ? 1.07 : 1.0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(left: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: isSelected ? color.withOpacity(0.15) : AppColors.cardBorder.withOpacity(0.3),
                        border: Border.all(
                          color: isSelected ? color : AppColors.cardBorder.withOpacity(0.5),
                          width: 1.5,
                        ),
                        boxShadow: isSelected ? [
                          BoxShadow(color: color.withOpacity(0.15), blurRadius: 8),
                        ] : [],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            space.id == 'sp_1' ? Icons.person_rounded : Icons.family_restroom_rounded,
                            size: 18,
                            color: isSelected ? color : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            getLocalizedSpaceName(space.id, space.name, language),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // NOTE INPUT
          TextField(
            controller: _noteController,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: L10n.translate('note_hint', language),
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.cardBorder.withOpacity(0.3),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
          const SizedBox(height: 25),

          // CONFIRM ADD BUTTON
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () {
                final amountEgp = double.tryParse(_amountController.text) ?? 0.0;
                if (amountEgp <= 0) return;

                final now = DateTime.now();
                final newTx = TransactionModel(
                  id: const Uuid().v4(),
                  walletId: selectedWalletId,
                  spaceId: selectedSpaceId,
                  type: selectedType,
                  amount: (amountEgp * 100).toInt(), // convert to cents
                  date: now,
                  note: _noteController.text.isNotEmpty ? _noteController.text : L10n.translate('manual_tx', language),
                  tagIds: [selectedTagId],
                  createdAt: now,
                );

                ref.read(demoStateProvider.notifier).addDemoTransaction(newTx);
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.neonMint),
                        const SizedBox(width: 10),
                        Text(L10n.translate('add_tx_success', language)),
                      ],
                    ),
                    backgroundColor: AppColors.cardBackground,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                L10n.translate('confirm_record', language),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CountryCurrencySelectorSheet extends ConsumerWidget {
  const CountryCurrencySelectorSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoStateProvider);
    final currentCurrency = demoState.profile.preferences.defaultCurrency;

    final countries = [
      {'name': 'مصر', 'currency': 'EGP', 'flag': '🇪🇬', 'fullName': 'الجنيه المصري'},
      {'name': 'المملكة العربية السعودية', 'currency': 'SAR', 'flag': '🇸🇦', 'fullName': 'الريال السعودي'},
      {'name': 'الإمارات العربية المتحدة', 'currency': 'AED', 'flag': '🇦🇪', 'fullName': 'الدرهم الإماراتي'},
      {'name': 'الكويت', 'currency': 'KWD', 'flag': '🇰🇼', 'fullName': 'الدينار الكويتي'},
      {'name': 'قطر', 'currency': 'QAR', 'flag': '🇶🇦', 'fullName': 'الريال القطري'},
      {'name': 'الولايات المتحدة', 'currency': 'USD', 'flag': '🇺🇸', 'fullName': 'الدولار الأمريكي'},
      {'name': 'الاتحاد الأوروبي', 'currency': 'EUR', 'flag': '🇪🇺', 'fullName': 'اليورو الأوروبي'},
    ];

    return GlassContainer(
      borderRadius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      borderColor: AppColors.neonPurple.withOpacity(0.3),
      gradientColors: [
        AppColors.cardBackground.withOpacity(0.95),
        AppColors.background.withOpacity(0.98),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag indicator
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Icon(Icons.language_rounded, color: AppColors.neonPurple),
              SizedBox(width: 10),
              Text(
                'اختر الدولة والعملة الافتراضية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'سيتم تغيير العملة الافتراضية للتطبيق وإعادة حساب الميزانيات والمدخرات فوراً بناءً على اختيارك.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: countries.length,
              separatorBuilder: (context, index) => Divider(
                color: AppColors.cardBorder.withOpacity(0.4),
                height: 1,
              ),
              itemBuilder: (context, index) {
                final country = countries[index];
                final currencyCode = country['currency']!;
                final flag = country['flag']!;
                final name = country['name']!;
                final fullName = country['fullName']!;
                final isSelected = currentCurrency == currencyCode;

                return InkWell(
                  onTap: () {
                    ref.read(demoStateProvider.notifier).updateCountryAndCurrency(currencyCode);
                    Navigator.pop(context);
                    
                    // Show a gorgeous confirmation SnackBar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Text(
                              flag,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'تم تغيير العملة الافتراضية إلى $fullName ($currencyCode) بنجاح!',
                                style: const TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: AppColors.cardBackground,
                        elevation: 6,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: BorderSide(
                            color: AppColors.neonPurple.withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    child: Row(
                      children: [
                        Text(
                          flag,
                          style: const TextStyle(fontSize: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$fullName ($currencyCode)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected ? AppColors.neonMint : AppColors.textMuted,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.neonPurple,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ).animate().scale(duration: 200.ms),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

