import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/models/wallet.dart';
import '../../../core/models/transaction.dart';
import '../../../core/localization/l10n.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final wallets = demoState.wallets;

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
                L10n.translate('wallets_title', language),
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                L10n.translate('wallets_subtitle', language),
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 30),

              // ASSET LISTING (Frosted glowing grid)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: wallets.length,
                itemBuilder: (context, index) {
                  final wallet = wallets[index];
                  return _buildAssetCard(context, ref, wallet, language, index);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssetCard(BuildContext context, WidgetRef ref, Wallet wallet, String language, int index) {
    // Choose premium metal/glass gradient based on asset type
    LinearGradient cardGradient = AppColors.defaultCardGradient;
    Color accentColor = AppColors.neonPurple;
    IconData icon = Icons.account_balance_wallet_rounded;
    String cardTitle = 'PLATINUM CARD';

    if (wallet.type == WalletType.CASH) {
      cardGradient = AppColors.cashCardGradient;
      accentColor = AppColors.neonGreen;
      icon = Icons.attach_money_rounded;
      cardTitle = language == 'ar' ? 'نقدي واحتياطي' : 'CASH LEDGER';
    } else if (wallet.type == WalletType.BANK) {
      cardGradient = AppColors.bankCardGradient;
      accentColor = AppColors.neonMint;
      icon = Icons.account_balance_rounded;
      cardTitle = language == 'ar' ? 'حساب بنكي رئيسي' : 'BANKING SECURE';
    } else if (wallet.type == WalletType.CUSTOM_ASSET) {
      cardGradient = AppColors.goldCardGradient;
      accentColor = AppColors.neonGold;
      icon = Icons.insights_rounded;
      cardTitle = language == 'ar' ? 'ذهب ومعادن ثمنية' : 'GOLD VAULT';
    } else if (wallet.type == WalletType.INVESTMENT) {
      cardGradient = AppColors.cryptoCardGradient;
      accentColor = AppColors.neonPink;
      icon = Icons.currency_bitcoin_rounded;
      cardTitle = language == 'ar' ? 'محفظة رقمية' : 'CRYPTO INDEX';
    }

    final currencyFormatter = NumberFormat.currency(locale: 'en', symbol: '', decimalDigits: 0);
    final String formattedBalance = wallet.currencyOrUnit == 'EGP' || wallet.currencyOrUnit == 'USD' || wallet.currencyOrUnit == 'SAR' || wallet.currencyOrUnit == 'AED' || wallet.currencyOrUnit == 'KWD' || wallet.currencyOrUnit == 'QAR'
        ? '${wallet.currencyOrUnit} ${currencyFormatter.format(wallet.currentBalance / 100)}'
        : '${wallet.currentBalance} ${wallet.currencyOrUnit}';

    // Mock realistic card numbers
    final mockCardNum = '••••  ••••  ••••  ${1000 + index}';

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => WalletDetailsSheet(wallet: wallet),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          margin: const EdgeInsets.only(bottom: 24),
          height: 195,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: cardGradient,
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                // Glowing radial nebula on top right of the card
                Positioned(
                  top: -60,
                  right: -60,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                ),

                // Contactless wavy lines graphic on the center right
                Positioned(
                  right: 24,
                  top: 60,
                  child: Opacity(
                    opacity: 0.18,
                    child: Icon(Icons.wifi_tethering_rounded, color: Colors.white, size: 28),
                  ),
                ),

                // Frosted card content layer
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Header: Card Type Title & Contactless Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(icon, color: Colors.white.withOpacity(0.85), size: 20),
                              const SizedBox(width: 8),
                              Text(
                                cardTitle.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white70,
                                  letterSpacing: 1.5,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Text(
                              getLocalizedWalletTypeName(wallet.type.name, language).toUpperCase(),
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Middle: Metallic gold/silver card chip graphic
                      Container(
                        width: 42,
                        height: 32,
                        decoration: BoxDecoration(
                          color: wallet.type == WalletType.CUSTOM_ASSET ? const Color(0xFFF5F6FA) : const Color(0xFFFFD700).withOpacity(0.85),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              left: 10,
                              top: 0,
                              bottom: 0,
                              child: Container(width: 1, color: Colors.black26),
                            ),
                            Positioned(
                              right: 10,
                              top: 0,
                              bottom: 0,
                              child: Container(width: 1, color: Colors.black26),
                            ),
                            Positioned(
                              top: 8,
                              bottom: 8,
                              left: 0,
                              right: 0,
                              child: Container(height: 1, color: Colors.black26),
                            ),
                          ],
                        ),
                      ),

                      // Balance & Expiry/Number Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                getLocalizedWalletName(wallet.name, language),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formattedBalance,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                mockCardNum,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'Outfit',
                                  color: Colors.white70,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'EXP 12/32',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontFamily: 'Outfit',
                                  color: Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ),
      ),
    )).animate().fadeIn(delay: (index * 100).ms, duration: 400.ms).scale(begin: const Offset(0.96, 0.96), curve: Curves.easeOutBack);
  }

}

class WalletDetailsSheet extends ConsumerStatefulWidget {
  final Wallet wallet;
  const WalletDetailsSheet({super.key, required this.wallet});

  @override
  ConsumerState<WalletDetailsSheet> createState() => _WalletDetailsSheetState();
}

class _WalletDetailsSheetState extends ConsumerState<WalletDetailsSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _balanceController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.wallet.name);
    _balanceController = TextEditingController(text: (widget.wallet.currentBalance / 100).toStringAsFixed(2));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets.bottom;
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final isAr = language == 'ar';
    
    // Filter transactions associated with this wallet
    final walletTxList = demoState.transactions.where((tx) => tx.walletId == widget.wallet.id).toList();

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: GlassContainer(
        borderRadius: 30,
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + padding),
        borderColor: AppColors.neonPurple.withOpacity(0.3),
        gradientColors: [
          AppColors.cardBackground.withOpacity(0.95),
          AppColors.background.withOpacity(0.98),
        ],
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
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

                // Title row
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
                          child: const Icon(Icons.wallet_giftcard_rounded, color: AppColors.neonPurple),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isAr ? 'تفاصيل المحفظة والأصول' : 'Asset & Wallet Details',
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

                // Wallet Name Field
                TextFormField(
                  controller: _nameController,
                  validator: (val) => val == null || val.trim().isEmpty ? (isAr ? 'الاسم مطلوب' : 'Name is required') : null,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    labelText: isAr ? 'اسم المحفظة / الأصل' : 'Wallet / Asset Name',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.cardBorder.withOpacity(0.2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),

                // Wallet Balance Field
                TextFormField(
                  controller: _balanceController,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return isAr ? 'الرصيد مطلوب' : 'Balance is required';
                    }
                    if (double.tryParse(val) == null) {
                      return isAr ? 'الرقم غير صالح' : 'Invalid number';
                    }
                    return null;
                  },
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontFamily: 'Outfit'),
                  decoration: InputDecoration(
                    labelText: isAr ? 'الرصيد الحالي' : 'Current Balance',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.payments_rounded, color: AppColors.textSecondary),
                    suffixText: widget.wallet.currencyOrUnit,
                    suffixStyle: const TextStyle(color: AppColors.neonMint, fontWeight: FontWeight.bold),
                    filled: true,
                    fillColor: AppColors.cardBorder.withOpacity(0.2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 25),

                // Associated Transactions Title
                Text(
                  isAr ? 'المعاملات الأخيرة للمحفظة' : 'Recent Wallet Transactions',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.neonPurple),
                ),
                const SizedBox(height: 12),

                // Transactions list
                if (walletTxList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        isAr ? 'لا توجد معاملات مسجلة لهذه المحفظة.' : 'No transactions recorded for this wallet.',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: walletTxList.length > 3 ? 3 : walletTxList.length,
                    itemBuilder: (context, idx) {
                      final tx = walletTxList[idx];
                      final isExpense = tx.type == TransactionType.EXPENSE;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isExpense ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                                  color: isExpense ? AppColors.neonRed : AppColors.neonGreen,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  tx.note,
                                  style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                                ),
                              ],
                            ),
                            Text(
                              '${isExpense ? "-" : "+"}${tx.amount / 100} ${widget.wallet.currencyOrUnit}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isExpense ? AppColors.neonRed : AppColors.neonGreen,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 30),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() {
                          _isSaving = true;
                        });
                        
                        // Simulate network save latency
                        await Future.delayed(const Duration(milliseconds: 600));

                        final doubleVal = double.parse(_balanceController.text.trim());
                        final balanceCents = (doubleVal * 100).toInt();

                        ref.read(demoStateProvider.notifier).updateWalletDetails(
                          widget.wallet.id,
                          _nameController.text.trim(),
                          balanceCents,
                        );
                        
                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded, color: AppColors.neonMint),
                                  const SizedBox(width: 10),
                                  Text(isAr 
                                    ? 'تم تحديث بيانات الأصل والمحفظة بنجاح!' 
                                    : 'Wallet details updated successfully!'),
                                ],
                              ),
                              backgroundColor: AppColors.cardBackground,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: AppColors.neonPurple.withOpacity(0.4)),
                              ),
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.neonPurple,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.neonPurple.withOpacity(0.4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isAr ? 'حفظ التغييرات' : 'Save Details',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
