import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';
import '../providers/data_providers.dart';
import '../models/transaction.dart';
import '../models/periodic_instance.dart';
import '../localization/l10n.dart';


class NotificationsSheet extends ConsumerStatefulWidget {
  const NotificationsSheet({super.key});

  @override
  ConsumerState<NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends ConsumerState<NotificationsSheet> {
  // A local list of mock active notification items
  late List<Map<String, dynamic>> _alerts;
  bool _initialized = false;

  void _initAlerts(WidgetRef ref) {
    if (_initialized) return;
    
    final demoState = ref.read(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final isAr = language == 'ar';
    final defaultCurrency = demoState.profile.preferences.defaultCurrency;

    final budgets = demoState.budgets;
    final pendingInstances = demoState.periodicInstances.where((pi) => pi.status == PeriodicInstanceStatus.PENDING).toList();

    _alerts = [];

    // 1. If there's a pending bill, add it!
    if (pendingInstances.isNotEmpty) {
      _alerts.add({
        'id': 'notif_bill',
        'type': 'bill',
        'icon': Icons.bolt_rounded,
        'color': AppColors.neonPink,
        'title': isAr ? 'فاتورة أو قسط دوري مستحق!' : 'Due bill or subscription!',
        'body': isAr 
            ? 'فاتورة الإنترنت المنزلي WE بقيمة 145 $defaultCurrency مستحقة الدفع.'
            : 'WE Home Internet bill of 145 $defaultCurrency is due.',
        'actionLabel': isAr ? 'تأكيد الدفع' : 'Pay Now',
        'instanceId': pendingInstances[0].id,
      });
    }

    // 2. Budget threshold alerts
    for (var b in budgets) {
      final spentPct = b.progressPercentage;
      if (spentPct > 0.5) {
        final tag = demoState.tags.firstWhere((t) => t.id == b.tagId, orElse: () => demoState.tags[0]);
        final tagName = getLocalizedTagName(tag.name, language);
        
        _alerts.add({
          'id': 'notif_budget_${b.id}',
          'type': 'budget',
          'icon': Icons.warning_amber_rounded,
          'color': spentPct > 0.8 ? AppColors.neonRed : AppColors.neonGold,
          'title': isAr ? 'اقتربت من الميزانية المحددة!' : 'Approaching Budget Limit!',
          'body': isAr
              ? 'لقد استهلكت ${(spentPct * 100).toInt()}% من ميزانية "$tagName".'
              : 'You have consumed ${(spentPct * 100).toInt()}% of "$tagName" budget.',
          'actionLabel': isAr ? 'تفاصيل الميزانية' : 'View Budget',
        });
      }
    }

    // 3. Welcome / general notification
    _alerts.add({
      'id': 'notif_welcome',
      'type': 'general',
      'icon': Icons.insights_rounded,
      'color': AppColors.neonMint,
      'title': isAr ? 'مرحباً بك في Sidekick Buddy!' : 'Welcome to Sidekick Buddy!',
      'body': isAr
          ? 'تتبع مصروفاتك، شارك مساحتك العائلية، وتحكم في مستقبلك المالي بكل سهولة.'
          : 'Track expenses, share your family space, and master your financial future effortlessly.',
      'actionLabel': isAr ? 'شكراً' : 'Dismiss',
    });

    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    _initAlerts(ref);

    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final isAr = language == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: GlassContainer(
        borderRadius: 30,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        borderColor: AppColors.neonPurple.withOpacity(0.3),
        gradientColors: [
          AppColors.cardBackground.withOpacity(0.95),
          AppColors.background.withOpacity(0.98),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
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

            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.neonPurple.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications_active_rounded, color: AppColors.neonPurple),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isAr ? 'الإشعارات والتنبيهات' : 'Notifications & Alerts',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (_alerts.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _alerts.clear();
                      });
                    },
                    child: Text(
                      isAr ? 'مسح الكل' : 'Clear All',
                      style: const TextStyle(color: AppColors.neonRed, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Main Alert list
            if (_alerts.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.notifications_none_rounded, color: AppColors.textMuted, size: 40),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        isAr ? 'صندوق الوارد نظيف بالكامل!' : 'Your inbox is fully clean!',
                        style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isAr ? 'لا توجد تنبيهات معلقة حالياً.' : 'No pending alerts at the moment.',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.55,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _alerts.length,
                  itemBuilder: (context, index) {
                    final item = _alerts[index];
                    final itemColor = item['color'] as Color;

                    return GlassContainer(
                      margin: const EdgeInsets.only(bottom: 16),
                      borderColor: itemColor.withOpacity(0.2),
                      gradientColors: [
                        itemColor.withOpacity(0.05),
                        Colors.transparent,
                      ],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: itemColor.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(item['icon'] as IconData, color: itemColor, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['title'] as String,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item['body'] as String,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _alerts.removeAt(index);
                                  });
                                },
                                child: Text(
                                  isAr ? 'تجاهل' : 'Dismiss',
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  if (item['type'] == 'bill') {
                                    // Confirm Payment directly!
                                    final now = DateTime.now();
                                    final tx = TransactionModel(
                                      id: const Uuid().v4(),
                                      walletId: 'wl_2', // CIB Bank account
                                      spaceId: 'sp_2', // Family Space
                                      type: TransactionType.EXPENSE,
                                      amount: 14500, // 145.00 EGP
                                      date: now,
                                      note: L10n.translate('toast_tx_note', language),
                                      tagIds: ['tg_2'], // Bills
                                      isPeriodicInstance: true,
                                      periodicId: 'pr_1',
                                      createdAt: now,
                                    );
                                    
                                    ref.read(demoStateProvider.notifier).resolveDemoPeriodicInstance(
                                      item['instanceId'] as String,
                                      tx,
                                    );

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
                                  } else if (item['type'] == 'budget') {
                                    // Simulated Navigation to Budget Detail
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(isAr 
                                            ? 'سيتم توجيهك لتحليلات وميزانيات هذا التصنيف قريباً!' 
                                            : 'Directing to budget analytics soon!'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }

                                  setState(() {
                                    _alerts.removeAt(index);
                                  });
                                  
                                  if (_alerts.isEmpty) {
                                    Navigator.pop(context);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: itemColor,
                                  foregroundColor: Colors.black,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: Text(
                                  item['actionLabel'] as String,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.05);
                  },
                ),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
