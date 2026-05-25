import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/models/transaction.dart';
import '../../../core/models/tag.dart';
import '../../../core/models/wallet.dart';
import '../../../core/models/space.dart';
import '../../../core/localization/l10n.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoStateProvider);
    final transactions = demoState.transactions;
    final tags = demoState.tags;
    final language = demoState.profile.preferences.language;
    final defaultCurrency = demoState.profile.preferences.defaultCurrency;

    final currencyFormatter = NumberFormat.currency(locale: 'en', symbol: '$defaultCurrency ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(

        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                L10n.translate('transactions_title', language),
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                L10n.translate('transactions_subtitle', language),
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 30),

              if (transactions.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      L10n.translate('no_transactions', language),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    final tag = tags.firstWhere((t) => tx.tagIds.contains(t.id),
                        orElse: () => Tag(id: '', name: 'عام', color: '#888', icon: 'label', createdAt: DateTime.now()));

                    return Dismissible(
                      key: Key(tx.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (direction) {
                        ref.read(demoStateProvider.notifier).deleteDemoTransaction(tx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.delete_sweep_rounded, color: AppColors.neonRed),
                                const SizedBox(width: 10),
                                Text(L10n.translate('tx_deleted_success', language)),
                              ],
                            ),
                            backgroundColor: AppColors.cardBackground,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      },
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.only(right: 25),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: AppColors.neonRed.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.delete_rounded, color: AppColors.neonRed, size: 28),
                      ),
                      child: _buildTransactionTile(context, ref, tx, tag, currencyFormatter, language, index),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTile(BuildContext context, WidgetRef ref, TransactionModel tx, Tag tag, NumberFormat formatter, String language, int index) {
    final tagColor = Color(int.parse(tag.color.replaceAll('#', '0xFF')));
    final isIncome = tx.type == TransactionType.INCOME;

    // Check if the note has pre-defined translation
    String localizedNote = tx.note;
    if (tx.note == 'عشاء مع الأصدقاء') {
      localizedNote = language == 'ar' ? 'عشاء مع الأصدقاء' : 'Dinner with friends';
    } else if (tx.note == 'فاتورة الإنترنت المنزلي WE') {
      localizedNote = L10n.translate('internet_bill', language);
    } else if (tx.note == 'المرتب الشهري الأساسي') {
      localizedNote = language == 'ar' ? 'المرتب الشهري الأساسي' : 'Basic monthly salary';
    } else if (tx.note == 'دفع فاتورة الإنترنت WE (تأكيد تلقائي)') {
      localizedNote = L10n.translate('toast_tx_note', language);
    }

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => TransactionDetailsSheet(tx: tx, tag: tag),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GlassContainer(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          borderColor: tagColor.withOpacity(0.15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tagColor.withOpacity(0.12),
                    ),
                    child: Icon(
                      tag.icon == 'restaurant_rounded'
                          ? Icons.restaurant_rounded
                          : tag.icon == 'receipt_long_rounded'
                              ? Icons.receipt_long_rounded
                              : Icons.trending_up_rounded,
                      color: tagColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizedNote,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        getLocalizedTagName(tag.name, language),
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncome ? "+" : "-"}${formatter.format(tx.amount / 100)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isIncome ? AppColors.neonGreen : AppColors.neonRed,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('yyyy-MM-dd kk:mm').format(tx.date),
                    style: const TextStyle(fontSize: 9, color: AppColors.textMuted, fontFamily: 'Outfit'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 80).ms, duration: 350.ms).scale(begin: const Offset(0.97, 0.97), curve: Curves.easeOutBack);
  }
}

class TransactionDetailsSheet extends ConsumerWidget {
  final TransactionModel tx;
  final Tag tag;
  const TransactionDetailsSheet({super.key, required this.tx, required this.tag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final isAr = language == 'ar';
    final defaultCurrency = demoState.profile.preferences.defaultCurrency;

    final isIncome = tx.type == TransactionType.INCOME;
    final tagColor = Color(int.parse(tag.color.replaceAll('#', '0xFF')));

    // Find associated wallet
    final wallet = demoState.wallets.firstWhere(
      (w) => w.id == tx.walletId,
      orElse: () => Wallet(id: '', name: 'عام', type: WalletType.CASH, currencyOrUnit: defaultCurrency, currentBalance: 0, createdAt: DateTime.now()),
    );

    // Find associated space
    final space = demoState.spaces.firstWhere(
      (s) => s.id == tx.spaceId,
      orElse: () => Space(id: '', name: 'شخصي', icon: 'person_rounded', color: '#888', createdAt: DateTime.now()),
    );

    final currencyFormatter = NumberFormat.currency(locale: 'en', symbol: '$defaultCurrency ', decimalDigits: 2);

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

            // Title Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tagColor.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isIncome ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                        color: isIncome ? AppColors.neonGreen : AppColors.neonRed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isAr ? 'تفاصيل المعاملة المالية' : 'Transaction Details',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Large Amount Card
            Center(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.cardBorder.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder.withOpacity(0.4)),
                ),
                child: Column(
                  children: [
                    Text(
                      isAr ? 'قيمة المعاملة' : 'Transaction Amount',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${isIncome ? "+" : "-"}${currencyFormatter.format(tx.amount / 100)}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isIncome ? AppColors.neonGreen : AppColors.neonRed,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Metadata fields
            _buildDetailRow(
              label: isAr ? 'البيان / الملاحظة' : 'Note / Note Hint',
              value: tx.note,
              icon: Icons.note_rounded,
              isAr: isAr,
            ),
            const SizedBox(height: 14),
            _buildDetailRow(
              label: isAr ? 'التصنيف الرئيسي' : 'Category / Tag',
              value: getLocalizedTagName(tag.name, language),
              icon: Icons.label_rounded,
              iconColor: tagColor,
              isAr: isAr,
            ),
            const SizedBox(height: 14),
            _buildDetailRow(
              label: isAr ? 'محفظة التمويل' : 'Funding Wallet',
              value: getLocalizedWalletName(wallet.name, language),
              icon: Icons.account_balance_wallet_rounded,
              isAr: isAr,
            ),
            const SizedBox(height: 14),
            _buildDetailRow(
              label: isAr ? 'مساحة الإنفاق' : 'Expense Space',
              value: getLocalizedSpaceName(space.id, space.name, language),
              icon: space.id == 'sp_1' ? Icons.person_rounded : Icons.people_rounded,
              isAr: isAr,
            ),
            const SizedBox(height: 14),
            _buildDetailRow(
              label: isAr ? 'تاريخ وتسجيل المعاملة' : 'Transaction Date',
              value: DateFormat('yyyy-MM-dd kk:mm:ss').format(tx.date),
              icon: Icons.calendar_today_rounded,
              isAr: isAr,
            ),
            const SizedBox(height: 35),

            // Delete button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonRed.withOpacity(0.1),
                  foregroundColor: AppColors.neonRed,
                  elevation: 0,
                  side: const BorderSide(color: AppColors.neonRed, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  ref.read(demoStateProvider.notifier).deleteDemoTransaction(tx);
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.delete_sweep_rounded, color: AppColors.neonRed),
                          const SizedBox(width: 10),
                          Text(L10n.translate('tx_deleted_success', language)),
                        ],
                      ),
                      backgroundColor: AppColors.cardBackground,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.delete_rounded, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      isAr ? 'حذف المعاملة نهائياً' : 'Delete Transaction',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    required IconData icon,
    Color? iconColor,
    required bool isAr,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor ?? AppColors.textSecondary, size: 18),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
